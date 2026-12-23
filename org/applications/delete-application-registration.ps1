<#
	.SYNOPSIS
	Delete an application registration and its service principal

	.DESCRIPTION
	Deletes an application registration from Entra ID together with its service principal. Groups assigned to the application are listed and kept; on request, groups that are assigned to no other application and assign no licenses are deleted as well. Applications that still sign users in stop working immediately.

	.PARAMETER ClientId
	Client ID (appId) of the application registration to delete.

	.PARAMETER DeleteAssignedGroups
	Also deletes the assigned groups that are assigned to no other application, assign no licenses and cannot hold Entra ID roles. All other groups are kept and listed. Deleted security groups cannot be restored.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"ClientId": {
				"DisplayName": "Application (client) ID"
			},
			"DeleteAssignedGroups": {
				"DisplayName": "Delete assigned groups?"
			},
			"CallerName": {
				"Hide": true
			}
		}
	}
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }

param(
    [Parameter(Mandatory = $true)]
    [string] $ClientId,
    [bool] $DeleteAssignedGroups = $false,
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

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


########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.1.0"
Write-RjRbLog -Message "Version: $Version" -Verbose
Write-RjRbLog -Message "ClientId: $ClientId" -Verbose
Write-RjRbLog -Message "DeleteAssignedGroups: $DeleteAssignedGroups" -Verbose

#endregion RJ Log Part

########################################################
#region     Connect Part
########################################################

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

$appFilter = [uri]::EscapeDataString("appId eq '$($ClientId -replace "'", "''")'")
try {
    $applications = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/applications?`$filter=$appFilter&`$select=id,appId,displayName")
}
catch {
    Write-Error "Could not look up the application '$ClientId': $($_.Exception.Message)" -ErrorAction Continue
    throw
}
if ($applications.Count -eq 0) {
    Write-Error "Application with AppId '$ClientId' does not exist." -ErrorAction Continue
    throw "Application with AppId '$ClientId' does not exist."
}
$existingApp = $applications[0]
Write-Output "Application: $($existingApp.displayName) ($ClientId)"

# The groups assigned to the application are read before it is deleted, because the assignments go with it
$assignedGroups = [System.Collections.Generic.List[object]]::new()
$servicePrincipalId = $null
$assignmentLookupError = $null
try {
    $servicePrincipals = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/servicePrincipals?`$filter=$appFilter&`$select=id,displayName")
    if ($servicePrincipals.Count -gt 0) {
        $servicePrincipalId = $servicePrincipals[0].id
        $assignments = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/servicePrincipals/$servicePrincipalId/appRoleAssignedTo?`$select=principalId,principalType,principalDisplayName")
        foreach ($assignment in $assignments) {
            if ($assignment.principalType -eq 'Group' -and -not ($assignedGroups | Where-Object { $_.GroupId -eq $assignment.principalId })) {
                $assignedGroups.Add([PSCustomObject]@{ Group = $assignment.principalDisplayName; GroupId = $assignment.principalId; Result = '' })
            }
        }
    }
}
catch {
    $assignmentLookupError = $_.Exception.Message
}
if ($assignmentLookupError) {
    if ($DeleteAssignedGroups) {
        Write-Error "Could not read the groups assigned to '$($existingApp.displayName)', so it is unclear which of them could be deleted: $assignmentLookupError Nothing was changed." -ErrorAction Continue
        throw "The assigned groups of '$($existingApp.displayName)' could not be read."
    }
    Write-Output "WARNING: The groups assigned to the application could not be read ($assignmentLookupError). No group is changed; check them manually."
}
Write-Output "Assigned groups: $($assignedGroups.Count)"

# A group is deleted only when nothing else depends on it that the runbook can see: no other application, no licenses,
# no Entra ID roles. Anything that cannot be checked is kept.
foreach ($group in $assignedGroups) {
    if (-not $DeleteAssignedGroups) {
        $group.Result = "Kept ('Delete assigned groups?' is off)"
        continue
    }
    try {
        $groupDetails = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($group.GroupId)?`$select=id,displayName,assignedLicenses,isAssignableToRole" -Method GET -OutputType PSObject -ErrorAction Stop
        $otherApplications = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$($group.GroupId)/appRoleAssignments?`$select=resourceId,resourceDisplayName" |
                Where-Object { $_.resourceId -ne $servicePrincipalId } | ForEach-Object { $_.resourceDisplayName } | Sort-Object -Unique)
        if ($otherApplications.Count -gt 0) {
            $group.Result = "Kept (also assigned to $($otherApplications -join ', '))"
        }
        elseif (@($groupDetails.assignedLicenses).Count -gt 0) {
            $group.Result = "Kept (assigns licenses)"
        }
        elseif ($groupDetails.isAssignableToRole) {
            $group.Result = "Kept (can hold Entra ID roles)"
        }
        else {
            $group.Result = "To delete"
        }
    }
    catch {
        $group.Result = "Kept (could not be checked: $($_.Exception.Message))"
    }
}

#endregion StatusQuo & Preflight-Check Part

########################################################
#region     Main Part
########################################################

Write-Output ""
Write-Output "Delete the application"
Write-Output "---------------------"

try {
    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/applications/$($existingApp.id)" -Method DELETE -ErrorAction Stop | Out-Null
}
catch {
    Write-Error "Could not delete the application '$($existingApp.displayName)' ($ClientId): $($_.Exception.Message)" -ErrorAction Continue
    throw
}
Write-Output "Deleted the application '$($existingApp.displayName)' ($ClientId) and its service principal."

$failedGroupCount = 0
foreach ($group in @($assignedGroups | Where-Object { $_.Result -eq 'To delete' })) {
    try {
        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($group.GroupId)" -Method DELETE -ErrorAction Stop | Out-Null
        $group.Result = "Deleted"
    }
    catch {
        $failedGroupCount++
        $group.Result = "Delete failed: $($_.Exception.Message)"
    }
}

if ($assignedGroups.Count -gt 0) {
    Write-Output ""
    Write-Output "Assigned groups"
    Write-Output "---------------------"
    foreach ($group in $assignedGroups) {
        Write-Output "- $($group.Group): $($group.Result)"
    }
}
elseif (-not $assignmentLookupError) {
    Write-Output "No groups are assigned to the application."
}

if ($assignedGroups.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Assigned groups' })
    Write-Output ($assignedGroups | Select-Object Group, GroupId, Result)
}

#endregion Main Part

########################################################
#region     Cleanup
########################################################

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

if ($failedGroupCount -gt 0) {
    Write-Error "The application was deleted, but $failedGroupCount assigned group(s) could not be deleted. They are listed above; delete them manually." -ErrorAction Continue
    throw "$failedGroupCount assigned group(s) could not be deleted."
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
