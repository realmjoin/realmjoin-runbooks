<#
	.SYNOPSIS
	List users excluded from Conditional Access and the policies involved

	.DESCRIPTION
	Lists every user who is excluded from at least one Conditional Access policy that is switched on or in report-only mode. Users count when they are excluded directly or as a member of an excluded group, including nested groups. Each user appears once, with the policies and groups involved. A second table shows the exclusions per policy, including excluded roles and guest types. Nothing is changed. The report can be sent by email or provided as a download link.

	.PARAMETER EmailFrom
	Sender address of the report email. Taken from the tenant setting RJReport.EmailSender.

	.PARAMETER BrandingHeaderImageUrl
	Header image of the report email (HTTPS URL, PNG/JPEG/GIF, max 200 KB). Taken from the tenant setting RJReport.Branding.HeaderImageUrl; the default RealmJoin header is used when empty.

	.PARAMETER BrandingFooterImageUrl
	Footer image of the report email (HTTPS URL, PNG/JPEG/GIF, max 200 KB). Taken from the tenant setting RJReport.Branding.FooterImageUrl; the default RealmJoin footer is used when empty.

	.PARAMETER BrandingFooterLink
	Link behind the footer image of the report email. Taken from the tenant setting RJReport.Branding.FooterLink; realmjoin.com is used when empty.

	.PARAMETER BrandingAccentColor
	Accent color of the report email as a 6-digit hex value. Taken from the tenant setting RJReport.Branding.AccentColor; the RealmJoin default is used when empty or invalid.

	.PARAMETER BrandingTextColor
	Text color of the report email as a 6-digit hex value. Taken from the tenant setting RJReport.Branding.TextColor; the RealmJoin default is used when empty or invalid.

	.PARAMETER SendEmailReport
	Send the report to the recipient email address.

	.PARAMETER EmailTo
	Send the report to these addresses. Separate several with commas; each recipient gets a separate email.

	.PARAMETER ReportFileFormat
	Deliver the report as CSV, as an Excel workbook, or both.

	.PARAMETER CreateDownloadLink
	Also upload the report and return a download link that expires after a few days.

	.PARAMETER ContainerName
	Storage container the report files are uploaded to. Set per runbook.

	.PARAMETER ResourceGroupName
	Resource group of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.ResourceGroup.

	.PARAMETER StorageAccountName
	Storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.StorageAccountName.

	.PARAMETER SubscriptionId
	Subscription ID of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.SubscriptionId; the subscription the managed identity signs in to is used when empty.

	.PARAMETER LinkExpiryDays
	Number of days a download link stays valid. Taken from the tenant setting RJReport.StorageAccount.LinkExpiryDays.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"EmailFrom": {
				"Hide": true
			},
			"BrandingHeaderImageUrl": {
				"Hide": true
			},
			"BrandingFooterImageUrl": {
				"Hide": true
			},
			"BrandingFooterLink": {
				"Hide": true
			},
			"BrandingAccentColor": {
				"Hide": true
			},
			"BrandingTextColor": {
				"Hide": true
			},
			"SendEmailReport": {
				"Hide": true
			},
			"EmailTo": {
				"DisplayName": "Recipient email address(es)",
				"Hide": true
			},
			"ReportFileFormat": {
				"DisplayName": "Report file format",
				"Hide": true,
				"Select": {
					"Options": [
						{ "Display": "CSV & XLSX", "ParameterValue": "CSV & XLSX" },
						{ "Display": "CSV only", "ParameterValue": "CSV only" },
						{ "Display": "XLSX only", "ParameterValue": "XLSX only" }
					],
					"ShowValue": false
				}
			},
			"CreateDownloadLink": {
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
			"CallerName": {
				"Hide": true
			}
		},
		"ParameterList": [
			{
				"DisplayName": "Report delivery",
				"DisplayAfter": "EmailFrom",
				"Select": {
					"Options": [
						{
							"Display": "Output Data only",
							"ParameterValue": "Output Data only",
							"Customization": {
								"Default": { "SendEmailReport": false, "CreateDownloadLink": false },
								"Hide": [ "EmailTo", "ReportFileFormat" ]
							}
						},
						{
							"Display": "Also email the report",
							"ParameterValue": "Also email the report",
							"Customization": {
								"Default": { "SendEmailReport": true, "CreateDownloadLink": false },
								"Show": [ "EmailTo", "ReportFileFormat" ],
								"Mandatory": [ "EmailTo" ]
							}
						},
						{
							"Display": "Also create a download link",
							"ParameterValue": "Also create a download link",
							"Customization": {
								"Default": { "SendEmailReport": false, "CreateDownloadLink": true },
								"Show": [ "ReportFileFormat" ],
								"Hide": [ "EmailTo" ]
							}
						},
						{
							"Display": "Also email & download link",
							"ParameterValue": "Also email & download link",
							"Customization": {
								"Default": { "SendEmailReport": true, "CreateDownloadLink": true },
								"Show": [ "EmailTo", "ReportFileFormat" ],
								"Mandatory": [ "EmailTo" ]
							}
						}
					]
				},
				"Default": "Output Data only"
			}
		]
	}
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }
#Requires -Modules @{ModuleName = "Az.Accounts"; ModuleVersion = "5.5.2" }

param(
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.EmailSender" } )]
    [string]$EmailFrom,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.HeaderImageUrl" } )]
    [string]$BrandingHeaderImageUrl,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.FooterImageUrl" } )]
    [string]$BrandingFooterImageUrl,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.FooterLink" } )]
    [string]$BrandingFooterLink,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.AccentColor" } )]
    [string]$BrandingAccentColor,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.TextColor" } )]
    [string]$BrandingTextColor,
    [bool]$SendEmailReport = $false,
    [string]$EmailTo,
    [ValidateSet('CSV only', 'CSV & XLSX', 'XLSX only')]
    [string]$ReportFileFormat = 'CSV & XLSX',
    [bool]$CreateDownloadLink = $false,
    [string]$ContainerName = "report-ca-excluded-users",
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.ResourceGroup" } )]
    [string]$ResourceGroupName,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.StorageAccountName" } )]
    [string]$StorageAccountName,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.SubscriptionId" } )]
    [string]$SubscriptionId,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.LinkExpiryDays" } )]
    [ValidateRange(1, 3650)]
    [int]$LinkExpiryDays = 6,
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
Write-RjRbLog -Message "EmailFrom: $EmailFrom" -Verbose
Write-RjRbLog -Message "BrandingHeaderImageUrl: $BrandingHeaderImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterImageUrl: $BrandingFooterImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterLink: $BrandingFooterLink" -Verbose
Write-RjRbLog -Message "BrandingAccentColor: $BrandingAccentColor" -Verbose
Write-RjRbLog -Message "BrandingTextColor: $BrandingTextColor" -Verbose
Write-RjRbLog -Message "SendEmailReport: $SendEmailReport" -Verbose
Write-RjRbLog -Message "EmailTo: $EmailTo" -Verbose
Write-RjRbLog -Message "ReportFileFormat: $ReportFileFormat" -Verbose
Write-RjRbLog -Message "CreateDownloadLink: $CreateDownloadLink" -Verbose
Write-RjRbLog -Message "ContainerName: $ContainerName" -Verbose
Write-RjRbLog -Message "ResourceGroupName: $ResourceGroupName" -Verbose
Write-RjRbLog -Message "StorageAccountName: $StorageAccountName" -Verbose
Write-RjRbLog -Message "SubscriptionId: $SubscriptionId" -Verbose
Write-RjRbLog -Message "LinkExpiryDays: $LinkExpiryDays" -Verbose

#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################

# A sender address is required before any mail can be sent
if (($SendEmailReport -or $EmailTo) -and -not $EmailFrom) {
    Write-Error "The sender email address is missing. Configure the tenant setting RJReport.EmailSender in the runbook customization (https://docs.realmjoin.com/automation/runbooks/runbook-report-settings)." -ErrorAction Continue
    throw "Missing email sender configuration (RJReport.EmailSender)"
}

# Email delivery needs a recipient
if ($SendEmailReport -and -not $EmailTo) {
    Write-Error "Email delivery is selected but no recipient email address was provided." -ErrorAction Continue
    throw "Missing recipient email address (EmailTo)"
}

# A target storage account is required to create a download link
if ($CreateDownloadLink -and ((-not $ResourceGroupName) -or (-not $StorageAccountName))) {
    Write-Error "A target storage account is required to create a download link. Configure the RJReport.StorageAccount.* tenant settings in the runbook customization (https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) or pass ResourceGroupName and StorageAccountName when starting the runbook." -ErrorAction Continue
    throw "Missing storage account configuration (RJReport.StorageAccount.ResourceGroup / RJReport.StorageAccount.StorageAccountName)"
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

# Returns the object, or $null when it does not exist. Any other error stops the run: an incomplete list of
# exclusions must not look like a complete one.
function Get-GraphObjectOrNull {
    param([string]$Uri, [string]$What)
    try {
        return Invoke-MgGraphRequest -Uri $Uri -Method GET -ErrorAction Stop
    }
    catch {
        $statusCode = $_.Exception.Response.StatusCode
        if ($null -ne $statusCode -and [int]$statusCode -eq 404) {
            return $null
        }
        Write-Error "Could not read $($What): $(Get-GraphErrorText -ErrorRecord $_)" -ErrorAction Continue
        throw
    }
}

# Makes a value safe for a cell of a Markdown table in the report email
function ConvertTo-MarkdownCell {
    param([AllowNull()]$Value)
    return ("$Value" -replace '\|', '/' -replace '\r?\n', ' ')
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
    Write-Error "Failed to connect to Microsoft Graph: $($_.Exception.Message)" -ErrorAction Continue
    throw
}

# Tenant display name for the email subject, the email body and the report file names (needs Organization.Read.All)
Write-Output "Retrieving tenant information..."
$tenantDisplayName = "Unknown Tenant"
try {
    $organizationResponse = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/organization?`$select=displayName" -Method GET -ErrorAction Stop
    if ($organizationResponse.value -and $organizationResponse.value.Count -gt 0) {
        $tenantDisplayName = $organizationResponse.value[0].displayName
    }
    Write-Output "Tenant: $tenantDisplayName"
}
catch {
    Write-RjRbLog -Message "Failed to retrieve tenant information: $($_.Exception.Message)" -Verbose
}

#endregion Connect Part

########################################################
#region     Data Collection
########################################################

Write-Output ""
Write-Output "## Collecting the Conditional Access policies and their exclusions..."

# The beta endpoint, because v1.0 leaves out policies that use a preview feature without saying so
$policies = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/beta/identity/conditionalAccess/policies")
$activePolicies = @($policies | Where-Object { $_.state -in 'enabled', 'enabledForReportingButNotEnforced' } | Sort-Object { $_.displayName })
Write-Output "Policies: $($policies.Count), of these switched on or report-only: $($activePolicies.Count)"

# Object IDs only: excludeUsers can also hold keywords such as GuestsOrExternalUsers
$guidPattern = '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
$excludedUserIds = @($activePolicies | ForEach-Object { $_.conditions.users.excludeUsers } | Where-Object { "$_" -match $guidPattern } | Sort-Object -Unique)
$excludedGroupIds = @($activePolicies | ForEach-Object { $_.conditions.users.excludeGroups } | Where-Object { "$_" -match $guidPattern } | Sort-Object -Unique)
$excludedRoleIds = @($activePolicies | ForEach-Object { $_.conditions.users.excludeRoles } | Where-Object { $_ } | Sort-Object -Unique)
Write-Output "Excluded accounts: $($excludedUserIds.Count), excluded groups: $($excludedGroupIds.Count), excluded roles: $($excludedRoleIds.Count)"

$userSelect = "id,displayName,userPrincipalName,userType,accountEnabled"

# Every excluded user by object ID. Deleted users and groups stay in a policy, so a missing object is no error.
$directoryUsers = @{}
foreach ($userId in $excludedUserIds) {
    $user = Get-GraphObjectOrNull -Uri "https://graph.microsoft.com/v1.0/users/$($userId)?`$select=$userSelect" -What "the excluded user '$userId'"
    if ($user) { $directoryUsers[$userId] = $user }
}

# Members of the excluded groups. Conditional Access applies to nested groups as well, so the transitive members count.
$excludedGroups = @{}
if ($excludedGroupIds.Count -gt 0) {
    Write-Output "Reading the members of the excluded groups (this may take a while for large groups)..."
}
foreach ($groupId in $excludedGroupIds) {
    $group = Get-GraphObjectOrNull -Uri "https://graph.microsoft.com/v1.0/groups/$($groupId)?`$select=id,displayName" -What "the excluded group '$groupId'"
    if (-not $group) { continue }

    $membersUri = "https://graph.microsoft.com/v1.0/groups/$groupId/transitiveMembers/microsoft.graph.user?`$select=$userSelect&`$top=999&`$count=true"
    $PSDefaultParameterValues['Invoke-MgGraphRequest:Headers'] = @{ ConsistencyLevel = 'eventual' }
    try {
        $members = @(Get-GraphPagedResult -Uri $membersUri)
    }
    finally {
        $PSDefaultParameterValues.Remove('Invoke-MgGraphRequest:Headers')
    }
    foreach ($member in $members) {
        if (-not $directoryUsers.ContainsKey([string]$member.id)) { $directoryUsers[[string]$member.id] = $member }
    }
    $excludedGroups[$groupId] = @{ Name = [string]$group.displayName; MemberIds = @($members | ForEach-Object { [string]$_.id }) }
}

# Role names are a convenience: without the permission the report shows the role template IDs
$roleNames = @{}
if ($excludedRoleIds.Count -gt 0) {
    try {
        foreach ($role in (Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/directoryRoleTemplates?`$select=id,displayName" -Method GET -ErrorAction Stop).value) {
            $roleNames[[string]$role.id] = [string]$role.displayName
        }
    }
    catch {
        Write-RjRbLog -Message "The role names could not be read, the role template IDs are shown instead: $(Get-GraphErrorText -ErrorRecord $_)" -Verbose
    }
}

#endregion Data Collection

########################################################
#region     Data Processing
########################################################

Write-Output ""
Write-Output "## Processing data..."

$exclusionsByUser = @{}
$policyRows = [System.Collections.Generic.List[object]]::new()
$deletedRows = [System.Collections.Generic.List[object]]::new()
$policiesWithRoles = 0
$policiesWithGuestTypes = 0

foreach ($policy in $activePolicies) {
    $policyUsers = $policy.conditions.users
    $policyState = if ($policy.state -eq 'enabled') { "On" } else { "Report-only" }
    $policyLabel = if ($policy.state -eq 'enabled') { [string]$policy.displayName } else { "$($policy.displayName) (report-only)" }
    $policyUserIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    $directCount = 0
    $groupNames = @()

    # Users excluded by name (Group is empty) and through a group, one pair per user and way
    $matchedUsers = [System.Collections.Generic.List[object]]::new()
    foreach ($userId in @($policyUsers.excludeUsers | Where-Object { "$_" -match $guidPattern } | Sort-Object -Unique)) {
        if ($directoryUsers.ContainsKey($userId)) {
            $directCount++
            $matchedUsers.Add(@{ Id = $userId; Group = "" })
        }
        else {
            $deletedRows.Add([PSCustomObject]@{ Policy = [string]$policy.displayName; Type = "User"; ObjectId = $userId })
        }
    }
    foreach ($groupId in @($policyUsers.excludeGroups | Where-Object { "$_" -match $guidPattern } | Sort-Object -Unique)) {
        if ($excludedGroups.ContainsKey($groupId)) {
            $groupNames += $excludedGroups[$groupId].Name
            foreach ($memberId in $excludedGroups[$groupId].MemberIds) {
                $matchedUsers.Add(@{ Id = $memberId; Group = $excludedGroups[$groupId].Name })
            }
        }
        else {
            $deletedRows.Add([PSCustomObject]@{ Policy = [string]$policy.displayName; Type = "Group"; ObjectId = $groupId })
        }
    }

    foreach ($match in $matchedUsers) {
        if (-not $exclusionsByUser.ContainsKey($match.Id)) {
            $exclusionsByUser[$match.Id] = @{
                Direct   = $false
                Groups   = [System.Collections.Generic.SortedSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
                Policies = [System.Collections.Generic.List[string]]::new()
            }
        }
        $entry = $exclusionsByUser[$match.Id]
        if ($match.Group) { [void]$entry.Groups.Add($match.Group) } else { $entry.Direct = $true }
        if ($policyUserIds.Add($match.Id)) { $entry.Policies.Add($policyLabel) }
    }

    # Roles and guest types are shown per policy only: they do not name single users
    $roleTexts = @($policyUsers.excludeRoles | Where-Object { $_ } | ForEach-Object { if ($roleNames["$_"]) { $roleNames["$_"] } else { "$_" } } | Sort-Object)
    if ($roleTexts.Count -gt 0) { $policiesWithRoles++ }
    $guestTypes = if ($policyUsers.excludeGuestsOrExternalUsers.guestOrExternalUserTypes) {
        @("$($policyUsers.excludeGuestsOrExternalUsers.guestOrExternalUserTypes)" -split ',' | ForEach-Object { $_.Trim() }) -join '; '
    }
    elseif (@($policyUsers.excludeUsers) -contains 'GuestsOrExternalUsers') {
        "All guest and external users"
    }
    else {
        ""
    }
    if ($guestTypes) { $policiesWithGuestTypes++ }

    if ($policyUserIds.Count -gt 0 -or $groupNames.Count -gt 0 -or $roleTexts.Count -gt 0 -or $guestTypes) {
        $policyRows.Add([PSCustomObject]@{
                Policy         = [string]$policy.displayName
                State          = $policyState
                ExcludedUsers  = $policyUserIds.Count
                NamedDirectly  = $directCount
                ExcludedGroups = @($groupNames | Sort-Object) -join '; '
                ExcludedRoles  = $roleTexts -join '; '
                GuestTypes     = $guestTypes
            })
    }
}

$userRows = @(foreach ($userId in $exclusionsByUser.Keys) {
        $user = $directoryUsers[$userId]
        $entry = $exclusionsByUser[$userId]
        [PSCustomObject]@{
            UserPrincipalName = [string]$user.userPrincipalName
            DisplayName       = [string]$user.displayName
            UserType          = if ($user.userType) { [string]$user.userType } else { "Unknown" }
            AccountEnabled    = $user.accountEnabled
            ExcludedAs        = if ($entry.Direct -and $entry.Groups.Count -gt 0) { "User and group member" } elseif ($entry.Direct) { "User" } else { "Group member" }
            Groups            = $entry.Groups -join '; '
            PolicyCount       = $entry.Policies.Count
            Policies          = $entry.Policies -join '; '
        }
    }) | Sort-Object -Property UserPrincipalName
$userRows = @($userRows)

$directUserCount = @($exclusionsByUser.Values | Where-Object { $_.Direct }).Count
$guestCount = @($userRows | Where-Object { $_.UserType -eq 'Guest' }).Count
$summaryValues = [ordered]@{
    'Excluded users'                 = $userRows.Count
    'Named directly in a policy'     = $directUserCount
    'Only through a group'           = $userRows.Count - $directUserCount
    'Members'                        = $userRows.Count - $guestCount
    'Guests'                         = $guestCount
    'Disabled accounts'              = @($userRows | Where-Object { $_.AccountEnabled -eq $false }).Count
    'Policies on or report-only'     = $activePolicies.Count
    'Policies excluding roles'       = $policiesWithRoles
    'Policies excluding guest types' = $policiesWithGuestTypes
    'Deleted users or groups listed' = @($deletedRows | Select-Object -ExpandProperty ObjectId -Unique).Count
}

Write-Output ""
Write-Output "Summary"
Write-Output "---------------------"
foreach ($metric in $summaryValues.Keys) {
    Write-Output "$($metric): $($summaryValues[$metric])"
}

# Same names for the Output Data tables, the worksheets and (without spaces) the CSV files
$reportTables = [ordered]@{
    'Excluded users'     = $userRows
    'Policy exclusions'  = @($policyRows)
    'Deleted exclusions' = @($deletedRows)
}
$reportRowCount = ($reportTables.Values | ForEach-Object { $_.Count } | Measure-Object -Sum).Sum

#endregion Data Processing

########################################################
#region     Report File Export
########################################################

$reportFiles = @()
$csvFiles = @()
$xlsxFile = $null
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) "CAExcludedUsers_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
$safeTenantName = $tenantDisplayName -replace '[\\/:*?"<>|]', '_'
$fileNameBase = "CAExcludedUsers_$($safeTenantName)_$(Get-Date -Format 'yyyyMMdd')"

# Report files are only needed when they are attached to an email and/or uploaded for a download link
if (($SendEmailReport -or $CreateDownloadLink) -and $reportRowCount -gt 0) {
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    Write-RjRbLog -Message "Created temp directory: $tempDir" -Verbose

    if ($ReportFileFormat -ne 'XLSX only') {
        foreach ($tableName in $reportTables.Keys) {
            $rows = $reportTables[$tableName]
            if ($rows.Count -eq 0) { continue }
            $csvSuffix = [System.Globalization.CultureInfo]::InvariantCulture.TextInfo.ToTitleCase($tableName) -replace ' ', ''
            $csvFile = Join-Path $tempDir "$($fileNameBase)_$($csvSuffix).csv"
            $rows | Export-Csv -Path $csvFile -NoTypeInformation -Encoding UTF8
            $csvFiles += $csvFile
            $reportFiles += $csvFile
            Write-RjRbLog -Message "Exported $($rows.Count) row(s) to CSV: $csvFile" -Verbose
        }
    }

    if ($ReportFileFormat -ne 'CSV only') {
        $xlsxFile = Join-Path $tempDir "$fileNameBase.xlsx"
        $worksheets = [ordered]@{}
        foreach ($tableName in $reportTables.Keys) {
            if ($reportTables[$tableName].Count -gt 0) { $worksheets[$tableName] = @($reportTables[$tableName]) }
        }

        $workbookCoverSheet = [ordered]@{
            Title             = 'Users excluded from Conditional Access'
            Tenant            = $tenantDisplayName
            Generated         = "$((Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm')) UTC"
            'Runbook Version' = $Version
        }
        foreach ($metric in $summaryValues.Keys) { $workbookCoverSheet["Count: $metric"] = $summaryValues[$metric] }

        Export-RjRbXlsx -Worksheets $worksheets -Path $xlsxFile -CoverSheet $workbookCoverSheet
        $reportFiles += $xlsxFile
        Write-RjRbLog -Message "Exported $($worksheets.Count) worksheet(s) to XLSX: $xlsxFile" -Verbose
    }

    Write-Output ""
    Write-Output "Report file export completed: $($reportFiles.Count) file(s) created."
}
elseif ($reportRowCount -eq 0) {
    Write-RjRbLog -Message "No exclusions - skipping the report file export" -Verbose
}

#endregion Report File Export

########################################################
#region     Upload / Download Link
########################################################

if ($CreateDownloadLink) {
    Write-Output ""
    if ($reportFiles.Count -gt 0) {
        Write-Output "## Uploading the report file(s) to the storage account..."

        # Publish-RjRbFilesToStorageContainer authenticates against Azure (Az.Accounts) and
        # transparently connects the managed identity if no Az context is active.
        try {
            $uploadResults = Publish-RjRbFilesToStorageContainer `
                -FilePaths $reportFiles `
                -ContainerName $ContainerName `
                -ResourceGroupName $ResourceGroupName `
                -StorageAccountName $StorageAccountName `
                -SubscriptionId $SubscriptionId `
                -LinkExpiryDays $LinkExpiryDays `
                -AddBlobNamePrefix $true
        }
        catch {
            Write-Error "Failed to upload the report file(s) to storage account '$StorageAccountName': $($_.Exception.Message). The managed identity needs the 'Reader and Data Access' role on the storage account." -ErrorAction Continue
            throw
        }

        foreach ($uploadResult in $uploadResults) {
            Write-Output ""
            Write-Output "Download link ($($uploadResult.BlobName)) - expires $($uploadResult.EndTime):"
            $uploadResult.SASLink | Out-String | Write-Output
        }
    }
    else {
        Write-Output "No exclusions found - skipping the upload."
    }
}

#endregion Upload / Download Link

########################################################
#region     Send Email Report
########################################################

$brandingMailParams = @{}

if ($SendEmailReport -and $EmailTo) {
    Write-Output ""
    Write-Output "## Sending the email report to '$EmailTo'..."

    $emailSubject = "Users excluded from Conditional Access - $tenantDisplayName - $(Get-Date -Format 'yyyy-MM-dd')"

    $summaryLines = @("| Metric | Count |", "|--------|-------|")
    foreach ($metric in $summaryValues.Keys) {
        $summaryLines += "| **$metric** | $($summaryValues[$metric]) |"
    }
    $summaryTable = $summaryLines -join "`n"

    # The preview is capped, the attached files hold every row
    $previewRows = @($userRows | Select-Object -First 25)
    $previewTable = if ($previewRows.Count -gt 0) {
        $tableLines = @("| User | Type | Excluded as | Policies |", "|---|---|---|---|")
        foreach ($row in $previewRows) {
            $tableLines += "| $(ConvertTo-MarkdownCell $row.UserPrincipalName) | $($row.UserType) | $($row.ExcludedAs) | $($row.PolicyCount) |"
        }
        $tableLines -join "`n"
    }
    else {
        "No user is excluded from a policy by name or through a group."
    }
    $xlsxFileName = if ($xlsxFile) { Split-Path -Path $xlsxFile -Leaf } else { "the Excel workbook" }
    $attachmentText = if ($reportFiles.Count -gt 0) {
        "The attached report file(s) contain all excluded users with their policies and groups, and the exclusions per policy."
    }
    else {
        "No files are attached, because no policy has an exclusion."
    }

    $markdownContent = @"
# Users excluded from Conditional Access

Tenant: **$tenantDisplayName**

## Summary

$summaryTable

## Excluded users (first $($previewRows.Count) of $($userRows.Count))

$previewTable

## Attachments

$attachmentText

---

*This email was automatically generated. Please do not reply to this email.*
"@

    # Body used when only the workbook can be attached because the CSV files exceed the attachment size limit
    $markdownFallback = @"
# Users excluded from Conditional Access

Tenant: **$tenantDisplayName**

## Summary

$summaryTable

## Attachments

- **$xlsxFileName**: Excel workbook with the complete data set

> **Note:** The CSV files were not attached because they exceed the email attachment size limit. Select the download link option to obtain the CSV files.

---

*This email was automatically generated. Please do not reply to this email.*
"@

    # Resolve optional tenant email branding once per run (never fails the send)
    $brandingMailParams = Get-RjRbBrandingMailParams -HeaderImageUrl $BrandingHeaderImageUrl -FooterImageUrl $BrandingFooterImageUrl -FooterLink $BrandingFooterLink -AccentColor $BrandingAccentColor -TextColor $BrandingTextColor

    try {
        $emailParams = @{
            EmailFrom             = $EmailFrom
            EmailTo               = $EmailTo
            Subject               = $emailSubject
            MarkdownContent       = $markdownContent
            TenantDisplayName     = $tenantDisplayName
            ReportVersion         = $Version
            UseNativeGraphRequest = $true
        }

        if ($reportFiles.Count -eq 0) {
            # No exclusions, no files - still send the report so the recipient knows the run happened
            Send-RjRbReportEmail @emailParams @brandingMailParams
        }
        elseif ($ReportFileFormat -eq 'CSV & XLSX' -and $csvFiles.Count -gt 0 -and $xlsxFile -and (Test-Path -Path $xlsxFile)) {
            # Both formats attached; the built-in size guard falls back to the workbook alone if the set is too large
            Send-RjRbReportEmail @emailParams @brandingMailParams -Attachments $reportFiles -FallbackAttachments @($xlsxFile) -FallbackMarkdownContent $markdownFallback
        }
        else {
            Send-RjRbReportEmail @emailParams @brandingMailParams -Attachments $reportFiles
        }

        Write-RjRbLog -Message "Email report sent to: $EmailTo" -Verbose
        Write-Output "Email report sent to '$EmailTo'."
    }
    catch {
        Write-Error "Failed to send the email report: $($_.Exception.Message)" -ErrorAction Continue
        throw
    }
}
else {
    Write-RjRbLog -Message "Email delivery not selected - email report skipped" -Verbose
}

#endregion Send Email Report

########################################################
#region     Structured Output (Output Data)
########################################################

# Emitted last so the tables are not interleaved with the progress output. Every table has its own
# RjTableTitle marker; a marker is only written when rows follow it.
Write-Output ""

Write-Output ([PSCustomObject]@{ RjTableTitle = "Summary" })
Write-Output @(foreach ($metric in $summaryValues.Keys) { [PSCustomObject]@{ Metric = $metric; Value = [int]$summaryValues[$metric] } })

$emptyTableTexts = @{
    'Excluded users'     = "No user is excluded from a policy by name or through a group."
    'Policy exclusions'  = "No policy that is switched on or report-only has an exclusion."
    'Deleted exclusions' = "No deleted users or groups are listed in the policies."
}
foreach ($tableName in $reportTables.Keys) {
    $rows = $reportTables[$tableName]
    if ($rows.Count -gt 0) {
        Write-Output "$($rows.Count) row(s) in '$tableName':"
        Write-Output ([PSCustomObject]@{ RjTableTitle = $tableName })
        Write-Output $rows
    }
    else {
        Write-Output $emptyTableTexts[$tableName]
    }
}

#endregion Structured Output (Output Data)

########################################################
#region     Cleanup
########################################################

# Remove the temporary report files, if any were created
foreach ($reportFilePath in $reportFiles) {
    if ($reportFilePath -and (Test-Path -Path $reportFilePath)) {
        try {
            Remove-Item -Path $reportFilePath -Force -ErrorAction Stop
            Write-RjRbLog -Message "Removed temporary report file: $reportFilePath" -Verbose
        }
        catch {
            Write-RjRbLog -Message "Failed to remove temporary report file '$reportFilePath': $($_.Exception.Message)" -Verbose
        }
    }
}
if ($tempDir -and (Test-Path -Path $tempDir)) {
    Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}

# Remove the downloaded branding images, if any were used
foreach ($brandingKey in @('HeaderImage', 'FooterImage')) {
    if ($brandingMailParams -and $brandingMailParams.ContainsKey($brandingKey) -and (Test-Path -LiteralPath $brandingMailParams[$brandingKey])) {
        Remove-Item -LiteralPath $brandingMailParams[$brandingKey] -Force -ErrorAction SilentlyContinue
    }
}

if (Get-MgContext -ErrorAction SilentlyContinue) {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
