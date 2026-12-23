<#
	.SYNOPSIS
	Add this user to a predefined set of groups

	.DESCRIPTION
	Adds this user to one or more Entra ID groups. The groups come from a template that an administrator defines in the runbook customization, so the person running it picks a template instead of individual groups.

	.PARAMETER UserId
	Object ID of the user the runbook acts on. Set by the portal from the selected user.

	.PARAMETER GroupsTemplate
	Template that decides which groups the user joins. The available templates are set up in the runbook customization.

	.PARAMETER GroupsString
	Groups to add the user to, separated by commas. Usually filled in by the selected template.

	.PARAMETER UseDisplaynames
	Whether the group list contains display names instead of object IDs. Preset in the runbook customization.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"UserId": {
				"Hide": true
			},
			"GroupsTemplate": {
				"DisplayName": "Group template"
			},
			"GroupsString": {
				"DisplayName": "Groups"
			},
			"CallerName": {
				"Hide": true
			},
			"UseDisplaynames": {
				"Hide": true
			}
		}
	}
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }

# Suppress false positive from PSScriptAnalyzer - GroupsTemplate is used to populate GroupsString via RJ Portal Customization
[Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSReviewUnusedParameter", "GroupsTemplate")]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript( { Use-RJInterface -Type Graph -Entity User -DisplayName "User" } )]
    [String] $UserId,
    # GroupsTemplate is not used directly, but is used to populate the GroupsString parameter via RJ Portal Customization
    [string] $GroupsTemplate,
    [Parameter(Mandatory = $true)]
    [string] $GroupsString,
    # $UseDisplayname = $false: GroupsString contains Group object ids, $true: GroupsString contains Group displayNames
    [bool] $UseDisplaynames = $true,
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.2"
Write-RjRbLog -Message "Version: $Version" -Verbose

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph: $($_.Exception.Message)" -ErrorAction Continue
    throw
}
# Return PSCustomObjects like the earlier RunbookHelper calls
$PSDefaultParameterValues['Invoke-MgGraphRequest:OutputType'] = 'PSObject'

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
    <#
        .SYNOPSIS
        Tells whether a failed Invoke-MgGraphRequest call was answered with 404 Not Found.
    #>
    param(
        [System.Management.Automation.ErrorRecord]$ErrorRecord
    )

    $response = $ErrorRecord.Exception.Response
    if ($response -and $response.StatusCode) {
        return ([int]$response.StatusCode -eq 404)
    }
    return ($ErrorRecord.Exception.Message -match 'NotFound|\b404\b')
}

if (-not $GroupsString) {
    "## Please prepare Groups Templates before using this runbook."
    "## See this runbooks source for an example."
    throw("No GroupsString provided")
}

# Trim the entries and drop empty ones: an empty entry ("id1,,id2" or a trailing comma) must never address /groups itself
$GroupNames = @($GroupsString.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($GroupNames.Count -eq 0) {
    "## The group list '$GroupsString' contains no group."
    throw("No GroupsString provided")
}

# All groups are resolved and validated before the user is added to any of them
$AADGroups = @()
if ($UseDisplaynames) {
    foreach ($GroupName in $GroupNames) {
        # Double the apostrophes so a name like "Sales O'Brien" stays a valid filter value
        $groupFilter = [uri]::EscapeDataString("displayName eq '$($GroupName -replace "'", "''")'")
        try {
            $targetGroup = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=$groupFilter&`$select=id,displayName")
        }
        catch {
            "## Could not look up the group with name '$GroupName' in Entra ID."
            throw
        }
        if ($targetGroup.Count -eq 0) {
            "## Group with name '$GroupName' not found in Entra ID."
            throw("Group not found");
        }
        if ($targetGroup.Count -gt 1) {
            "## Multiple groups with name '$GroupName' found in Entra ID."
            "## Recommendation: Use Group object ids instead of displayNames."
            throw("Group not unique")
        }
        if ($AADGroups.id -notcontains $targetGroup[0].id) {
            $AADGroups += $targetGroup[0]
        }
    }
}
else {
    # Only an object ID addresses exactly one group; reject every other entry before the first lookup
    $guidPattern = '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
    $invalidGroupIds = @($GroupNames | Where-Object { $_ -notmatch $guidPattern })
    if ($invalidGroupIds.Count -gt 0) {
        foreach ($invalidGroupId in $invalidGroupIds) {
            "## '$invalidGroupId' is not a group object ID. Group display names need UseDisplaynames to be turned on."
        }
        throw("Invalid group ID")
    }

    foreach ($GroupId in $GroupNames) {
        try {
            $targetGroup = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupId)?`$select=id,displayName" -Method GET -ErrorAction Stop
        }
        catch {
            if (Test-GraphNotFound -ErrorRecord $_) {
                "## Group with ID '$GroupId' not found in Entra ID."
                throw("Group not found");
            }
            Write-Error "Failed to read the group with ID '$GroupId': $($_.Exception.Message)" -ErrorAction Continue
            throw
        }
        if (-not $targetGroup -or $targetGroup.id -ne $GroupId) {
            "## Group with ID '$GroupId' not found in Entra ID."
            throw("Group not found");
        }
        if ($AADGroups.id -notcontains $targetGroup.id) {
            $AADGroups += $targetGroup
        }
    }
}

$failedGroups = @()
foreach ($AADGroup in $AADGroups) {
    try {
        $AADGroupMembers = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$($AADGroup.id)/members?`$select=id" | ForEach-Object { $_.id })
        if ($AADGroupMembers -notcontains $UserId) {
            $GroupJson = @{ "members@odata.bind" = @("https://graph.microsoft.com/v1.0/directoryObjects/$UserId") } | ConvertTo-Json
            Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($AADGroup.id)" -Method PATCH -Body $GroupJson -ContentType "application/json" -ErrorAction Stop | Out-Null
            "## Added user to group '$($AADGroup.displayName)'"
        }
        else {
            "## User is already member of '$($AADGroup.displayName)'. Skipping."
        }
    }
    catch {
        Write-Error "Failed to add the user to group '$($AADGroup.displayName)': $($_.Exception.Message)" -ErrorAction Continue
        $failedGroups += $AADGroup.displayName
    }
}

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

if ($failedGroups.Count -gt 0) {
    "## The user could not be added to $($failedGroups.Count) of $($AADGroups.Count) group(s): $($failedGroups -join ', ')"
    throw("Adding the user failed for $($failedGroups.Count) group(s)")
}