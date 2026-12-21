<#
    .SYNOPSIS
    Give a Teams channel a friendly email address or remove it

    .DESCRIPTION
    Creates a mail contact that forwards a friendly email address to the long address Teams generates for a channel. People can then email the channel with an address they can remember. The same runbook removes the friendly address again.

    .PARAMETER RealAddress
    Email address that Teams generated for the channel.

    .PARAMETER DesiredAddress
    Friendly address that should forward to the channel.

    .PARAMETER DisplayName
    Name shown for the contact in the address book. Leave empty to use the part of the friendly address before the @ sign.

    .PARAMETER Remove
    Set up the friendly address creates the mail contact; Remove the friendly address deletes it again.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "RealAddress": {
                "DisplayName": "Channel email address"
            },
            "DesiredAddress": {
                "DisplayName": "Friendly email address"
            },
            "Remove": {
                "DisplayName": "Action",
                "SelectSimple": {
                    "Set up the friendly address": false,
                    "Remove the friendly address": true
                }
            },
            "CallerName": {
                "Hide": true
            },
            "DisplayName": {
                "DisplayName": "Name in the address book"
            }
        }
    }
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "ExchangeOnlineManagement"; ModuleVersion = "3.9.2" }

param
(
    [Parameter(Mandatory = $true)]
    [string] $RealAddress,
    [Parameter(Mandatory = $true)]
    [string] $DesiredAddress,
    [string] $DisplayName,
    [bool] $Remove = $false,
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.3"
Write-RjRbLog -Message "Version: $Version" -Verbose

$VerbosePreference = "SilentlyContinue"

try {
    Connect-RjRbExchangeOnline

    # Teams copies the channel address as "Channel name <address>"; keep only the address
    if ($RealAddress -match '<([^<>]+)>') {
        $RealAddress = $Matches[1].Trim()
    }

    # Does a contact exist for this real address? Only "not found" means there is none; any other error stops the run
    $contact = $null
    try {
        $contact = Get-EXORecipient -Identity $RealAddress -ErrorAction Stop
    }
    catch {
        if (($_.CategoryInfo.Category -ne 'ObjectNotFound') -and ("$($_.Exception.Message)" -notmatch "couldn't be found|could not be found|not ?found")) {
            Write-Error "Could not look up '$RealAddress' in Exchange Online: $($_.Exception.Message)" -ErrorAction Continue
            throw
        }
    }
    if (-not $contact) {
        if ($Remove) {
            "## Contact does not exist. Nothing to do."
            exit
        }

        # Make sure we have a mailNickname and DisplayName
        $Nickname = ($DesiredAddress.Split('@'))[0]
        if (-not $DisplayName) {
            $DisplayName = $Nickname
        }
        # The Name of a recipient must be unique and has at most 64 characters. The friendly address is unique by itself and
        # tells admins what the contact is for; only a longer address falls back to its local part, numbered when taken.
        $nameCandidates = @()
        if ($DesiredAddress.Length -le 64) {
            $nameCandidates += $DesiredAddress
        }
        $nameCandidates += $Nickname
        $nameCandidates += @(2..9 | ForEach-Object { "$Nickname-$_" })
        # The alias is derived from the name; an @ is not allowed there, so it becomes a period (info.contoso.com)
        $contactName = $null
        $contactAlias = $null
        foreach ($nameCandidate in $nameCandidates) {
            $aliasCandidate = $nameCandidate -replace '@', '.'
            $nameFilter = "Name -eq '$($nameCandidate -replace "'", "''")' -or Alias -eq '$($aliasCandidate -replace "'", "''")'"
            if (@(Get-EXORecipient -Filter $nameFilter -ResultSize 1 -ErrorAction Stop).Count -eq 0) {
                $contactName = $nameCandidate
                $contactAlias = $aliasCandidate
                break
            }
        }
        if (-not $contactName) {
            throw "The names '$($nameCandidates[0])' to '$Nickname-9' are already used by other recipients, so no mail contact was created for '$DesiredAddress'. Nothing was changed."
        }
        # Create the contact
        try {
            $contact = New-MailContact -DisplayName $DisplayName -ExternalEmailAddress $RealAddress -Name $contactName -Alias $contactAlias -ErrorAction Stop
        }
        catch {
            Write-Error "Could not create the mail contact '$contactName' for '$RealAddress': $($_.Exception.Message)" -ErrorAction Continue
            throw
        }
    }

    if ($contact.RecipientType -ne "MailContact") {
        throw "$RealAddress is in use - can not create a mailContact."
    }

    $neweMailAddresses = @()
    $contact.EmailAddresses | ForEach-Object {
        if ($_ -ne "smtp:$DesiredAddress") {
            $neweMailAddresses += $_
        }
    }
    if (-not $Remove) {
        $neweMailAddresses += "smtp:$DesiredAddress"
    }

    # Address the contact by a unique identity: its Name (for example "info") can also match the alias or name of other recipients
    $contactIdentity = $RealAddress
    if ($contact.Guid -and ([string]$contact.Guid -ne [string][guid]::Empty)) {
        $contactIdentity = [string]$contact.Guid
    }
    elseif ($contact.DistinguishedName) {
        $contactIdentity = [string]$contact.DistinguishedName
    }
    elseif ($contact.PrimarySmtpAddress) {
        $contactIdentity = [string]$contact.PrimarySmtpAddress
    }
    try {
        Set-MailContact -Identity $contactIdentity -EmailAddresses $neweMailAddresses -ErrorAction Stop
    }
    catch {
        Write-Error "Could not update the email addresses of mail contact '$($contact.Name)': $($_.Exception.Message)" -ErrorAction Continue
        throw
    }

    "## Successfully modified mailContact '$($contact.Name)'"

}
finally {
    Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue | Out-Null
}