<#
    .SYNOPSIS
    Create a new user account in Entra ID

    .DESCRIPTION
    Creates a cloud user in Entra ID with the usual profile details such as name, company, job title, manager, sponsors and address. Sign-in name, alias and display name are derived from the name when left empty, and a start password is generated when none is given. Optionally the user gets a license group, further groups and an Exchange Online archive mailbox.

    .PARAMETER GivenName
    First name of the user.

    .PARAMETER Surname
    Last name of the user.

    .PARAMETER UserPrincipalName
    Sign-in name of the user. Derived from the name when empty.

    .PARAMETER MailNickname
    Alias of the mailbox. Derived from the sign-in name when empty.

    .PARAMETER DisplayName
    Derived from first and last name when empty.

    .PARAMETER CompanyName
    Company the user belongs to.

    .PARAMETER JobTitle
    Shown in the profile and in the address book.

    .PARAMETER Department
    Department the user works in.

    .PARAMETER ManagerId
    User who becomes the manager.

    .PARAMETER SponsorIds
    Users recorded as sponsors of the new user. Several can be picked.

    .PARAMETER MobilePhone
    Shown in the profile and in the address book.

    .PARAMETER LocationName
    Office location shown in the profile. With templates from the runbook customization, picking one also fills in the address fields.

    .PARAMETER StreetAddress
    Part of the postal address shown in the profile. Filled in by the office location template when one is picked.

    .PARAMETER PostalCode
    Part of the postal address shown in the profile. Filled in by the office location template when one is picked.

    .PARAMETER City
    Part of the postal address shown in the profile. Filled in by the office location template when one is picked.

    .PARAMETER State
    Part of the postal address shown in the profile.

    .PARAMETER Country
    Part of the postal address shown in the profile. Filled in by the office location template when one is picked.

    .PARAMETER UsageLocation
    Two-letter country code that decides which licenses the user may get, for example DE.

    .PARAMETER DefaultLicense
    Display name of the group that assigns the license; the user is added to it. Leave empty for none.

    .PARAMETER DefaultGroups
    Display names of further groups the user is added to, separated by commas.

    .PARAMETER InitialPassword
    Start password for the user. Leave empty to have one generated and shown in the output.

    .PARAMETER EnableEXOArchive
    Turns on the Exchange Online archive mailbox for the new user.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "UserPrincipalName": {
                "Hide": true
            },
            "MailNickname": {
                "Hide": true
            },
            "DisplayName": {
                "Hide": true
            },
            "CallerName": {
                "Hide": true
            },
            "GivenName": {
                "DisplayName": "First name"
            },
            "Surname": {
                "DisplayName": "Last name"
            },
            "CompanyName": {
                "DisplayName": "Company"
            },
            "JobTitle": {
                "DisplayName": "Job title"
            },
            "MobilePhone": {
                "DisplayName": "Mobile phone"
            },
            "LocationName": {
                "DisplayName": "Office location"
            },
            "StreetAddress": {
                "DisplayName": "Street address"
            },
            "PostalCode": {
                "DisplayName": "Postal code"
            },
            "UsageLocation": {
                "DisplayName": "Usage location"
            },
            "DefaultLicense": {
                "DisplayName": "License group to assign"
            },
            "DefaultGroups": {
                "DisplayName": "Groups to add"
            },
            "InitialPassword": {
                "DisplayName": "Initial password"
            },
            "EnableEXOArchive": {
                "DisplayName": "Create an archive mailbox?"
            }
        }
    }
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }
#Requires -Modules @{ModuleName = "ExchangeOnlineManagement"; ModuleVersion = "3.9.2" }

[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingPlainTextForPassword', '')]
param (
    [Parameter(Mandatory = $true)]
    [string]$GivenName = "",
    [Parameter(Mandatory = $true)]
    [string]$Surname = "",
    [string]$UserPrincipalName,
    [string]$MailNickname = "",
    [string]$DisplayName = "",
    [string]$CompanyName = "",
    [string]$JobTitle = "",
    [string]$Department = "",
    [ValidateScript( { Use-RJInterface -Type Graph -Entity User -DisplayName "Manager" -Filter "userType eq 'Member'" } )]
    [string]$ManagerId = "",
    [ValidateScript( { Use-RJInterface -Type Graph -Entity User -DisplayName "Sponsors" -Filter "userType eq 'Member'" } )]
    [string[]]$SponsorIds,
    [string]$MobilePhone = "",
    [string]$LocationName = "",
    [string]$StreetAddress,
    [string]$PostalCode,
    [string]$City,
    [string]$State,
    [string]$Country,
    [string]$UsageLocation,
    [string]$DefaultLicense = "",
    [string]$DefaultGroups = "",
    [String]$InitialPassword = "",
    [bool]$EnableEXOArchive = $false,
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.2"
Write-RjRbLog -Message "Version: $Version" -Verbose

function Get-GraphPagedResult {
    <#
        .SYNOPSIS
        Retrieves all items from a paginated Microsoft Graph API endpoint.

        .DESCRIPTION
        Takes an initial Microsoft Graph API URI and retrieves all items across multiple pages
        by following the @odata.nextLink property in the response. Logs progress for slow or
        large pulls and surfaces Graph errors with the failing URI for easier troubleshooting.

        .PARAMETER Uri
        The initial Microsoft Graph API endpoint URI to query. This should be a full URL,
        e.g., "https://graph.microsoft.com/v1.0/admin/serviceAnnouncement/healthOverviews".

        .EXAMPLE
        PS C:\> $allIssues = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/admin/serviceAnnouncement/issues"
    #>
    param(
        [string]$Uri
    )

    $allResults = [System.Collections.Generic.List[object]]::new()
    $nextLink = $Uri
    $pageCount = 0

    do {
        try {
            $response = Invoke-MgGraphRequest -Uri $nextLink -Method GET -ErrorAction Stop
        }
        catch {
            Write-Error "Failed to retrieve paged data from '$nextLink': $($_.Exception.Message)" -ErrorAction Continue
            throw
        }

        $pageCount++
        if ($response.value) {
            $allResults.AddRange([object[]]$response.value)
        }

        if ($pageCount % 5 -eq 0) {
            Write-RjRbLog -Message "Pagination progress: $pageCount pages, $($allResults.Count) items retrieved so far" -Verbose
        }

        $nextLink = $response.'@odata.nextLink'
    } while ($nextLink)

    if ($pageCount -gt 1) {
        Write-RjRbLog -Message "Pagination complete: $pageCount pages, $($allResults.Count) total items" -Verbose
    }

    return $allResults.ToArray()
}

function Test-GraphNotFound {
    # Tells whether a failed Invoke-MgGraphRequest call was answered with 404 Not Found
    param(
        [System.Management.Automation.ErrorRecord]$ErrorRecord
    )

    $response = $ErrorRecord.Exception.Response
    if ($response -and $response.StatusCode) {
        return ([int]$response.StatusCode -eq 404)
    }
    return ($ErrorRecord.Exception.Message -match 'NotFound|\b404\b')
}

function Get-RandomPassword {
    # Returns a 16-character password from the cryptographic random number generator with at least one upper case letter,
    # lower case letter, digit and symbol. Look-alike characters (0 O o 1 l I) are left out, and the symbols need no
    # escaping in output, mail or copy and paste.
    $characterSets = @(
        'ABCDEFGHJKLMNPQRSTUVWXYZ',
        'abcdefghijkmnpqrstuvwxyz',
        '23456789',
        '!#%+-=?@'
    )
    $allCharacters = -join $characterSets
    $passwordLength = 16

    $passwordCharacters = [System.Collections.Generic.List[char]]::new()
    foreach ($characterSet in $characterSets) {
        $passwordCharacters.Add($characterSet[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($characterSet.Length)])
    }
    while ($passwordCharacters.Count -lt $passwordLength) {
        $passwordCharacters.Add($allCharacters[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($allCharacters.Length)])
    }

    # Fisher-Yates shuffle, so the guaranteed characters do not always come first
    for ($i = $passwordCharacters.Count - 1; $i -gt 0; $i--) {
        $j = [System.Security.Cryptography.RandomNumberGenerator]::GetInt32($i + 1)
        $swap = $passwordCharacters[$i]
        $passwordCharacters[$i] = $passwordCharacters[$j]
        $passwordCharacters[$j] = $swap
    }

    return (-join $passwordCharacters)
}

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph: $($_.Exception.Message)" -ErrorAction Continue
    throw
}
# Return Graph responses as objects, so their properties are read as with the earlier Graph calls
$PSDefaultParameterValues['Invoke-MgGraphRequest:OutputType'] = 'PSObject'
Connect-RjRbExchangeOnline

# AzureAD Module is broken in regards to ErrorAction, so...
$ErrorActionPreference = "SilentlyContinue"
# This also swallows a plain throw. Graph failures that end the run therefore set "Stop" again before they throw.

#"Generating random initial PW."
if ($InitialPassword -eq "") {
    $InitialPassword = Get-RandomPassword
}

# Collect information about this tenant, like verified domains
try {
    $tenantDetail = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/organization")[0]
}
catch {
    Write-Error "Failed to read the tenant details: $($_.Exception.Message)" -ErrorAction Continue
    $ErrorActionPreference = "Stop"
    throw
}

#"Choosing UPN, if not given"
if ($UserPrincipalName -eq "") {
    $UPNSuffix = ($tenantDetail.verifiedDomains | Where-Object { $_.isDefault }).name
    if ($MailNickname -ne "") {
        # Try to base it on mailnickname...
        $UserPrincipalName = ($MailNickname + "@" + $UPNSuffix).ToLower()
    }
    elseif (($GivenName -ne "") -and ($Surname -ne "")) {
        # Try to create it from the real name...
        $prefix = ($GivenName + "." + $Surname).ToLower()
        # A user principal name allows only a-z, 0-9 and ' . - _ ! # ^ ~. German umlauts and the sharp s are spelled
        # out, letters without a decomposition are mapped, other letters lose their accent and the rest is dropped.
        $prefix = $prefix.Replace(" ", "")
        $prefix = $prefix.Replace("´", "'")
        $prefix = $prefix.Replace("``", "'")
        $prefix = $prefix.Replace("ä", "ae")
        $prefix = $prefix.Replace("ö", "oe")
        $prefix = $prefix.Replace("ü", "ue")
        $prefix = $prefix.Replace("ß", "ss")
        $prefix = $prefix.Replace("æ", "ae")
        $prefix = $prefix.Replace("œ", "oe")
        $prefix = $prefix.Replace("ø", "o")
        $prefix = $prefix.Replace("ł", "l")
        $prefix = $prefix.Replace("đ", "d")
        $prefix = $prefix.Replace("ð", "d")
        $prefix = $prefix.Replace("þ", "th")
        $prefix = $prefix.Replace("ı", "i")
        $prefix = -join ($prefix.Normalize([System.Text.NormalizationForm]::FormKD).ToCharArray() | Where-Object {
                [System.Globalization.CharUnicodeInfo]::GetUnicodeCategory($_) -ne [System.Globalization.UnicodeCategory]::NonSpacingMark
            })
        $prefix = $prefix -creplace "[^a-z0-9'._!#^~-]", ""
        # No leading, trailing or consecutive periods
        $prefix = ($prefix -replace "\.{2,}", ".").Trim(".")
        if ($prefix -eq "") {
            $ErrorActionPreference = "Stop"
            throw "No sign-in name can be derived from '$GivenName $Surname'. Provide a userPrincipalName."
        }

        $UserPrincipalName = ($prefix + "@" + $UPNSuffix).ToLower()
    }
    else {
        throw "Please provide a userPrincipalName"
    }
    #"Setting userPrincipalName to `"$UserPrincipalName`"."
}

#"Check if the username $UserPrincipalName is available"
$targetUser = $null
try {
    $targetUser = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$([uri]::EscapeDataString($UserPrincipalName))" -Method GET -ErrorAction Stop
}
catch {
    # Not found means the username is available; any other error leaves it unknown
    if (-not (Test-GraphNotFound -ErrorRecord $_)) {
        Write-Error "Failed to check whether the username $UserPrincipalName is available: $($_.Exception.Message)" -ErrorAction Continue
        $ErrorActionPreference = "Stop"
        throw
    }
}
if ($null -ne $targetUser) {
    $ErrorActionPreference = "Stop"
    throw ("Username $UserPrincipalName is already taken.")
}

# Prefereably contruct the displayName from the real names...
if (($DisplayName -eq "") -and ($GivenName -ne "") -and ($Surname -ne "")) {
    $DisplayName = "$GivenName $Surname"
    #"Setting displayName to `"$DisplayName`"."
}

if ($MailNickname -eq "") {
    $MailNickname = $UserPrincipalName.Split('@')[0]
    #"Setting mailNickName `"$MailNickname`"."
}

# Ok, at least have some displayName...
if ($DisplayName -eq "") {
    $DisplayName = $MailNickname
    #"Setting displayName to `"$MailNickname`"."
}

if ($CompanyName -eq "") {
    $CompanyName = $tenantDetail.displayName
    #"Setting companyName to `"$CompanyName`"."
}



$newUserArgs = [ordered]@{
    userPrincipalName = $UserPrincipalName
    mailNickName      = $MailNickname
    displayName       = $DisplayName
    accountEnabled    = $true
    passwordProfile   = @{
        forceChangePasswordNextSignIn = $true
        password                      = $initialPassword
    }
}

if ($givenName) {
    $newUserArgs += @{ givenName = $givenName }
}

if ($surname) {
    $newUserArgs += @{ surname = $surname }
}

if ($CompanyName) {
    $newUserArgs += @{ companyName = $CompanyName }
}

if ($Department) {
    $newUserArgs += @{ department = $Department }
}

if ($LocationName) {
    $newUserArgs += @{ officeLocation = $LocationName }
}

if ($Country) {
    $newUserArgs += @{ country = $Country }
}

if ($State) {
    $newUserArgs += @{ state = $State }
}

if ($postalCode) {
    $newUserArgs += @{ postalCode = $postalCode }
}

if ($city) {
    $newUserArgs += @{ city = $city }
}

if ($streetAddress) {
    $newUserArgs += @{ streetAddress = $streetAddress }
}

if ($JobTitle) {
    $newUserArgs += @{ jobTitle = $JobTitle }
}

if ($MobilePhone) {
    $newUserArgs += @{ mobilePhone = $MobilePhone }
}

if ($UsageLocation) {
    $newUserArgs += @{ usageLocation = $UsageLocation }
}

# $newUserArgs | Format-Table | Out-String

"## Creating user object '$UserPrincipalName'"
try {
    $userObject = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users" -Method POST -Body ($newUserArgs | ConvertTo-Json -Depth 20) -ContentType "application/json; charset=UTF-8" -ErrorAction Stop
}
catch {
    Write-Error "Failed to create the user '$UserPrincipalName': $($_.Exception.Message)" -ErrorAction Continue
    $ErrorActionPreference = "Stop"
    throw
}


# Assign a manager
if ($ManagerId) {
    $body = @{
        "@odata.id" = "https://graph.microsoft.com/v1.0/users/$($ManagerId)"
    }
    try {
        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$($userObject.id)/manager/`$ref" -Method PUT -Body ($body | ConvertTo-Json) -ContentType "application/json; charset=UTF-8" -ErrorAction Stop | Out-Null
    }
    catch {
        Write-Error "Failed to assign the manager of '$UserPrincipalName': $($_.Exception.Message)" -ErrorAction Continue
        $ErrorActionPreference = "Stop"
        throw
    }
}

# Assign sponsors
foreach ($sponsorId in $SponsorIds) {
    $body = @{
        "@odata.id" = "https://graph.microsoft.com/v1.0/users/$($sponsorId)"
    }
    try {
        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$($userObject.id)/sponsors/`$ref" -Method POST -Body ($body | ConvertTo-Json) -ContentType "application/json; charset=UTF-8" -ErrorAction Stop | Out-Null
    }
    catch {
        Write-Error "Failed to add a sponsor to '$UserPrincipalName': $($_.Exception.Message)" -ErrorAction Continue
        $ErrorActionPreference = "Stop"
        throw
    }
}

# Steps that were skipped or failed after the user was created; they are listed at the end, before the password
$incompleteSteps = [System.Collections.Generic.List[string]]::new()
# Set once the wait for the new mailbox timed out, so later steps do not wait again
$mailboxMissing = $false

# Assign the default license. Continue even if this fails.
if ($DefaultLicense -ne "") {
    #"Searching license group $DefaultLicense."
    $foundGroups = $null
    try {
        $groupFilter = [uri]::EscapeDataString("displayName eq '$($DefaultLicense -replace "'", "''")'")
        $foundGroups = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=$($groupFilter)&`$select=displayName,assignedLicenses,id")
    }
    catch {
        Write-Error "Failed to look up license group '$DefaultLicense': $($_.Exception.Message)" -ErrorAction Continue
    }

    if ($null -eq $foundGroups) {
        "## License group '$DefaultLicense' could not be looked up. Not provisioning license / group membership."
        $incompleteSteps.Add("License group '$DefaultLicense': could not be looked up")
    }
    elseif ($foundGroups.Count -gt 1) {
        "## License group name '$DefaultLicense' is used by $($foundGroups.Count) groups. Not provisioning license / group membership."
        Write-Error "License group name '$DefaultLicense' is used by $($foundGroups.Count) groups; the user is not added to any of them." -ErrorAction Continue
        $incompleteSteps.Add("License group '$DefaultLicense': name is used by $($foundGroups.Count) groups")
    }
    elseif ($foundGroups.Count -eq 0) {
        "## License group '$DefaultLicense' not found!"
        Write-Error "License group '$DefaultLicense' not found!"
        $incompleteSteps.Add("License group '$DefaultLicense': not found")
    }
    else {
        $group = $foundGroups[0]
        $licenses = $group.assignedLicenses
        $enoughlicenses = $true
        foreach ($license in $licenses) {
            try {
                $sku = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/subscribedSkus" | Where-Object { $_.skuID -eq $license.skuId }
            }
            catch {
                Write-Error "Failed to read the available licenses: $($_.Exception.Message)" -ErrorAction Continue
                $ErrorActionPreference = "Stop"
                throw
            }
            $SkuRemaining = $sku.prepaidUnits.enabled - $sku.consumedUnits
            if ($SkuRemaining -le 0) {
                $enoughlicenses = $false
            }
        }
        if ($enoughlicenses) {
            "## Adding to license group '$($group.displayName)'"
            $body = @{
                "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$($userObject.id)"
            }
            try {
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($group.id)/members/`$ref" -Method POST -Body ($body | ConvertTo-Json) -ContentType "application/json; charset=UTF-8" -ErrorAction Stop | Out-Null
                #"## '$($group.displayName)' is assigned to '$UserPrincipalName'"
            }
            catch {
                "## ... failed. Skipping '$($group.displayName)'. See Errorlog."
                Write-RjRbLog $_
                $incompleteSteps.Add("License group '$($group.displayName)': adding the user failed ($($_.Exception.Message))")
            }
        }
        else {
            "## WARNING - Licensegroup '$DefaultLicense' lacks sufficient licenses! Not provisioning license / group membership."
            $incompleteSteps.Add("License group '$DefaultLicense': not enough free licenses, the user was not added")
        }


    }
}

# Assign the given groups. Continue even if this fails.
$groupsArray = $DefaultGroups.split(',').Trim()
foreach ($groupname in $groupsArray) {
    if ($groupname -ne "") {
        #"Searching default group $groupname."
        $foundGroups = $null
        try {
            $groupFilter = [uri]::EscapeDataString("displayName eq '$($groupname -replace "'", "''")'")
            $foundGroups = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=$($groupFilter)")
        }
        catch {
            Write-Error "Failed to look up group '$groupname': $($_.Exception.Message)" -ErrorAction Continue
        }
        if ($null -eq $foundGroups) {
            "## Group '$groupname' could not be looked up. Skipping."
            $incompleteSteps.Add("Group '$groupname': could not be looked up")
        }
        elseif ($foundGroups.Count -gt 1) {
            "## Group name '$groupname' is used by $($foundGroups.Count) groups. Skipping."
            Write-Error "Group name '$groupname' is used by $($foundGroups.Count) groups; the user is not added to any of them." -ErrorAction Continue
            $incompleteSteps.Add("Group '$groupname': name is used by $($foundGroups.Count) groups")
        }
        elseif ($foundGroups.Count -eq 0) {
            "## Group '$groupname' not found!"
            Write-Error "Group '$groupname' not found!"
            $incompleteSteps.Add("Group '$groupname': not found")
        }
        else {
            $group = $foundGroups[0]
            if (($group.GroupTypes -contains "Unified") -or (-not $group.MailEnabled)) {
                "## Adding to group '$($group.displayName)'"
                $body = @{
                    "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$($userObject.id)"
                }
                try {
                    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($group.id)/members/`$ref" -Method POST -Body ($body | ConvertTo-Json) -ContentType "application/json; charset=UTF-8" -ErrorAction Stop | Out-Null
                    #"## '$($group.displayName)' is assigned to '$UserPrincipalName'"
                }
                catch {
                    "## ... failed. Skipping '$($group.displayName)'. See Errorlog."
                    Write-RjRbLog $_
                    $incompleteSteps.Add("Group '$($group.displayName)': adding the user failed ($($_.Exception.Message))")
                }
            }
            else {
                try {
                    "## Adding to exchange group/list '$($group.displayName)'"
                    # Mailbox needs to be provisioned first. EXO takes multiple minutes to privision a fresh mailbox.
                    $mbox = $null
                    if (-not $mailboxMissing) {
                        $mbox = get-exomailbox -Identity $UserPrincipalName -ErrorAction SilentlyContinue
                        if (-not $mbox) {
                            $MaxRuns = 30
                            "## - Waiting for Mailbox creation. Max Wait Time ca. $($MaxRuns/2) minutes."
                            $mbox = $null;
                            $counter = 0
                            while ((-not $mbox) -and ($counter -le $MaxRuns)) {
                                $counter++;
                                Start-Sleep 30;
                                $mbox = get-exomailbox -Identity $UserPrincipalName -ErrorAction SilentlyContinue;
                            };
                        }
                    }
                    if (-not $mbox) {
                        $mailboxMissing = $true
                        "## ... failed. Skipping '$($group.displayName)': the mailbox of '$UserPrincipalName' does not exist yet."
                        $incompleteSteps.Add("Group '$($group.displayName)': the mailbox does not exist yet, add the user later")
                    }
                    else {
                        # Stop, so a failure reaches the catch block instead of being dropped by the SilentlyContinue preference
                        Add-DistributionGroupMember -Identity $group.id -Member $UserPrincipalName -BypassSecurityGroupManagerCheck:$true -Confirm:$false -ErrorAction Stop
                    }
                }
                catch {
                    "## ... failed. Skipping '$($group.displayName)'. See Errorlog."
                    Write-RjRbLog $_
                    $incompleteSteps.Add("Group '$($group.displayName)': adding the user failed ($($_.Exception.Message))")
                }
            }
        }
    }
}

# Enable Exchange Online Archive
if ($EnableEXOArchive) {
    try {
        "## Enabling EXO Archive Mailbox"
        # Mailbox needs to be provisioned first. EXO takes multiple minutes to privision a fresh mailbox.
        $mbox = $null
        if (-not $mailboxMissing) {
            $mbox = get-exomailbox -Identity $UserPrincipalName -ErrorAction SilentlyContinue
            if (-not $mbox) {
                $MaxRuns = 30
                "## - Waiting for Mailbox creation. Max Wait Time ca. $($MaxRuns/2) minutes."
                $mbox = $null;
                $counter = 0
                while ((-not $mbox) -and ($counter -le $MaxRuns)) {
                    $counter++;
                    Start-Sleep 30;
                    $mbox = get-exomailbox -Identity $UserPrincipalName -ErrorAction SilentlyContinue;
                };
            }
        }
        if (-not $mbox) {
            $mailboxMissing = $true
            "## ... failed. The mailbox of '$UserPrincipalName' does not exist yet, so the archive was not enabled."
            $incompleteSteps.Add("Archive mailbox: the mailbox does not exist yet, enable the archive later")
        }
        else {
            # Stop, so a failure reaches the catch block instead of being dropped by the SilentlyContinue preference
            Enable-Mailbox -Archive -Identity $UserPrincipalName -ErrorAction Stop | Out-Null
        }
    }
    catch {
        "## ... failed. Enabling the archive mailbox of '$UserPrincipalName' failed. See Errorlog."
        Write-Error "Enabling Mail Archive for '$UserPrincipalName' failed: $($_.Exception.Message)" -ErrorAction Continue
        $incompleteSteps.Add("Archive mailbox: enabling failed ($($_.Exception.Message))")
    }
}

Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue | Out-Null
Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

if ($incompleteSteps.Count -gt 0) {
    ""
    "## User '$UserPrincipalName' created, but these steps were not completed:"
    foreach ($incompleteStep in $incompleteSteps) {
        "## - $incompleteStep"
    }
    Write-RjRbLog -Message "WARNING: User '$UserPrincipalName' created, but these steps were not completed: $($incompleteSteps -join '; ')"
    "## Initial PW:"
}
else {
    "## User '$UserPrincipalName' successfully created. Initial PW:"
}
"$InitialPassword"

