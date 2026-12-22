<#
	.SYNOPSIS
	Add several users to this group or remove them in one run

	.DESCRIPTION
	Adds all selected users as members of this group or removes them. Works for security groups and Microsoft 365 groups in Entra ID as well as for distribution groups and mail-enabled security groups in Exchange Online. Users who are already in the desired state stay as they are. If a single user cannot be changed, the others are still processed and the run ends as failed with the reasons.

	.PARAMETER GroupID
	Object ID of the group the runbook acts on. Set by the portal from the selected group.

	.PARAMETER UserIds
	One or more users who are added to or removed from the group.

	.PARAMETER Remove
	Add makes the selected users members. Remove takes their membership away.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"GroupID": {
				"Hide": true
			},
			"UserIds": {
				"DisplayName": "Users"
			},
			"Remove": {
				"DisplayName": "Action",
				"SelectSimple": {
					"Add users as members": false,
					"Remove users as members": true
				}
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
    [string]$GroupID,

    # Without AllowEmptyString one empty entry of the picker ends the run before any code is reached
    [Parameter(Mandatory = $true)]
    [AllowEmptyString()]
    [ValidateScript( { Use-RJInterface -Type Graph -Entity User -DisplayName "Users" } )]
    [string[]]$UserIds,

    [bool]$Remove = $false,

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

# The RealmJoin API returns the job streams to its caller, not the job exception. PowerShell runs this block for every
# terminating error that no try/catch handles: it writes the reason to the error stream as well, unless the runbook
# wrote the same text with Write-Error right before, and 'break' then ends the job with the original error as before.
trap {
    $trapError = $_
    $trapReason = $trapError.Exception.Message
    # $Error[0] is the error that fired the trap; only the errors before it count as already written
    $alreadyWritten = @($Error | Select-Object -Skip 1 -First 5 | Where-Object {
            (-not [object]::ReferenceEquals($_, $trapError)) -and
            ($_.Exception -is [Microsoft.PowerShell.Commands.WriteErrorException]) -and ($_.Exception.Message -eq $trapReason)
        }).Count -gt 0
    if (-not $alreadyWritten) {
        if ($trapError.ErrorDetails -and $trapError.ErrorDetails.Message) { $trapReason = "$trapReason $($trapError.ErrorDetails.Message)" }
        Write-Error -Message $trapReason -ErrorAction Continue
    }
    break
}

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "Submitted parameters:" -Verbose
Write-RjRbLog -Message "GroupID: $GroupID" -Verbose
Write-RjRbLog -Message "UserIds: $($UserIds -join ', ')" -Verbose
Write-RjRbLog -Message "Remove: $Remove" -Verbose

#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################

# The portal multi-select picker may pass empty entries. Sort-Object -Unique de-duplicates case-insensitively.
$userList = @($UserIds | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.Trim() } | Sort-Object -Unique)

if ($userList.Count -eq 0) {
    Write-Error "No user was selected. Select at least one user." -ErrorAction Continue
    throw "No user selected."
}

#endregion Parameter Validation

########################################################
#region     Function Definitions
########################################################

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

# Adds or removes one member. Entra ID groups are changed with Microsoft Graph, mail-enabled groups with Exchange Online.
function Set-GroupMembership {
    param(
        [string]$GroupId,
        [string]$UserId,
        [bool]$IsRemove,
        [bool]$UseExchange
    )

    if ($UseExchange) {
        # The directory object ID is unique in Exchange Online, the recipient name is not
        if ($IsRemove) {
            Remove-DistributionGroupMember -Identity $GroupId -Member $UserId -BypassSecurityGroupManagerCheck -Confirm:$false -ErrorAction Stop
        }
        else {
            # A mail user (for example a hybrid user with an on-premises mailbox) is a valid member as well
            if (-not (Get-Recipient -Identity $UserId -ErrorAction SilentlyContinue)) {
                throw "The user has neither a mailbox nor a mail user in Exchange Online. Only mail-enabled users can be members of this group."
            }
            Add-DistributionGroupMember -Identity $GroupId -Member $UserId -BypassSecurityGroupManagerCheck -Confirm:$false -ErrorAction Stop
        }
    }
    elseif ($IsRemove) {
        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$GroupId/members/$UserId/`$ref" -Method DELETE -ErrorAction Stop | Out-Null
    }
    else {
        $body = @{ "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$UserId" } | ConvertTo-Json
        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$GroupId/members/`$ref" -Method POST -Body $body -ContentType "application/json" -ErrorAction Stop | Out-Null
    }
}

#endregion Function Definitions

########################################################
#region     Connect Part
########################################################

Write-Output "Connecting to Microsoft Graph..."
try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph with the managed identity: $($_.Exception.Message)" -ErrorAction Continue
    throw
}

#endregion Connect Part

########################################################
#region     StatusQuo & Preflight-Check Part
########################################################

Write-Output ""
Write-Output "Get StatusQuo"
Write-Output "---------------------"

try {
    $StatusQuo = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupID)?`$select=id,displayName,groupTypes,mailEnabled,securityEnabled,isAssignableToRole,onPremisesSyncEnabled" -Method GET -ErrorAction Stop
}
catch {
    if (Test-GraphNotFound -ErrorRecord $_) {
        Write-Error "The group '$GroupID' was not found in Entra ID." -ErrorAction Continue
        throw "The group '$GroupID' was not found in Entra ID."
    }
    Write-Error "The group '$GroupID' could not be read: $(Get-GraphErrorText -ErrorRecord $_)" -ErrorAction Continue
    throw
}

$groupName = $StatusQuo.displayName
$isUnified = @($StatusQuo.groupTypes) -contains 'Unified'
$useExchange = [bool]$StatusQuo.mailEnabled -and (-not $isUnified)
$groupType = if ($isUnified) { "Microsoft 365 group" } elseif ($useExchange -and $StatusQuo.securityEnabled) { "Mail-enabled security group" } elseif ($useExchange) { "Distribution group" } else { "Security group" }
$actionLabel = if ($Remove) { "Remove users as members" } else { "Add users as members" }

Write-Output "Group: $groupName"
Write-Output "Group type: $groupType"
Write-Output "Action: $actionLabel"
Write-Output "Users selected: $($userList.Count)"

# Groups whose members cannot be changed here. Checked before the first change.
$blockReason = if (@($StatusQuo.groupTypes) -contains 'DynamicMembership') {
    "The members of '$groupName' are set by a dynamic membership rule and cannot be changed by hand."
}
elseif ($StatusQuo.onPremisesSyncEnabled) {
    "'$groupName' is synchronized from the on-premises Active Directory. Change its members there."
}
elseif ($StatusQuo.isAssignableToRole) {
    "'$groupName' can hold Entra ID roles. Only a Privileged Role Administrator or Global Administrator can change its members."
}
if ($blockReason) {
    Write-Error "$blockReason Nothing was changed." -ErrorAction Continue
    throw "$blockReason Nothing was changed."
}

Write-Output "Reading the current members (this may take a while for large groups)..."
$currentMemberIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($member in (Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$GroupID/members?`$select=id&`$top=999")) {
    [void]$currentMemberIds.Add([string]$member.id)
}
Write-Output "Current members: $($currentMemberIds.Count)"

# Resolve the selected users. The picker passes object IDs; user principal names work as well, for example from the API.
$changed = @()
$unchanged = @()
$failures = @()
$targetUsers = [ordered]@{}
foreach ($entry in $userList) {
    try {
        $user = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$([uri]::EscapeDataString($entry))?`$select=id,displayName,userPrincipalName" -Method GET -ErrorAction Stop
        $targetUsers[[string]$user.id] = $user
    }
    catch {
        $reason = if (Test-GraphNotFound -ErrorRecord $_) { "The user was not found in Entra ID." } else { Get-GraphErrorText -ErrorRecord $_ }
        $failures += [PSCustomObject]@{ User = $entry; DisplayName = ""; Reason = $reason }
    }
}

if ($targetUsers.Count -eq 0) {
    foreach ($failure in $failures) { Write-Output " - FAILED    : $($failure.User) - $($failure.Reason)" }
    Write-Error "None of the selected users could be read from Entra ID. Nothing was changed." -ErrorAction Continue
    throw "None of the selected users could be read from Entra ID. Nothing was changed."
}

if ($useExchange) {
    Write-Output "Connecting to Exchange Online..."
    try {
        Connect-RjRbExchangeOnline
    }
    catch {
        Write-Error "Failed to connect to Exchange Online with the managed identity: $($_.Exception.Message)" -ErrorAction Continue
        throw
    }
}

#endregion StatusQuo & Preflight-Check Part

########################################################
#region     Main Part
########################################################

Write-Output ""
Write-Output $(if ($Remove) { "Removing users" } else { "Adding users" })
Write-Output "---------------------"

foreach ($user in $targetUsers.Values) {
    $userRow = @{ User = $user.userPrincipalName; DisplayName = "$($user.displayName)" }

    if ($currentMemberIds.Contains([string]$user.id) -ne $Remove) {
        $reason = if ($Remove) { "Not a direct member" } else { "Already a member" }
        $unchanged += [PSCustomObject]@{ User = $userRow.User; DisplayName = $userRow.DisplayName; Status = $reason }
        Write-Output " - UNCHANGED : $($userRow.User) - $reason"
        continue
    }

    try {
        Set-GroupMembership -GroupId $GroupID -UserId $user.id -IsRemove $Remove -UseExchange $useExchange
        $action = if ($Remove) { "Removed" } else { "Added" }
        $changed += [PSCustomObject]@{ User = $userRow.User; DisplayName = $userRow.DisplayName; Action = $action }
        Write-Output " - CHANGED   : $($userRow.User) - $action"
    }
    catch {
        $reason = Get-GraphErrorText -ErrorRecord $_
        $failures += [PSCustomObject]@{ User = $userRow.User; DisplayName = $userRow.DisplayName; Reason = $reason }
        Write-Output " - FAILED    : $($userRow.User) - $reason"
    }
}
foreach ($failure in @($failures | Where-Object { -not $_.DisplayName })) {
    Write-Output " - FAILED    : $($failure.User) - $($failure.Reason)"
}

Write-Output ""
Write-Output "Summary: $($changed.Count) changed, $($unchanged.Count) unchanged, $($failures.Count) failed."

# Output Data tables, emitted last. A marker is only written when rows follow it.
if ($changed.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Changed' })
    Write-Output $changed
}

if ($unchanged.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Unchanged' })
    Write-Output $unchanged
}

if ($failures.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Failed' })
    Write-Output $failures
}

Write-Output ([PSCustomObject]@{ RjTableTitle = 'Summary' })
Write-Output @(
    [PSCustomObject]@{ Metric = 'Group'; Value = $groupName }
    [PSCustomObject]@{ Metric = 'Group type'; Value = $groupType }
    [PSCustomObject]@{ Metric = 'Action'; Value = $actionLabel }
    [PSCustomObject]@{ Metric = 'Changed'; Value = [string]$changed.Count }
    [PSCustomObject]@{ Metric = 'Unchanged'; Value = [string]$unchanged.Count }
    [PSCustomObject]@{ Metric = 'Failed'; Value = [string]$failures.Count }
)

#endregion Main Part

########################################################
#region     Cleanup
########################################################

if ($useExchange) {
    Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue | Out-Null
}
if (Get-MgContext -ErrorAction SilentlyContinue) {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
}

# Fail the job after the sessions are closed, so a partial success does not show up as a clean run in the portal
if ($failures.Count -gt 0) {
    $failureText = "$($failures.Count) of $($changed.Count + $unchanged.Count + $failures.Count) user(s) could not be processed for '$groupName'. The Failed table names the reason per user."
    Write-Error $failureText -ErrorAction Continue
    throw $failureText
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
