<#
    .SYNOPSIS
    Add an owner to this group or remove one

    .DESCRIPTION
    Makes a user an owner of this group or removes an existing owner. For Microsoft 365 groups a new owner is also made a member.

    .PARAMETER GroupID
    Object ID of the group the runbook acts on. Set by the portal from the selected group.

    .PARAMETER UserId
    User who gets or loses the ownership.

    .PARAMETER Remove
    Add makes the user an owner. Remove takes the user off the owner list.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "Remove": {
                "DisplayName": "Action",
                "SelectSimple": {
                    "Add user as owner": false,
                    "Remove user as owner": true
                }
            },
            "GroupId": {
                "Hide": true
            },
            "CallerName": {
                "Hide": true
            }
        }
    }
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }
#Requires -Modules @{ModuleName = "ExchangeOnlineManagement"; ModuleVersion = "3.9.2" }

param(
    [Parameter(Mandatory = $true)]
    #[ValidateScript( { Use-RJInterface -Type Graph -Entity Group -DisplayName "Group" } )]
    [String] $GroupID,
    [Parameter(Mandatory = $true)]
    [ValidateScript( { Use-RJInterface -Type Graph -Entity User -DisplayName "User" } )]
    [String] $UserId,
    [bool] $Remove = $false,
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.4"
Write-RjRbLog -Message "Version: $Version" -Verbose

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph with the managed identity: $($_.Exception.Message)" -ErrorAction Continue
    throw
}

# Graph explains a refusal in the response body; the exception itself only names the status code
function Get-GraphErrorText {
    param($ErrorRecord)
    $text = $ErrorRecord.Exception.Message
    if ($ErrorRecord.ErrorDetails -and $ErrorRecord.ErrorDetails.Message -match '(?s)\{.*\}') {
        try {
            $graphError = ($Matches[0] | ConvertFrom-Json -ErrorAction Stop).error
            if ($graphError.message) { $text = "$($graphError.message) ($text)" }
        }
        catch {
            Write-RjRbLog -Message "Graph error details are not JSON: $($ErrorRecord.ErrorDetails.Message)" -Verbose
        }
    }
    return $text
}

# Returns $true when Graph answers 404 for the request, so a missing object can be told apart from a failed lookup
function Test-GraphNotFound {
    param($ErrorRecord)
    $statusCode = $ErrorRecord.Exception.Response.StatusCode
    return ($null -ne $statusCode -and [int]$statusCode -eq 404)
}

# Returns the object, or $null when it does not exist; any other error stops the run before a change
function Get-GraphObjectOrNull {
    param([string]$Uri, [string]$What)
    try {
        return Invoke-MgGraphRequest -Uri $Uri -Method GET -OutputType PSObject -ErrorAction Stop
    }
    catch {
        if (Test-GraphNotFound -ErrorRecord $_) {
            return $null
        }
        Write-Error "Could not look up $($What): $(Get-GraphErrorText -ErrorRecord $_)" -ErrorAction Continue
        throw
    }
}

$targetUser = Get-GraphObjectOrNull -Uri "https://graph.microsoft.com/v1.0/users/$($UserId)?`$select=id,userPrincipalName" -What "the user '$UserId'"
if (-not $targetUser) {
    throw ("User '$UserId' not found.")
}

$targetGroup = Get-GraphObjectOrNull -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupID)?`$select=id,displayName,groupTypes,mailEnabled" -What "the group '$GroupID'"
if (-not $targetGroup) {
    throw ("Group '$GroupID' not found.")
}

# Work on Entra ID based groups: Microsoft 365 groups and security groups without mail
if (($targetGroup.groupTypes -contains "Unified") -or (-not $targetGroup.mailEnabled)) {
    $body = @{
        "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$($targetUser.id)"
    } | ConvertTo-Json

    $isOwner = [bool](Get-GraphObjectOrNull -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupID)/owners/$($targetUser.id)?`$select=id" -What "the owners of '$($targetGroup.displayName)'")
    if ($isOwner) {
        if ($Remove) {
            # Entra ID does not remove the last owner of a group, so the run stops with the reason before trying
            $ownerIds = @()
            try {
                $ownerIds = @((Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupID)/owners?`$select=id" -Method GET -OutputType PSObject -ErrorAction Stop).value | ForEach-Object { $_.id })
            }
            catch {
                Write-Error "Could not read the owners of '$($targetGroup.displayName)': $(Get-GraphErrorText -ErrorRecord $_)" -ErrorAction Continue
                throw
            }
            if ($ownerIds.Count -le 1) {
                Write-Error "'$($targetUser.userPrincipalName)' is the only owner of '$($targetGroup.displayName)'. Entra ID keeps at least one owner, so add another owner first. Nothing was changed." -ErrorAction Continue
                throw "'$($targetUser.userPrincipalName)' is the last owner of '$($targetGroup.displayName)' and cannot be removed."
            }
            try {
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupID)/owners/$($targetUser.id)/`$ref" -Method DELETE -ErrorAction Stop | Out-Null
            }
            catch {
                Write-Error "Could not remove '$($targetUser.userPrincipalName)' from the owners of '$($targetGroup.displayName)': $(Get-GraphErrorText -ErrorRecord $_)" -ErrorAction Continue
                throw
            }
            "## '$($targetUser.userPrincipalName)' is removed from '$($targetGroup.displayName)' owners"
        }
        else {
            "## User '$($targetUser.userPrincipalName)' is already an owner of '$($targetGroup.displayName)'. No action taken."
        }
    }
    else {
        if ($Remove) {
            "## User '$($targetUser.userPrincipalName)' is not an owner of '$($targetGroup.displayName)'. No action taken."
        }
        else {
            try {
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupID)/owners/`$ref" -Method POST -Body $body -ContentType "application/json" -ErrorAction Stop | Out-Null
            }
            catch {
                Write-Error "Could not add '$($targetUser.userPrincipalName)' to the owners of '$($targetGroup.displayName)': $(Get-GraphErrorText -ErrorRecord $_)" -ErrorAction Continue
                throw
            }
            "## '$($targetUser.userPrincipalName)' is added to '$($targetGroup.displayName)' owners."

            # Owners of a Microsoft 365 group need the membership for the group's team, mailbox and files. In a security
            # group the membership would give the owner the group's access, licenses and policies, so it is not added there.
            if ($targetGroup.groupTypes -contains "Unified") {
                $isMember = [bool](Get-GraphObjectOrNull -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupID)/members/$($targetUser.id)?`$select=id" -What "the members of '$($targetGroup.displayName)'")
                if (-not $isMember) {
                    try {
                        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupID)/members/`$ref" -Method POST -Body $body -ContentType "application/json" -ErrorAction Stop | Out-Null
                    }
                    catch {
                        Write-Error "'$($targetUser.userPrincipalName)' is an owner now, but could not be added to the members of '$($targetGroup.displayName)': $(Get-GraphErrorText -ErrorRecord $_)" -ErrorAction Continue
                        throw
                    }
                    "## '$($targetUser.userPrincipalName)' is added to '$($targetGroup.displayName)' members."
                }
            }
        }
    }
}
# Work on Exchange groups
else {
    try {
        $ProgressPreference = "SilentlyContinue"

        Connect-RjRbExchangeOnline

        $exgroup = Get-DistributionGroup -Identity $GroupID
        # Checking if group is of type "distribution"
        if (-not $exgroup) {
            throw "'$GroupId' is not a distribution- or mail-enabled sec. group. Can not proceed."
        }

        $exuser = Get-EXORecipient -Identity $UserId
        if (-not $exuser) {
            throw "Recipient '$UserId' not found in ExchangeOnline. Can not proceed."
        }

        # Exchange Online can return the owners as directory object ids or as recipient names - accept
        # both, so the owner check holds regardless of which form the tenant returns.
        $isOwner = ($exgroup.ManagedBy -contains $UserId) -or ($exgroup.ManagedBy -contains $exuser.Name)

        if ($Remove) {
            if ($isOwner) {
                # Change this one owner instead of rewriting the whole list from the returned entries,
                # which addresses the owner unambiguously by its directory object id.
                Set-DistributionGroup -Identity $GroupID -ManagedBy @{Remove = $UserId } -BypassSecurityGroupManagerCheck:$true
                "## Removed '$($targetUser.userPrincipalName)' from the list of owners for '$($targetGroup.displayName)'."
            }
            else {
                "## '$($targetUser.userPrincipalName)' is not owner of '$($targetGroup.displayName)'. No action taken."
            }
        }
        else {
            if ($isOwner) {
                "## '$($targetUser.userPrincipalName)' is already owner of '$($targetGroup.displayName)'. No action taken."
            }
            else {
                # Add only this owner instead of rewriting the whole list (see the Remove branch above).
                Set-DistributionGroup -Identity $GroupID -ManagedBy @{Add = $UserId } -BypassSecurityGroupManagerCheck:$true
                "## Added '$($targetUser.userPrincipalName)' to the list of owners for '$($targetGroup.displayName)'."
            }
        }
    }
    finally {
        Disconnect-ExchangeOnline -Confirm:$false | Out-Null
    }
}

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
