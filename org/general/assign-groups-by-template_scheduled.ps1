<#
    .SYNOPSIS
    Add the users of a group to a predefined set of groups

    .DESCRIPTION
    Adds every user of a source group to the target groups of a template, on a schedule, so a whole population gets the same group set. Users in an exclusion group are skipped. The templates are defined in the runbook customization.

    .PARAMETER SourceGroupId
    Every user in this group is processed.

    .PARAMETER ExclusionGroupId
    Users in this group are skipped. Leave empty to process all users.

    .PARAMETER GroupsTemplate
    Template that decides which groups the users join. The available templates are set up in the runbook customization.

    .PARAMETER GroupsString
    Target groups, separated by commas. Usually filled in by the selected template.

    .PARAMETER UseDisplaynames
    Turn on when the group list holds display names instead of object IDs. Can be preset per template.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "SourceGroupId": {
                "DisplayName": "Source group"
            },
            "ExclusionGroupId": {
                "DisplayName": "Exclusion group"
            },
            "GroupsTemplate": {
                "DisplayName": "Group template"
            },
            "GroupsString": {
                "DisplayName": "Groups"
            },
            "UseDisplaynames": {
                "DisplayName": "Groups given as display names?"
            },
            "CallerName": {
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
    [ValidateScript( { Use-RJInterface -Type Graph -Entity Group -DisplayName "Source group" } )]
    [String] $SourceGroupId,
    [ValidateScript( { Use-RJInterface -Type Graph -Entity Group -DisplayName "Exclusion group" } )]
    [string] $ExclusionGroupId,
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

function Add-TargetGroupMember {
    <#
        .SYNOPSIS
        Adds a set of directory objects to a group in one PATCH request and tells whether it succeeded.
    #>
    param(
        $Group,
        [string[]]$Bindings,
        [string[]]$UserNames
    )

    try {
        $GroupJson = @{ "members@odata.bind" = @($Bindings) } | ConvertTo-Json
        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($Group.id)" -Method PATCH -Body $GroupJson -ContentType "application/json" -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        Write-Error "Failed to add $($Bindings.Count) user(s) to group '$($Group.displayName)' ($($UserNames -join ', ')): $($_.Exception.Message)" -ErrorAction Continue
        return $false
    }
}

if (-not $GroupsString) {
    "## Please prepare Groups Templates before using this runbook."
    "## See this runbooks source for an example."
    throw("No GroupsString provided")
}

try {
    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($SourceGroupId)?`$select=id,displayName" -Method GET -ErrorAction Stop | Out-Null
}
catch {
    if (Test-GraphNotFound -ErrorRecord $_) {
        "## Source Group with ID '$SourceGroupId' not found in Entra ID."
        throw("Source Group not found");
    }
    Write-Error "Failed to read the source group with ID '$SourceGroupId': $($_.Exception.Message)" -ErrorAction Continue
    throw
}
$SourceGroupMembers = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$SourceGroupId/members?`$select=id,userPrincipalName")

$ExclusionGroupMembers = @()
if ($ExclusionGroupId) {
    try {
        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($ExclusionGroupId)?`$select=id,displayName" -Method GET -ErrorAction Stop | Out-Null
    }
    catch {
        if (Test-GraphNotFound -ErrorRecord $_) {
            "## Exclusion Group with ID '$ExclusionGroupId' not found in Entra ID."
            throw("Exclusion Group not found");
        }
        Write-Error "Failed to read the exclusion group with ID '$ExclusionGroupId': $($_.Exception.Message)" -ErrorAction Continue
        throw
    }
    $ExclusionGroupMembers = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$ExclusionGroupId/members?`$select=id")
}

# Trim the entries and drop empty ones: an empty entry ("id1,,id2" or a trailing comma) must never address /groups itself
$TargetGroupNames = @($GroupsString.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($TargetGroupNames.Count -eq 0) {
    "## The group list '$GroupsString' contains no group."
    throw("No GroupsString provided")
}

# All target groups are resolved and validated before the first user is added
$TargetAADGroups = @()
if ($UseDisplaynames) {
    foreach ($GroupName in $TargetGroupNames) {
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
        if ($TargetAADGroups.id -notcontains $targetGroup[0].id) {
            $TargetAADGroups += $targetGroup[0]
        }
    }
}
else {
    # Only an object ID addresses exactly one group; reject every other entry before the first lookup
    $guidPattern = '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
    $invalidGroupIds = @($TargetGroupNames | Where-Object { $_ -notmatch $guidPattern })
    if ($invalidGroupIds.Count -gt 0) {
        foreach ($invalidGroupId in $invalidGroupIds) {
            "## '$invalidGroupId' is not a group object ID. Group display names need UseDisplaynames to be turned on."
        }
        throw("Invalid group ID")
    }

    foreach ($GroupId in $TargetGroupNames) {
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
        if ($TargetAADGroups.id -notcontains $targetGroup.id) {
            $TargetAADGroups += $targetGroup
        }
    }
}

$failedUpdates = @()
foreach ($AADGroup in $TargetAADGroups) {
    "## Processing Group '$($AADGroup.displayName)'"
    try {
        $AADGroupMembers = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$($AADGroup.id)/members?`$select=id" | ForEach-Object { $_.id })
    }
    catch {
        "## Could not read the members of '$($AADGroup.displayName)'. Skipping this group."
        $failedUpdates += "'$($AADGroup.displayName)': members could not be read"
        ""
        continue
    }

    [array] $bindings = @()
    [array] $bindingUserNames = @()
    foreach ($targetUser in $SourceGroupMembers) {
        if ($ExclusionGroupMembers.id -notcontains $targetUser.id) {
            #"## Processing user '$($targetUser.userPrincipalName)'"
            if ($AADGroupMembers -notcontains $targetUser.id) {
                "## - Adding user '$($targetUser.userPrincipalName)'"
                $bindings += "https://graph.microsoft.com/v1.0/directoryObjects/$($targetUser.id)"
                $bindingUserNames += $targetUser.userPrincipalName
            }
            #else {
            #"## User is already member of '$($AADGroup.displayName)'. Skipping."
            #}
            if ($bindings.count -gt 15) {
                if (-not (Add-TargetGroupMember -Group $AADGroup -Bindings $bindings -UserNames $bindingUserNames)) {
                    $failedUpdates += "'$($AADGroup.displayName)': $($bindings.Count) user(s) not added ($($bindingUserNames -join ', '))"
                }
                #"## Updated group '$($AADGroup.displayName)'"
                $bindings = @()
                $bindingUserNames = @()
            }
            #else {
            #    "## Pending: $($bindings.count)"
            #}
        }
    }

    if ($bindings) {
        if (-not (Add-TargetGroupMember -Group $AADGroup -Bindings $bindings -UserNames $bindingUserNames)) {
            $failedUpdates += "'$($AADGroup.displayName)': $($bindings.Count) user(s) not added ($($bindingUserNames -join ', '))"
        }
        #"## Updated group '$($AADGroup.displayName)'."
    }
    ""
}

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

if ($failedUpdates.Count -gt 0) {
    "## $($failedUpdates.Count) update(s) of the $($TargetAADGroups.Count) target group(s) failed:"
    foreach ($failedUpdate in $failedUpdates) {
        "## - $failedUpdate"
    }
    throw("Adding users failed for $($failedUpdates.Count) update(s)")
}