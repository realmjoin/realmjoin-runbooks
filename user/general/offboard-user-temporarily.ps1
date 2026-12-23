<#
	.SYNOPSIS
	Temporarily offboard this user

	.DESCRIPTION
	Offboards this user for a while, for example for parental leave or a sabbatical. Sign-in is blocked, licenses and groups are adjusted, and the group memberships can be exported before they are changed. Group ownerships, direct reports and sponsorships of guests can be handed over to a replacement. The mailbox of this user keeps an Exchange Online license, so it is not deleted during the absence. The account itself stays.

	.PARAMETER UserName
	User principal name of the user the runbook acts on. Set by the portal from the selected user.

	.PARAMETER UserTypeSelector
	Runs only for the chosen user type: all users, members only or guests only. With a mismatch the run stops before any change.

	.PARAMETER DisableUser
	Blocks the account from signing in.

	.PARAMETER RevokeAccess
	Ends the user's active sessions and invalidates their refresh tokens.

	.PARAMETER exportGroupMemberships
	Exports the user's group memberships to a file and returns a download link before groups and licenses are changed. Taken from the tenant setting OffboardUserTemporarily.exportGroupMemberships.

	.PARAMETER ContainerName
	Storage container the export is uploaded to. Set per runbook.

	.PARAMETER ResourceGroupName
	Resource group of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.ResourceGroup.

	.PARAMETER StorageAccountName
	Storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.StorageAccountName.

	.PARAMETER SubscriptionId
	Subscription ID of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.SubscriptionId; the subscription the managed identity signs in to is used when empty.

	.PARAMETER LinkExpiryDays
	Number of days a download link stays valid. Taken from the tenant setting RJReport.StorageAccount.LinkExpiryDays.

	.PARAMETER ChangeLicensesSelector
	Remove all takes away every directly assigned license; licenses inherited from groups stay. The run stops before any change when a user mailbox would be left without an Exchange Online license.

	.PARAMETER ChangeGroupsSelector
	Remove groups with the prefix removes the groups named by the prefix, Remove all groups removes every group. Both add or keep the group under "Group to add or keep". Dynamic, role-assignable and on-premises groups are skipped and listed.

	.PARAMETER GroupToAdd
	Group the user still needs after offboarding, for example a leaver license group. It is added if missing and never removed.

	.PARAMETER GroupsToRemovePrefix
	Groups whose name starts with this text are removed, for example LIC_ for all license groups. Only used with "Remove groups with the prefix".

	.PARAMETER RevokeGroupOwnership
	Remove or replace takes the user's group ownerships away. Where this user is the last owner, the replacement takes over; without a replacement the group is listed for manual follow-up. Keep leaves the ownerships as they are.

	.PARAMETER ManagerAsReplacementOwner
	Takes the user's manager from Entra ID as the replacement owner, manager and sponsor. If a manager is set, it is used instead of the "Replacement person".

	.PARAMETER ReplacementOwnerName
	Person who takes over ownerships, direct reports and sponsorships when the manager is not used or this user has none.

	.PARAMETER ReplaceManagerReferences
	Sets the replacement as manager of everyone who reports to this user. Without a replacement, those users are only listed.

	.PARAMETER ReplaceSponsorReferences
	Replaces this user as sponsor wherever they are set as one, typically on guest users. Without a replacement, those users are only listed. Sponsorships held through a group stay. This scans all users of the tenant.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"UserName": {
				"Hide": true
			},
			"UserTypeSelector": {
				"DisplayName": "Restrict to a user type",
				"Select": {
					"Options": [
						{
							"Display": "Allow all user types (Members and Guests)",
							"Value": 0
						},
						{
							"Display": "Members only",
							"Value": 1
						},
						{
							"Display": "Guests only",
							"Value": 2
						}
					]
				}
			},
			"CallerName": {
				"Hide": true
			},
			"exportGroupMemberships": {
				"Hide": true
			},
			"ContainerName": {
				"Hide": true
			},
			"ResourceGroupName": {
				"Hide": true
			},
			"StorageAccountName": {
				"Hide": true
			},
			"SubscriptionId": {
				"Hide": true
			},
			"LinkExpiryDays": {
				"Hide": true
			},
			"ChangeLicensesSelector": {
				"DisplayName": "Directly assigned licenses",
				"Select": {
					"Options": [
						{
							"Display": "Do not change assigned licenses",
							"Value": 0
						},
						{
							"Display": "Remove all directly assigned licenses",
							"Value": 2
						}
					]
				}
			},
			"ChangeGroupsSelector": {
				"DisplayName": "Group memberships",
				"Select": {
					"Options": [
						{
							"Display": "Do not change assigned groups",
							"Value": 0
						},
						{
							"Display": "Remove groups with the prefix",
							"Value": 1
						},
						{
							"Display": "Remove all groups",
							"Value": 2
						}
					]
				}
			},
			"RevokeGroupOwnership": {
				"DisplayName": "Group ownerships",
				"Select": {
					"Options": [
						{
							"Display": "Keep the user's ownerships",
							"Value": false
						},
						{
							"Display": "Remove or replace the user's ownerships",
							"Value": true
						}
					]
				}
			},
			"ManagerAsReplacementOwner": {
				"DisplayName": "Use the manager as replacement?"
			},
			"ReplaceManagerReferences": {
				"DisplayName": "Manager of direct reports",
				"Select": {
					"Options": [
						{
							"Display": "Keep this user as manager of their direct reports",
							"Value": false
						},
						{
							"Display": "Set the replacement as manager of the direct reports",
							"Value": true
						}
					]
				}
			},
			"ReplaceSponsorReferences": {
				"DisplayName": "Sponsor of guests",
				"Select": {
					"Options": [
						{
							"Display": "Keep this user as sponsor",
							"Value": false
						},
						{
							"Display": "Replace this user as sponsor of (guest) users",
							"Value": true
						}
					]
				}
			}
		}
	}
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }
#Requires -Modules @{ModuleName = "Az.Accounts"; ModuleVersion = "5.5.2" }
#Requires -Modules @{ ModuleName = "ExchangeOnlineManagement"; ModuleVersion = "3.9.2" }

param (
    [Parameter(Mandatory = $true)]
    [ValidateScript( { Use-RJInterface -Type Graph -Entity User -DisplayName "User" } )]
    [String] $UserName,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.userTypeRestriction" } )]
    [int] $UserTypeSelector = 0,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.disableUser" } )]
    [bool] $DisableUser = $true,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.revokeAccess" } )]
    [bool] $RevokeAccess = $true,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.exportGroupMemberships" -DisplayName "Back up group memberships?" } )]
    [bool] $exportGroupMemberships = $false,
    [string] $ContainerName = "user-leaver-groupmemberships",
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.ResourceGroup" } )]
    [string] $ResourceGroupName,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.StorageAccountName" } )]
    [string] $StorageAccountName,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.SubscriptionId" } )]
    [string] $SubscriptionId,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.LinkExpiryDays" } )]
    [ValidateRange(1, 3650)]
    [int] $LinkExpiryDays = 6,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.licensesMode" } )]
    [int] $ChangeLicensesSelector = 0,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.groupsMode" } )]
    [int] $ChangeGroupsSelector = 0,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.groupToAdd" -DisplayName "Group to add or keep" } )]
    [string] $GroupToAdd,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.groupsToRemovePrefix" -DisplayName "Remove groups starting with this prefix" } )]
    [String] $GroupsToRemovePrefix,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.revokeGroupOwnership" -DisplayName "Group ownerships" })]
    [bool] $RevokeGroupOwnership = $false,
    [ValidateScript( { Use-RJInterface -DisplayName "Use the manager as replacement?" } )]
    [bool] $ManagerAsReplacementOwner = $true,
    [ValidateScript( { Use-RJInterface -Type Graph -Entity User -DisplayName "Replacement person" } )]
    [String] $ReplacementOwnerName,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.replaceManagerReferences" -DisplayName "Manager of direct reports" } )]
    [bool] $ReplaceManagerReferences = $false,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "OffboardUserTemporarily.replaceSponsorReferences" -DisplayName "Sponsor of guests" } )]
    [bool] $ReplaceSponsorReferences = $false,
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.3.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

# Sanity checks
if ($exportGroupMemberships -and ((-not $ResourceGroupName) -or (-not $StorageAccountName))) {
    "## To export group memberships, a target Azure Storage Account is required."
    ""
    "## Please configure the following attributes in the RJ Runbooks Customization ( https://portal.realmjoin.com/settings/runbooks-customizations ):"
    "## - RJReport.StorageAccount.ResourceGroup"
    "## - RJReport.StorageAccount.StorageAccountName"
    ""
    "## Disabling Group Membership Backup/Export."
    $exportGroupMemberships = $false
    ""
}

function Get-GraphPagedResult {
    <#
        .SYNOPSIS
        Retrieves all items from a paginated Microsoft Graph API endpoint.

        .DESCRIPTION
        Takes an initial Microsoft Graph API URI and retrieves all items across multiple pages
        by following the @odata.nextLink property in the response.

        .PARAMETER Uri
        The initial Microsoft Graph API endpoint URI to query. This should be a full URL,
        e.g., "https://graph.microsoft.com/v1.0/applications".

        .EXAMPLE
        PS C:\> $allApps = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/applications"
    #>
    param(
        [string]$Uri
    )

    $allResults = @()
    $nextLink = $Uri

    do {
        $response = Invoke-MgGraphRequest -Uri $nextLink -Method GET
        if ($response.value) {
            $allResults += $response.value
        }
        $nextLink = $response.'@odata.nextLink'
    } while ($nextLink)

    return $allResults
}

# Service plans that give a user an Exchange Online mailbox (not the Exchange foundation, archive or analytics plans)
function Test-ExchangeMailboxPlan {
    param([string]$ServicePlanName)
    return (($ServicePlanName -match '^EXCHANGE_') -and ($ServicePlanName -notmatch 'FOUNDATION|ARCHIVE|ANALYTICS'))
}

# Whether the group removal below would take the user out of this group (same rules as the removal itself)
function Test-GroupWouldBeRemoved {
    param($Group)
    if ($ChangeGroupsSelector -eq 0) { return $false }
    if ($GroupToAdd -and ($GroupToAdd -eq $Group.displayName)) { return $false }
    if (($Group.groupTypes -contains "DynamicMembership") -or $Group.isAssignableToRole -or $Group.onPremisesSyncEnabled) { return $false }
    if ($ChangeGroupsSelector -eq 1) { return [bool]($GroupsToRemovePrefix -and "$($Group.displayName)".StartsWith($GroupsToRemovePrefix)) }
    return ($ChangeGroupsSelector -eq 2)
}

Write-RjRbLog "Connecting to Microsoft Graph"
try {
    $VerbosePreference = "SilentlyContinue"
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
    $VerbosePreference = "Continue"
}
catch {
    throw "Connecting to Microsoft Graph failed."
}
Connect-RjRbExchangeOnline

"## Trying to temporarily offboard user '$UserName'"

Write-RjRbLog "Finding the user object '$UserName'"
$targetUser = $null
# Escape the UPN: guest accounts contain "#EXT#", and an unescaped "#" would start a URL fragment.
try { $targetUser = Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/users/$([uri]::EscapeDataString($UserName))" -ErrorAction Stop }
catch { Write-RjRbLog "Lookup of user '$UserName' failed: $_" }
if (-not $targetUser) {
    throw ("User '$UserName' not found.")
}

if ($UserTypeSelector -ne 0) {
    $allowedUserType = switch ($UserTypeSelector) {
        1 { "Member" }
        2 { "Guest" }
        default { throw ("Invalid value '$UserTypeSelector' for UserTypeSelector. Allowed values: 0 (all user types), 1 (members only), 2 (guests only).") }
    }
    $targetUserType = (Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)?`$select=id,userType").userType
    # userType is not populated on some (typically older on-prem synced) member accounts
    if (-not $targetUserType) {
        $targetUserType = "Member"
    }
    if ($targetUserType -ne $allowedUserType) {
        "## User '$UserName' is of type '$targetUserType'. This runbook is restricted to $allowedUserType users."
        throw ("User type '$targetUserType' does not match the configured restriction '$allowedUserType'. Aborting.")
    }
}

# A user mailbox without an Exchange Online license is deleted 30 days later. Before anything changes, check that the
# planned license and group changes leave such a mailbox at least one license with an Exchange Online mailbox plan.
if (($ChangeLicensesSelector -eq 2) -or ($ChangeGroupsSelector -ne 0)) {
    $hasUserMailbox = $false
    try {
        $mailbox = Get-EXOMailbox -Identity $targetUser.userPrincipalName -PropertySets Minimum -ErrorAction Stop
        $hasUserMailbox = ($mailbox.RecipientTypeDetails -eq 'UserMailbox')
    }
    catch {
        if (($_.CategoryInfo.Category -ne 'ObjectNotFound') -and ("$($_.Exception.Message)" -notmatch "couldn't be found|could not be found|not ?found")) {
            Write-Error "Could not check the mailbox of '$UserName' in Exchange Online: $($_.Exception.Message) Nothing was changed." -ErrorAction Continue
            throw
        }
    }

    if ($hasUserMailbox) {
        try {
            $licenseStates = @((Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)?`$select=licenseAssignmentStates" -ErrorAction Stop).licenseAssignmentStates |
                    Where-Object { $_ -and ($_.state -in @('Active', 'ActiveWithError')) })
            # skuId -> service plan ids that give a mailbox, for every license the user holds
            $exchangePlanIds = @{}
            foreach ($licenseDetail in @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/licenseDetails")) {
                $exchangePlanIds[[string]$licenseDetail.skuId] = @($licenseDetail.servicePlans | Where-Object { Test-ExchangeMailboxPlan -ServicePlanName $_.servicePlanName } | ForEach-Object { [string]$_.servicePlanId })
            }
        }
        catch {
            Write-Error "Could not read the licenses of '$UserName' to check its Exchange Online license: $($_.Exception.Message) Nothing was changed." -ErrorAction Continue
            throw
        }

        $subscribedSkusRead = $false
        $keptSources = [System.Collections.Generic.List[string]]::new()
        $lostSources = [System.Collections.Generic.List[string]]::new()
        $unknownSources = [System.Collections.Generic.List[string]]::new()
        foreach ($licenseState in $licenseStates) {
            $planIds = @($exchangePlanIds[[string]$licenseState.skuId])
            if (@($planIds | Where-Object { $_ -notin @($licenseState.disabledPlans) }).Count -eq 0) { continue }
            if (-not $licenseState.assignedByGroup) {
                if ($ChangeLicensesSelector -eq 2) { $lostSources.Add("a directly assigned license") } else { $keptSources.Add("a directly assigned license") }
                continue
            }
            $licenseGroup = $null
            try {
                $licenseGroup = Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/groups/$($licenseState.assignedByGroup)?`$select=id,displayName,groupTypes,isAssignableToRole,onPremisesSyncEnabled" -ErrorAction Stop
            }
            catch {
                Write-Error "Could not read the license group $($licenseState.assignedByGroup) of '$UserName': $($_.Exception.Message) Nothing was changed." -ErrorAction Continue
                throw
            }
            if (Test-GroupWouldBeRemoved -Group $licenseGroup) { $lostSources.Add("the group '$($licenseGroup.displayName)'") } else { $keptSources.Add("the group '$($licenseGroup.displayName)'") }
        }

        # Licenses the group to add brings along; a license the user does not hold yet is looked up in the tenant's subscriptions
        if ($keptSources.Count -eq 0 -and $lostSources.Count -gt 0 -and ($ChangeGroupsSelector -ne 0) -and $GroupToAdd) {
            $groupFilter = [uri]::EscapeDataString("displayName eq '$($GroupToAdd -replace "'", "''")'")
            $addGroups = @((Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=$groupFilter&`$select=id,displayName,assignedLicenses").value)
            if ($addGroups.Count -eq 1) {
                foreach ($groupLicense in @($addGroups[0].assignedLicenses)) {
                    $skuKey = [string]$groupLicense.skuId
                    if (-not $exchangePlanIds.ContainsKey($skuKey) -and -not $subscribedSkusRead) {
                        try {
                            foreach ($sku in @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/subscribedSkus")) {
                                if (-not $exchangePlanIds.ContainsKey([string]$sku.skuId)) {
                                    $exchangePlanIds[[string]$sku.skuId] = @($sku.servicePlans | Where-Object { Test-ExchangeMailboxPlan -ServicePlanName $_.servicePlanName } | ForEach-Object { [string]$_.servicePlanId })
                                }
                            }
                        }
                        catch {
                            Write-RjRbLog -Message "Could not read the tenant's subscribed SKUs: $($_.Exception.Message)" -Verbose
                        }
                        $subscribedSkusRead = $true
                    }
                    if (-not $exchangePlanIds.ContainsKey($skuKey)) {
                        $unknownSources.Add("the group '$GroupToAdd'")
                    }
                    elseif (@($exchangePlanIds[$skuKey] | Where-Object { $_ -notin @($groupLicense.disabledPlans) }).Count -gt 0) {
                        $keptSources.Add("the group '$GroupToAdd'")
                    }
                }
            }
        }

        if ($keptSources.Count -gt 0) {
            "## Exchange Online license check: the mailbox keeps an Exchange Online license from $($keptSources[0])."
        }
        elseif ($lostSources.Count -gt 0) {
            if ($unknownSources.Count -gt 0) {
                Write-Error "'$UserName' has a mailbox, and the planned changes remove its Exchange Online license ($($lostSources -join ', ')). Whether the license of $($unknownSources[0]) includes Exchange Online cannot be checked without the Graph permission Organization.Read.All. Nothing was changed." -ErrorAction Continue
                throw "The Exchange Online license of the mailbox could not be checked."
            }
            Write-Error "'$UserName' has a mailbox, and the planned changes remove its last Exchange Online license ($($lostSources -join ', ')). Exchange Online deletes a mailbox 30 days after its license is gone. Set 'Group to add or keep' to a group that assigns an Exchange Online license, or keep the licenses and groups that assign it. Nothing was changed." -ErrorAction Continue
            throw "The mailbox of '$UserName' would lose its last Exchange Online license."
        }
    }
}

# Group and license changes that fail are collected; the run ends as failed after all other steps
$failedSteps = [System.Collections.Generic.List[string]]::new()

if ($DisableUser) {
    "## Blocking user sign in for '$UserName'"
    $body = @{ accountEnabled = $false }
    Invoke-MgGraphRequest -Method PATCH -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)" -Body ($body | ConvertTo-Json -Depth 5) -ContentType "application/json" | Out-Null
}

if ($RevokeAccess) {
    "## Revoke all refresh tokens"
    $body = @{ }
    Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/revokeSignInSessions" -Body ($body | ConvertTo-Json -Depth 5) -ContentType "application/json" | Out-Null
}

Write-RjRbLog "Getting list of group memberships for user '$UserName'."
$membershipIds = @()
$memberGroupsBody = @{ securityEnabledOnly = $false } | ConvertTo-Json
$memberGroupsUri = "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/getMemberGroups"
do {
    $response = Invoke-MgGraphRequest -Method POST -Uri $memberGroupsUri -Body $memberGroupsBody -ContentType "application/json"
    $membershipIds += $response.value
    $memberGroupsUri = $response.'@odata.nextLink'
} while ($memberGroupsUri)
$memberships = $membershipIds | ForEach-Object {
    Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/groups/$_"
}
if ($exportGroupMemberships) {
    "## Exporting the list of group memberships to the storage account."
    # "#" and "%" are valid in UPNs (e.g. "#EXT#" in guest accounts) but break the blob download URL - replace them in the file name.
    $exportFileName = "$($targetUser.userPrincipalName -replace '[#%]', '_')-groupmemberships.json"
    $exportFilePath = Join-Path -Path $((Get-Location).Path) -ChildPath $exportFileName
    $memberships | Select-Object -Property "displayName", "id" | ConvertTo-Json | Out-File -FilePath $exportFilePath -Encoding UTF8

    Write-RjRbLog "Connecting to Azure"
    Connect-RjRbAzAccount

    # Publish-RjRbFilesToStorageContainer creates the container if needed, uploads via the
    # Azure Storage REST API (no Az.Storage required) and returns a time-limited SAS link.
    $uploadResults = Publish-RjRbFilesToStorageContainer -FilePaths @($exportFilePath) `
        -ContainerName $ContainerName -ResourceGroupName $ResourceGroupName `
        -StorageAccountName $StorageAccountName -SubscriptionId $SubscriptionId -LinkExpiryDays $LinkExpiryDays -AddBlobNamePrefix $true

    foreach ($uploadResult in $uploadResults) {
        "## Download link ($($uploadResult.BlobName)) - expires $($uploadResult.EndTime):"
        $uploadResult.SASLink | Out-String
    }

    Remove-Item -Path $exportFilePath -Force -ErrorAction SilentlyContinue
    Disconnect-AzAccount -ErrorAction SilentlyContinue -Confirm:$false | Out-Null
}

if ($ManagerAsReplacementOwner) {
    $manager = $null
    # Graph answers with 404 when no manager is set - a normal case, not an error.
    try { $manager = Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/manager" -ErrorAction Stop }
    catch { Write-RjRbLog "No manager set for '$UserName'." }
    if ($manager) {
        $ReplacementOwner = $manager
        $ReplacementOwnerName = $manager.userPrincipalName
    }
}
if ((-not $ReplacementOwner) -and $ReplacementOwnerName) {
    $ReplacementOwner = $null
    try { $ReplacementOwner = Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/users/$([uri]::EscapeDataString($ReplacementOwnerName))" -ErrorAction Stop }
    catch { Write-RjRbLog "Replacement owner '$ReplacementOwnerName' could not be resolved." }
}


# Remove user from group owners UNLESS the group would have no remaining (or replacing) owner
if ($RevokeGroupOwnership) {
    $OwnedGroups = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/ownedObjects/microsoft.graph.group"
    if ($OwnedGroups) {
        foreach ($OwnedGroup in $OwnedGroups) {
            $owners = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$($OwnedGroup.id)/owners"
            if (([array]$owners).Count -eq 1) {
                "## '$UserName' is the last remaining owner of group '$($OwnedGroup.displayName)'"
                if ($ReplacementOwner) {
                    $ReplacementBodyString = "https://graph.microsoft.com/v1.0/users/$($ReplacementOwner.id)"
                    $ReplacementBody = @{"@odata.id" = $ReplacementBodyString }
                    Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/groups/$($OwnedGroup.id)/owners/`$ref" -Body ($ReplacementBody | ConvertTo-Json -Depth 5) -ContentType "application/json" | Out-Null
                    Invoke-MgGraphRequest -Method DELETE -Uri "https://graph.microsoft.com/v1.0/groups/$($OwnedGroup.id)/owners/$($targetUser.id)/`$ref" | Out-Null
                    "## Changed ownership of group '$($OwnedGroup.displayName)' to '$($ReplacementOwner.userPrincipalName)'"
                }
                else {
                    if ($ReplacementOwnerName) {
                        "## Replacement Owner '$ReplacementOwnerName' not found."
                    }
                    else {
                        "## No Replacement Owner given."
                    }
                    "## Skipping ownership change for group '$($OwnedGroup.displayName)'."
                    "## Please verify owners of group '$($OwnedGroup.displayName)' manually!"
                }
            }
            else {
                Invoke-MgGraphRequest -Method DELETE -Uri "https://graph.microsoft.com/v1.0/groups/$($OwnedGroup.id)/owners/$($targetUser.id)/`$ref" | Out-Null
                "## Revoked Ownership of group '$($OwnedGroup.displayName)'"
            }

        }
    }
}

# Set the replacement as manager for the user's direct reports
if ($ReplaceManagerReferences) {
    $directReports = $null
    try {
        $directReports = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/directReports/microsoft.graph.user?`$select=id,displayName,userPrincipalName"
    }
    catch {
        "## Could not read the direct reports of '$UserName'. Please assign new managers manually!"
    }
    foreach ($report in $directReports) {
        if (-not $ReplacementOwner) {
            "## '$UserName' is the manager of '$($report.userPrincipalName)'"
            "## No replacement available. Please assign a new manager manually!"
            continue
        }
        if ($report.id -eq $ReplacementOwner.id) {
            "## Skipping '$($report.userPrincipalName)' - a user can not be their own manager. Please verify manually!"
            continue
        }
        $ReplacementBody = @{"@odata.id" = "https://graph.microsoft.com/v1.0/users/$($ReplacementOwner.id)" }
        try {
            Invoke-MgGraphRequest -Method PUT -Uri "https://graph.microsoft.com/v1.0/users/$($report.id)/manager/`$ref" -Body ($ReplacementBody | ConvertTo-Json -Depth 5) -ContentType "application/json" | Out-Null
            "## Changed manager of '$($report.userPrincipalName)' to '$($ReplacementOwner.userPrincipalName)'"
        }
        catch {
            "## Changing manager of '$($report.userPrincipalName)' failed. Please verify manually!"
        }
    }
}

# Replace the user wherever they are listed as sponsor (typically on guest users)
if ($ReplaceSponsorReferences) {
    # Graph offers no reverse lookup for sponsors, so all users are scanned with their sponsors expanded.
    # Do not add advanced query options (ConsistencyLevel/$count/$search) here - they are incompatible with $expand.
    $sponsoredUsers = $null
    try {
        $allUsersWithSponsors = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/users?`$select=id,displayName,userPrincipalName,userType&`$expand=sponsors(`$select=id)&`$top=999"
        $sponsoredUsers = [array]($allUsersWithSponsors | Where-Object { $_.sponsors.id -contains $targetUser.id })
        # $expand returns at most 20 related objects and offers no paging inside the expansion,
        # so users at that limit are re-checked directly to avoid missing a sponsorship.
        $atExpandLimit = $allUsersWithSponsors | Where-Object { (([array]$_.sponsors).Count -ge 20) -and ($_.sponsors.id -notcontains $targetUser.id) }
        foreach ($candidate in $atExpandLimit) {
            $allSponsors = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/users/$($candidate.id)/sponsors?`$select=id"
            if ($allSponsors.id -contains $targetUser.id) {
                $candidate | Add-Member -NotePropertyName "sponsors" -NotePropertyValue $allSponsors -Force
                $sponsoredUsers += $candidate
            }
        }
    }
    catch {
        "## Could not determine which users are sponsored by '$UserName'. Please verify sponsors manually!"
    }
    foreach ($sponsoredUser in $sponsoredUsers) {
        if (-not $ReplacementOwner) {
            "## '$UserName' is a sponsor of '$($sponsoredUser.userPrincipalName)'"
            "## No replacement available. Please verify sponsors manually!"
            continue
        }
        if ($sponsoredUser.id -eq $ReplacementOwner.id) {
            "## Skipping '$($sponsoredUser.userPrincipalName)' - a user can not be their own sponsor. Please verify manually!"
            continue
        }
        try {
            if ($sponsoredUser.sponsors.id -notcontains $ReplacementOwner.id) {
                $ReplacementBody = @{"@odata.id" = "https://graph.microsoft.com/v1.0/users/$($ReplacementOwner.id)" }
                Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/users/$($sponsoredUser.id)/sponsors/`$ref" -Body ($ReplacementBody | ConvertTo-Json -Depth 5) -ContentType "application/json" | Out-Null
            }
            # The trailing /$ref is essential - without it Graph would delete the sponsor's user object.
            Invoke-MgGraphRequest -Method DELETE -Uri "https://graph.microsoft.com/v1.0/users/$($sponsoredUser.id)/sponsors/$($targetUser.id)/`$ref" | Out-Null
            "## Changed sponsor of '$($sponsoredUser.userPrincipalName)' to '$($ReplacementOwner.userPrincipalName)'"
        }
        catch {
            "## Changing sponsor of '$($sponsoredUser.userPrincipalName)' failed. Please verify manually!"
        }
    }
}

if ($ChangeGroupsSelector -ne 0) {
    # Add new licensing group, if not already assigned
    if ($GroupToAdd -and ($memberships.DisplayName -notcontains $GroupToAdd)) {
        # Group names can contain spaces and other characters that need encoding in the query string.
        $groupFilter = [uri]::EscapeDataString("displayName eq '$GroupToAdd'")
        $group = (Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=$groupFilter").value
        if (([array]$group).count -eq 1) {
            "## Adding group '$GroupToAdd' to user $UserName"
            $body = @{
                "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$($targetUser.id)"
            }
            Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/groups/$($group.id)/members/`$ref" -Body ($body | ConvertTo-Json -Depth 5) -ContentType "application/json" | Out-Null
        }
        else {
            "## Could not resove group name '$GroupToAdd', skipping..."
        }
    }


    # Search groups by prefix
    if (($ChangeGroupsSelector -eq 1) -and $GroupsToRemovePrefix) {
        $groupsToRemove = $memberships  | Where-Object { $_.displayName.startswith($GroupsToRemovePrefix) }
    }

    # Choose all groups
    if ($ChangeGroupsSelector -eq 2) {
        $groupsToRemove = $memberships
    }

    # Remove group memberships
    $groupsToRemove | ForEach-Object {
        # Inside a catch block $_ is the error, so the group is kept here for the failure list
        $currentGroup = $_
        if ($GroupToAdd -ne $_.DisplayName) {
            if ($_.groupTypes -contains "DynamicMembership") {
                "## Group '$($_.DisplayName)' is a dynamic group - skipping."
            }
            elseif ($_.isAssignableToRole) {
                # this would require RoleManagement.ReadWrite.Directory permission and "Privileged Role Administrator" Role for RJ
                "## Skipping role group '$($_.displayName)'"
                "## - Role assignable groups can not be managed via RJ - Privileged Role Management permission required"
            }
            elseif ($_.onPremisesSyncEnabled) {
                "## Skipping on-premises group '$($_.displayName)'"
                "## - please remove manually"
            }
            else {
                "## Removing group '$($_.DisplayName)' from $UserName"
                if (($_.GroupTypes -contains "Unified") -or (-not $_.MailEnabled)) {
                    # group is AAD group
                    try {
                        Invoke-MgGraphRequest -Method DELETE -Uri "https://graph.microsoft.com/v1.0/groups/$($_.id)/members/$($targetUser.id)/`$ref" -ErrorAction Stop | Out-Null
                    }
                    catch {
                        "## ... group removal failed: $($_.Exception.Message)"
                        $failedSteps.Add("removing the group '$($currentGroup.DisplayName)'")
                    }
                }
                else {
                    # Handle Exchange Distr. Lists etc.
                    if ($_.mail) {
                        try {
                            Remove-DistributionGroupMember -Identity $_.mail -Member $UserName -BypassSecurityGroupManagerCheck -Confirm:$false -ErrorAction Stop
                        }
                        catch {
                            "## ... group removal failed: $($_.Exception.Message)"
                            $failedSteps.Add("removing the group '$($currentGroup.DisplayName)'")
                        }
                    }
                    else {
                        "## ... failed - '$($_.DisplayName)' is neither an AAD group, nor has an eMail-Address"
                    }
                }

            }
        }
    }
}

if ($ChangeLicensesSelector -ne 0) {
    $assignments = Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)?`$select=licenseAssignmentStates"

    # Remove all directly assigned licenses
    if ($ChangeLicensesSelector -eq 2) {
        $licsToRemove = @()
        $assignments.licenseAssignmentStates | Where-Object { $null -eq $_.assignedByGroup } | ForEach-Object {
            $licsToRemove += $_.skuId
        }
        if ($licsToRemove.Count -gt 0) {
            $body = @{
                "addLicenses"    = @()
                "removeLicenses" = $licsToRemove
            }
            "## Removing license assignments $licsToRemove"
            try {
                Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/assignLicense" -Body ($body | ConvertTo-Json -Depth 5) -ContentType "application/json" -ErrorAction Stop | Out-Null
            }
            catch {
                "## ... removing licenses failed: $($_.Exception.Message)"
                $failedSteps.Add("removing the directly assigned licenses")
            }
        }
    }
}

Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue | Out-Null

if ($failedSteps.Count -gt 0) {
    Write-Error "Temporary offboarding of '$UserName' is incomplete. These steps failed and need a manual check: $($failedSteps -join '; ')." -ErrorAction Continue
    throw "Temporary offboarding of '$UserName' is incomplete."
}

"## Temporary offboarding of $($UserName) successful."