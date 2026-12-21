<#
	.SYNOPSIS
	Remove orphaned and never-enrolled Autopilot registrations

	.DESCRIPTION
	Cleans up Windows Autopilot registrations: devices whose serial number no longer matches any Intune device (orphaned) and, optionally, devices that never enrolled and are older than a given age. By default it only reports what it would delete; deletion has to be switched on explicitly and can include the matching Entra ID device objects. The report can be sent by email or provided as a download link.

	.PARAMETER DeleteMode
	WhatIf only reports the candidates. Delete Autopilot device removes the Autopilot registrations. Delete Autopilot and Entra device also removes the matching Entra ID device objects.

	.PARAMETER GroupTagFilter
	Only devices with one of these Autopilot group tags, separated by commas and matched exactly. Leave empty for all.

	.PARAMETER ManufacturerFilter
	Only these manufacturers, separated by commas; Dell also matches Dell Inc. Leave empty for all.

	.PARAMETER ModelFilter
	Only these models, separated by commas; Surface also matches Surface Laptop 3. Leave empty for all.

	.PARAMETER ExcludeSerialNumbers
	Serial numbers that are never touched, separated by commas. Leave empty to exclude nothing.

	.PARAMETER CleanupOrphanedDevices
	Removes registrations of devices that once contacted Intune but no longer exist there.

	.PARAMETER OrphanedLastContactedDays
	A device counts as orphaned only when its last contact with Intune is older than this many days, so recently active devices are safe.

	.PARAMETER CleanupNeverEnrolledDevices
	Removes registrations of devices that never contacted Intune and are older than "Never-enrolled after (days)".

	.PARAMETER NeverEnrolledAgeDays
	Never-enrolled registrations older than this many days, counted from their creation date, are removed.

	.PARAMETER EmailTo
	Send the cleanup report to these addresses, separated by commas. Leave empty to send no email.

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
			"DeleteMode": {
				"DisplayName": "Deletion mode"
			},
			"GroupTagFilter": {
				"DisplayName": "Group tag filter"
			},
			"ManufacturerFilter": {
				"DisplayName": "Manufacturer filter"
			},
			"ModelFilter": {
				"DisplayName": "Model filter"
			},
			"ExcludeSerialNumbers": {
				"DisplayName": "Exclude serial numbers"
			},
			"CleanupOrphanedDevices": {
				"DisplayName": "Clean up orphaned devices?"
			},
			"OrphanedLastContactedDays": {
				"DisplayName": "Orphaned after (days)"
			},
			"CleanupNeverEnrolledDevices": {
				"DisplayName": "Clean up never-enrolled devices?",
				"Select": {
					"Options": [
						{
							"Display": "Yes, remove aged never-enrolled devices",
							"Customization": {
								"Show": [
									"NeverEnrolledAgeDays"
								]
							},
							"ParameterValue": true
						},
						{
							"Display": "No",
							"Customization": {
								"Hide": [
									"NeverEnrolledAgeDays"
								]
							},
							"ParameterValue": false
						}
					]
				}
			},
			"NeverEnrolledAgeDays": {
				"DisplayName": "Never-enrolled after (days)",
				"Hide": true
			},
			"EmailTo": {
				"DisplayName": "Recipient email address(es)"
			},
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
			"ReportFileFormat": {
				"DisplayName": "Report file format",
				"Select": {
					"Options": [
						{
							"Display": "CSV & XLSX",
							"ParameterValue": "CSV & XLSX"
						},
						{
							"Display": "CSV only",
							"ParameterValue": "CSV only"
						},
						{
							"Display": "XLSX only",
							"ParameterValue": "XLSX only"
						}
					],
					"ShowValue": false
				}
			},
			"CreateDownloadLink": {
				"DisplayName": "Create a download link?",
				"SelectSimple": {
					"Yes - upload report and return a download link": true,
					"No - do not create a download link": false
				}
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
		}
	}
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }
#Requires -Modules @{ModuleName = "Az.Accounts"; ModuleVersion = "5.5.2" }

param (
    [ValidateSet("WhatIf (report only)", "Delete Autopilot device", "Delete Autopilot and Entra device")]
    [string]$DeleteMode = "WhatIf (report only)",

    [string]$GroupTagFilter = "",

    [string]$ManufacturerFilter = "",

    [string]$ModelFilter = "",

    [string]$ExcludeSerialNumbers = "",

    [bool]$CleanupOrphanedDevices = $true,

    [int]$OrphanedLastContactedDays = 90,

    [bool]$CleanupNeverEnrolledDevices = $false,

    [int]$NeverEnrolledAgeDays = 90,

    [string]$EmailTo = "",

    [ValidateScript({ Use-RJInterface -Type Setting -Attribute "RJReport.EmailSender" })]
    [string]$EmailFrom,

    [ValidateScript({ Use-RJInterface -Type Setting -Attribute "RJReport.Branding.HeaderImageUrl" })]
    [string]$BrandingHeaderImageUrl,

    [ValidateScript({ Use-RJInterface -Type Setting -Attribute "RJReport.Branding.FooterImageUrl" })]
    [string]$BrandingFooterImageUrl,

    [ValidateScript({ Use-RJInterface -Type Setting -Attribute "RJReport.Branding.FooterLink" })]
    [string]$BrandingFooterLink,

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.AccentColor" } )]
    [string]$BrandingAccentColor,

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.TextColor" } )]
    [string]$BrandingTextColor,

    [ValidateSet('CSV only', 'CSV & XLSX', 'XLSX only')]
    [string]$ReportFileFormat = 'CSV & XLSX',

    [bool]$CreateDownloadLink = $false,

    [string]$ContainerName = "cleanup-autopilot-devices",

    [ValidateScript({ Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.ResourceGroup" })]
    [string]$ResourceGroupName,

    [ValidateScript({ Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.StorageAccountName" })]
    [string]$StorageAccountName,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.SubscriptionId" } )]
    [string]$SubscriptionId,

    [ValidateScript({ Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.LinkExpiryDays" })]
    [ValidateRange(1, 3650)]
    [int]$LinkExpiryDays = 6,

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.4.1"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "DeleteMode: $DeleteMode" -Verbose
Write-RjRbLog -Message "GroupTagFilter: $GroupTagFilter" -Verbose
Write-RjRbLog -Message "ManufacturerFilter: $ManufacturerFilter" -Verbose
Write-RjRbLog -Message "ModelFilter: $ModelFilter" -Verbose
Write-RjRbLog -Message "ExcludeSerialNumbers: $ExcludeSerialNumbers" -Verbose
Write-RjRbLog -Message "CleanupOrphanedDevices: $CleanupOrphanedDevices" -Verbose
Write-RjRbLog -Message "OrphanedLastContactedDays: $OrphanedLastContactedDays" -Verbose
Write-RjRbLog -Message "CleanupNeverEnrolledDevices: $CleanupNeverEnrolledDevices" -Verbose
Write-RjRbLog -Message "NeverEnrolledAgeDays: $NeverEnrolledAgeDays" -Verbose
Write-RjRbLog -Message "EmailTo: $EmailTo" -Verbose
Write-RjRbLog -Message "EmailFrom: $EmailFrom" -Verbose
Write-RjRbLog -Message "BrandingHeaderImageUrl: $BrandingHeaderImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterImageUrl: $BrandingFooterImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterLink: $BrandingFooterLink" -Verbose
Write-RjRbLog -Message "BrandingAccentColor: $BrandingAccentColor" -Verbose
Write-RjRbLog -Message "BrandingTextColor: $BrandingTextColor" -Verbose
Write-RjRbLog -Message "ReportFileFormat: $ReportFileFormat" -Verbose
Write-RjRbLog -Message "CreateDownloadLink: $CreateDownloadLink" -Verbose
if ($CreateDownloadLink) {
    Write-RjRbLog -Message "ContainerName: $ContainerName" -Verbose
    Write-RjRbLog -Message "ResourceGroupName: $ResourceGroupName" -Verbose
    Write-RjRbLog -Message "StorageAccountName: $StorageAccountName" -Verbose
    Write-RjRbLog -Message "SubscriptionId: $SubscriptionId" -Verbose
    Write-RjRbLog -Message "LinkExpiryDays: $LinkExpiryDays" -Verbose
}

#endregion

########################################################
#region     Connect Part
########################################################

Write-Output "Connecting to Microsoft Graph..."
try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph: $_" -ErrorAction Continue
    throw
}

#endregion

########################################################
#region     StatusQuo & Preflight-Check Part
########################################################

Write-Output ""
Write-Output "Preflight-Check"
Write-Output "---------------------"

# --- Check 1: Email configuration consistency (email is optional) ---
if ($EmailTo -notlike "") {
    if ($EmailFrom -like "") {
        Write-RjRbLog -Message "The sender email address is required. This needs to be configured in the runbook customization. Documentation: https://docs.realmjoin.com/automation/runbooks/runbook-report-settings" -NoDebugOnly
        Write-Output "The sender email address is required. This needs to be configured in the runbook customization. Documentation: https://docs.realmjoin.com/automation/runbooks/runbook-report-settings"
        $sendEmail = $false
    }
    else {
        Write-RjRbLog -Message "Email alert will be sent from '$EmailFrom' to '$EmailTo'." -Verbose
        Write-Output "Email alert requested: '$EmailTo'"
        $sendEmail = $true
    }
}
else {
    Write-RjRbLog -Message "EmailTo is empty - no email alert will be sent." -Verbose
    $sendEmail = $false
}

# --- Check 2: A target storage account is required to create a download link ---
if ($CreateDownloadLink -and ((-not $ResourceGroupName) -or (-not $StorageAccountName))) {
    Write-Warning -Message "A target storage account is required to create a download link. Configure the RJReport.StorageAccount.* settings in the runbook customization ( https://portal.realmjoin.com/settings/runbooks-customizations ) or pass ResourceGroupName and StorageAccountName when starting the runbook." -Verbose
    throw "Missing Storage Account Configuration (RJReport.StorageAccount.ResourceGroup / RJReport.StorageAccount.StorageAccountName)."
}

# --- Check 3: Age thresholds must be non-negative ---
if ($OrphanedLastContactedDays -lt 0) {
    Write-Error "OrphanedLastContactedDays must be 0 or greater. Submitted value: $OrphanedLastContactedDays." -ErrorAction Continue
    throw "Invalid parameter: OrphanedLastContactedDays cannot be negative."
}
if ($NeverEnrolledAgeDays -lt 0) {
    Write-Error "NeverEnrolledAgeDays must be 0 or greater. Submitted value: $NeverEnrolledAgeDays." -ErrorAction Continue
    throw "Invalid parameter: NeverEnrolledAgeDays cannot be negative."
}

# --- Check 4: At least one cleanup action enabled (advisory) ---
if (-not $CleanupOrphanedDevices -and -not $CleanupNeverEnrolledDevices) {
    Write-RjRbLog -Message "WARNING: Both CleanupOrphanedDevices and CleanupNeverEnrolledDevices are disabled. The runbook will report Autopilot device counts only - no devices will be removed." -NoDebugOnly
    Write-Output "WARNING: No cleanup action is enabled. The runbook will report counts only."
}

# --- Check 5: Parse the scope filters into trimmed, non-empty arrays ---
# Each filter is independent; an empty filter means "match all values for that dimension".
# When more than one is populated they are combined with AND (a device must match every set filter).
function ConvertTo-FilterList {
    param([string]$RawValue)
    if ($RawValue -like "") { return @() }
    return @($RawValue -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
}

$groupTagList = ConvertTo-FilterList -RawValue $GroupTagFilter
$manufacturerList = ConvertTo-FilterList -RawValue $ManufacturerFilter
$modelList = ConvertTo-FilterList -RawValue $ModelFilter
$excludeSerialList = ConvertTo-FilterList -RawValue $ExcludeSerialNumbers

# --- Resolve the deletion mode into the action flags used throughout the runbook ---
$whatIfMode = ($DeleteMode -eq "WhatIf (report only)")
$deleteEntraDevice = ($DeleteMode -eq "Delete Autopilot and Entra device")

# --- Status quo: show the effective run configuration ---
Write-Output ""
Write-Output "Get StatusQuo"
Write-Output "---------------------"

if ($whatIfMode) {
    Write-Output "Deletion Mode: WhatIf - no devices will be deleted, only reported"
}
elseif ($deleteEntraDevice) {
    Write-Output "Deletion Mode: Autopilot identity + matching Entra device will be deleted"
}
else {
    Write-Output "Deletion Mode: Autopilot identity only will be deleted"
}

if ($CleanupOrphanedDevices) {
    Write-Output "Cleanup Orphaned Devices: ENABLED"
    Write-Output "Orphaned Last-Contacted Threshold: $($OrphanedLastContactedDays) day(s)"
}
else {
    Write-Output "Cleanup Orphaned Devices: DISABLED"
}

if ($CleanupNeverEnrolledDevices) {
    Write-Output "Cleanup Never-Enrolled Devices: ENABLED"
    Write-Output "Never-Enrolled Age Threshold: $($NeverEnrolledAgeDays) day(s)"
}
else {
    Write-Output "Cleanup Never-Enrolled Devices: DISABLED"
}

if ($groupTagList.Count -gt 0) {
    Write-Output "Group Tag Filter (exact): $($groupTagList -join ', ')"
}
else {
    Write-Output "Group Tag Filter: all group tags (no filter applied)"
}

if ($manufacturerList.Count -gt 0) {
    Write-Output "Manufacturer Filter (substring): $($manufacturerList -join ', ')"
}
else {
    Write-Output "Manufacturer Filter: all manufacturers (no filter applied)"
}

if ($modelList.Count -gt 0) {
    Write-Output "Model Filter (substring): $($modelList -join ', ')"
}
else {
    Write-Output "Model Filter: all models (no filter applied)"
}

if ($excludeSerialList.Count -gt 0) {
    Write-Output "Exclude Serial Numbers (exact): $($excludeSerialList -join ', ')"
}
else {
    Write-Output "Exclude Serial Numbers: none"
}

if ($groupTagList.Count -gt 0 -and ($manufacturerList.Count -gt 0 -or $modelList.Count -gt 0) -or ($manufacturerList.Count -gt 0 -and $modelList.Count -gt 0)) {
    Write-Output "(Filters are combined with AND - a device must match every populated filter.)"
}

#endregion

########################################################
#region     Function Definitions
########################################################

# First ten serial numbers of a list, for the final error message
function Format-SerialList {
    param([string[]]$Serials)
    $text = @($Serials | Select-Object -First 10) -join ', '
    if ($Serials.Count -gt 10) {
        $text += " and $($Serials.Count - 10) more"
    }
    return $text
}

#endregion

########################################################
#region     Main Part
########################################################

# --- Pagination helper ---
function Get-GraphPagedResult {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri
    )
    $allResults = [System.Collections.Generic.List[object]]::new()
    $nextLink = $Uri
    do {
        try {
            $response = Invoke-MgGraphRequest -Uri $nextLink -Method GET -ErrorAction Stop
        }
        catch {
            Write-Error "Paged Graph request failed at '$nextLink': $($_.Exception.Message)" -ErrorAction Continue
            throw
        }
        if ($response.value) {
            $allResults.AddRange([object[]]$response.value)
        }
        $nextLink = $response.'@odata.nextLink'
    } while ($nextLink)
    return $allResults
}

# --- Helper: is this a usable Entra deviceId (not empty / not the all-zero GUID)? ---
function Test-ValidEntraDeviceId {
    param([string]$Id)
    return (-not [string]::IsNullOrWhiteSpace($Id)) -and ($Id -ne "00000000-0000-0000-0000-000000000000")
}

# --- Retrieve all Windows Autopilot device identities ---
Write-Output ""
Write-Output "Retrieving Autopilot device identities..."
$autopilotDevices = $null
try {
    # Beta endpoint is required: remediationState / remediationStateLastModifiedDateTime
    # (used for the never-enrolled age check) do not exist on the v1.0 resource.
    $autopilotDevices = Get-GraphPagedResult -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeviceIdentities"
}
catch {
    $message = $_.Exception.Message
    if ($message -like "*403*" -or $message -like "*Forbidden*" -or $message -like "*401*" -or $message -like "*Unauthorized*") {
        Write-Error ("Access denied while retrieving Autopilot device identities. The managed identity is missing the 'DeviceManagementServiceConfig.ReadWrite.All' application permission in Microsoft Graph. Grant it via Entra ID > Enterprise Applications > the Automation account managed identity > App role assignments (Microsoft Graph, app ID 00000003-0000-0000-c000-000000000000). Changes may take a few minutes to propagate.") -ErrorAction Continue
        throw "Missing Graph permission: DeviceManagementServiceConfig.ReadWrite.All on managed identity"
    }
    Write-Error "Failed to retrieve Autopilot device identities from Microsoft Graph: $message" -ErrorAction Continue
    throw
}
Write-RjRbLog -Message "Retrieved $($autopilotDevices.Count) Autopilot device identities" -Verbose
Write-Output "Found $($autopilotDevices.Count) Autopilot device identities."

# --- Retrieve all Windows Intune managed devices ---
Write-Output "Retrieving Intune managed Windows devices..."
$intuneWindowsDevices = $null
try {
    $intuneWindowsDevices = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?`$filter=operatingSystem eq 'Windows'&`$select=id,serialNumber,deviceName"
}
catch {
    $message = $_.Exception.Message
    if ($message -like "*403*" -or $message -like "*Forbidden*" -or $message -like "*401*" -or $message -like "*Unauthorized*") {
        Write-Error ("Access denied while retrieving Intune managed devices. The managed identity is missing the 'DeviceManagementManagedDevices.Read.All' application permission in Microsoft Graph. Grant it via Entra ID > Enterprise Applications > the Automation account managed identity > App role assignments.") -ErrorAction Continue
        throw "Missing Graph permission: DeviceManagementManagedDevices.Read.All on managed identity"
    }
    Write-Error "Failed to retrieve Intune managed devices from Microsoft Graph: $message" -ErrorAction Continue
    throw
}
Write-RjRbLog -Message "Retrieved $($intuneWindowsDevices.Count) Intune managed Windows devices" -Verbose
Write-Output "Found $($intuneWindowsDevices.Count) Intune managed Windows devices."

# --- Build a case-insensitive lookup of Intune serial numbers ---
$intuneSerialNumbers = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($d in $intuneWindowsDevices) {
    if (-not [string]::IsNullOrWhiteSpace($d.serialNumber)) {
        [void]$intuneSerialNumbers.Add($d.serialNumber.Trim())
    }
}

# --- Apply scope filters (group tag / manufacturer / model), combined with AND ---
# groupTag, model and manufacturer are all returned by the collection query, so scoping can happen
# here before the per-device detail lookups. Group tag is matched exactly (case-insensitive); model
# and manufacturer are matched as case-insensitive substrings (e.g. "Dell" matches "Dell Inc.").
if ($groupTagList.Count -gt 0 -or $manufacturerList.Count -gt 0 -or $modelList.Count -gt 0) {
    $autopilotScoped = $autopilotDevices | Where-Object {
        $tag = if ($null -ne $_.groupTag) { $_.groupTag.Trim() } else { "" }
        $manufacturer = if ($null -ne $_.manufacturer) { $_.manufacturer } else { "" }
        $model = if ($null -ne $_.model) { $_.model } else { "" }

        $tagMatch = ($groupTagList.Count -eq 0) -or ($groupTagList -contains $tag)
        $manufacturerMatch = ($manufacturerList.Count -eq 0) -or ($manufacturerList | Where-Object { $manufacturer -like "*$_*" }).Count -gt 0
        $modelMatch = ($modelList.Count -eq 0) -or ($modelList | Where-Object { $model -like "*$_*" }).Count -gt 0

        $tagMatch -and $manufacturerMatch -and $modelMatch
    }
    $scopedCount = @($autopilotScoped).Count
    Write-RjRbLog -Message "Scope filters applied (AND): $scopedCount of $($autopilotDevices.Count) Autopilot devices match." -Verbose
    Write-Output "Scope filters applied: $scopedCount of $($autopilotDevices.Count) Autopilot devices in scope."
}
else {
    $autopilotScoped = $autopilotDevices
}

# --- Apply serial number exclusion (exact, case-insensitive) after the inclusion filters ---
if ($excludeSerialList.Count -gt 0) {
    $excludeSerialSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($s in $excludeSerialList) { [void]$excludeSerialSet.Add($s) }

    $beforeExcludeCount = @($autopilotScoped).Count
    $autopilotScoped = $autopilotScoped | Where-Object {
        $serial = if ($null -ne $_.serialNumber) { $_.serialNumber.Trim() } else { "" }
        -not $excludeSerialSet.Contains($serial)
    }
    $afterExcludeCount = @($autopilotScoped).Count
    $excludedCount = $beforeExcludeCount - $afterExcludeCount
    Write-RjRbLog -Message "Serial number exclusion applied: $excludedCount device(s) excluded; $afterExcludeCount remain in scope." -Verbose
    Write-Output "Serial number exclusion applied: $excludedCount device(s) excluded; $afterExcludeCount remain in scope."
}

# --- Classify cleanup candidates ---
# Two independent, mutually exclusive categories, separated by whether the device ever contacted Intune:
#   Orphaned      = HAS contacted Intune before, last contact older than $OrphanedLastContactedDays,
#                   and its serial is no longer present among Intune managed devices.
#   NeverEnrolled = NEVER contacted Intune (lastContactedDateTime = 0001-01-01) and aged beyond
#                   $NeverEnrolledAgeDays (measured from remediationStateLastModifiedDateTime).
$orphanedCutoff = (Get-Date).AddDays(-$OrphanedLastContactedDays)
$neverEnrolledCutoff = (Get-Date).AddDays(-$NeverEnrolledAgeDays)
$cleanupResults = [System.Collections.Generic.List[object]]::new()
$seenIds = [System.Collections.Generic.HashSet[string]]::new()
# Devices whose detail lookup failed: their contact history is unknown, so they are never classified or deleted
$notEvaluatedDevices = [System.Collections.Generic.List[object]]::new()

Write-Output ""
Write-Output "Classifying non-enrolled Autopilot devices (one detail lookup per device - this may take a while in large tenants)..."

foreach ($ap in $autopilotScoped) {
    # Actively enrolled devices are never cleanup candidates, regardless of serial match or age.
    if ($ap.enrollmentState -eq "enrolled") {
        continue
    }

    # IMPORTANT: the windowsAutopilotDeviceIdentities *collection* query returns lastContactedDateTime
    # (and some other computed fields) as empty/0001-01-01 even for devices that have contacted Intune.
    # Only a single-entity GET returns the accurate value. Refresh each non-enrolled device here so the
    # contact history is correct; otherwise a previously-enrolled (orphaned) device would be misread as
    # never-enrolled. This costs one Graph call per non-enrolled device.
    # Without the detail the contact history is unknown and the collection data would make the device look
    # never-enrolled, so a failed lookup leaves the device unclassified (never deleted) and fails the job at the end.
    $apDetail = $null
    $detailError = $null
    try {
        $apDetail = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeviceIdentities/$($ap.id)" -Method GET -ErrorAction Stop
        if (-not $apDetail) {
            $detailError = "The detail lookup returned no data."
        }
    }
    catch {
        $detailError = $_.Exception.Message
    }
    if ($detailError) {
        Write-RjRbLog -Message "WARNING: Could not fetch full detail for the Autopilot device with serial '$($ap.serialNumber)' (ID: $($ap.id)). The device is not evaluated and not deleted. Error: $detailError" -NoDebugOnly
        $notEvaluatedDevices.Add([PSCustomObject]@{
                SerialNumber    = $ap.serialNumber
                Model           = $ap.model
                Manufacturer    = $ap.manufacturer
                GroupTag        = $ap.groupTag
                EnrollmentState = $ap.enrollmentState
                AutopilotId     = $ap.id
                Error           = $detailError
            })
        continue
    }

    $serial = $apDetail.serialNumber

    # Determine contact history. A valid lastContactedDateTime (year > 1) means the device has
    # contacted Intune at least once. Never-contacted devices report 0001-01-01.
    $lastContact = $apDetail.lastContactedDateTime
    $lastContactDt = $null
    $lastContactDisplay = "Never"
    $hasContacted = $false
    if ($null -ne $lastContact -and "$lastContact" -ne "") {
        try {
            $lc = [DateTime]$lastContact
            if ($lc.Year -gt 1) {
                $lastContactDt = $lc
                $lastContactDisplay = $lc.ToString("yyyy-MM-dd HH:mm:ss")
                $hasContacted = $true
            }
        }
        catch {
            # Unparseable - treat as never contacted.
        }
    }

    # Orphaned: contacted before, contact is older than the threshold, serial gone from Intune.
    $serialMissingInIntune = (-not [string]::IsNullOrWhiteSpace($serial)) -and
        (-not $intuneSerialNumbers.Contains($serial.Trim()))
    $isOrphaned = $hasContacted -and $serialMissingInIntune -and ($lastContactDt -lt $orphanedCutoff)

    # Never-enrolled aging is measured from remediationStateLastModifiedDateTime, the only reliable
    # timestamp on a never-contacted Autopilot identity (lastContactedDateTime is 0001-01-01).
    # When no usable remediation timestamp exists (missing, 0001-01-01, or unparseable) the device
    # is treated as aged: a never-contacted record with no remediation activity is assumed stale.
    $remediationModified = $apDetail.remediationStateLastModifiedDateTime
    $remediationDisplay = "Unknown"
    $isAged = $true
    if ($null -ne $remediationModified -and "$remediationModified" -ne "") {
        try {
            $rm = [DateTime]$remediationModified
            if ($rm.Year -gt 1) {
                $remediationDisplay = $rm.ToString("yyyy-MM-dd HH:mm:ss")
                $isAged = $rm -lt $neverEnrolledCutoff
            }
        }
        catch {
            # Unparseable timestamp - leave $isAged = $true (treated as stale).
        }
    }
    $isNeverEnrolled = (-not $hasContacted) -and $isAged

    # Per-device decision trace (verbose). Enable verbose/debug logging on the runbook to see why a
    # specific device was or was not selected.
    Write-RjRbLog -Message ("Eval Autopilot id=$($ap.id) serial='$serial' state=$($apDetail.enrollmentState): " +
        "hasContacted=$hasContacted serialMissingInIntune=$serialMissingInIntune lastContact=$lastContactDisplay " +
        "remediation=$remediationDisplay isOrphaned=$isOrphaned isNeverEnrolled=$isNeverEnrolled") -Verbose

    $category = $null
    if ($CleanupNeverEnrolledDevices -and $isNeverEnrolled) {
        $category = "NeverEnrolled"
    }
    elseif ($CleanupOrphanedDevices -and $isOrphaned) {
        $category = "Orphaned"
    }

    if ($null -ne $category -and $seenIds.Add($ap.id)) {
        $cleanupResults.Add([PSCustomObject]@{
                SerialNumber          = $serial
                Model                 = $apDetail.model
                Manufacturer          = $apDetail.manufacturer
                GroupTag              = $apDetail.groupTag
                EnrollmentState       = $apDetail.enrollmentState
                LastContactedDateTime = $lastContactDisplay
                RemediationStateLastModified = $remediationDisplay
                AzureAdDeviceId       = $apDetail.azureActiveDirectoryDeviceId
                AutopilotId           = $ap.id
                Category              = $category
                Action                = if ($whatIfMode) { "WouldDelete" } else { "Pending" }
                EntraDeviceAction     = if (-not $deleteEntraDevice) { "Skipped (Autopilot only)" }
                                        elseif (-not (Test-ValidEntraDeviceId $apDetail.azureActiveDirectoryDeviceId)) { "No Entra device" }
                                        elseif ($whatIfMode) { "WouldDelete" }
                                        else { "Pending" }
            })
    }
}

$orphanedCount = ($cleanupResults | Where-Object { $_.Category -eq "Orphaned" }).Count
$neverEnrolledCount = ($cleanupResults | Where-Object { $_.Category -eq "NeverEnrolled" }).Count

Write-Output ""
Write-Output "Cleanup Candidates"
Write-Output "---------------------"
Write-Output "Orphaned (contacted >$OrphanedLastContactedDays day(s) ago, serial not in Intune): $orphanedCount"
Write-Output "Never-enrolled (never contacted, inactive >$NeverEnrolledAgeDays day(s)): $neverEnrolledCount"
Write-Output "Total candidates: $($cleanupResults.Count)"
if ($notEvaluatedDevices.Count -gt 0) {
    Write-Output "Not evaluated (detail lookup failed, not deleted): $($notEvaluatedDevices.Count)"
}

foreach ($item in $cleanupResults) {
    Write-Output "  $($item.Category) | Serial: $($item.SerialNumber) | Model: $($item.Model) | Tag: $($item.GroupTag) | State: $($item.EnrollmentState) | LastContact: $($item.LastContactedDateTime)"
}
foreach ($item in $notEvaluatedDevices) {
    Write-Output "  NotEvaluated | Serial: $($item.SerialNumber) | Model: $($item.Model) | Tag: $($item.GroupTag) | State: $($item.EnrollmentState) | Error: $($item.Error)"
}

# --- Delete (or simulate) ---
$deletedCount = 0
$failedCount = 0
$wouldDeleteCount = 0
$entraDeletedCount = 0
$entraFailedCount = 0
$deleteFailedSerials = [System.Collections.Generic.List[string]]::new()
$entraFailedSerials = [System.Collections.Generic.List[string]]::new()

if ($cleanupResults.Count -gt 0) {
    if ($whatIfMode) {
        $wouldDeleteCount = $cleanupResults.Count
        Write-Output ""
        Write-Output "WhatIf mode is ENABLED - no devices were deleted. $wouldDeleteCount Autopilot identity/identities would be removed."
        if ($deleteEntraDevice) {
            $entraWouldDeleteCount = ($cleanupResults | Where-Object { $_.EntraDeviceAction -eq "WouldDelete" }).Count
            Write-Output "Of those, $entraWouldDeleteCount also have a matching Entra device that would be deleted."
        }
        Write-RjRbLog -Message "WhatIf mode enabled - $wouldDeleteCount Autopilot device(s) would be deleted." -Verbose
    }
    else {
        Write-Output ""
        Write-Output "Deleting $($cleanupResults.Count) Autopilot device identity/identities..."
        foreach ($candidate in $cleanupResults) {
            $deleteUri = "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeviceIdentities/$($candidate.AutopilotId)"
            try {
                Invoke-MgGraphRequest -Uri $deleteUri -Method DELETE -ErrorAction Stop
                $candidate.Action = "Deleted"
                $deletedCount++
                Write-RjRbLog -Message "Deleted Autopilot identity for serial '$($candidate.SerialNumber)' (ID: $($candidate.AutopilotId))." -Verbose
            }
            catch {
                $message = $_.Exception.Message
                if ($message -like "*404*" -or $message -like "*Not Found*") {
                    $candidate.Action = "Deleted"
                    $deletedCount++
                    Write-RjRbLog -Message "Autopilot identity for serial '$($candidate.SerialNumber)' was already deleted (404) - treated as removed." -Verbose
                }
                else {
                    $candidate.Action = "DeleteFailed"
                    $failedCount++
                    $deleteFailedSerials.Add($candidate.SerialNumber)
                    Write-RjRbLog -Message "WARNING: Failed to delete Autopilot identity for serial '$($candidate.SerialNumber)' (ID: $($candidate.AutopilotId)). Error: $message" -NoDebugOnly
                }
            }

            # When requested, also remove the matching Entra (Azure AD) device object. Once the
            # Autopilot identity is gone the Entra record can never re-enroll and is left behind as a
            # dead object, so it is cleaned up here. The Autopilot azureActiveDirectoryDeviceId is the
            # device's deviceId, not its directory object id, so the object id must be looked up first.
            if ($deleteEntraDevice -and (Test-ValidEntraDeviceId $candidate.AzureAdDeviceId)) {
                try {
                    $devLookup = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/devices?`$filter=deviceId eq '$($candidate.AzureAdDeviceId)'&`$select=id,displayName" -Method GET -ErrorAction Stop
                    $devObj = $devLookup.value | Select-Object -First 1
                    if ($devObj -and $devObj.id) {
                        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/devices/$($devObj.id)" -Method DELETE -ErrorAction Stop
                        $candidate.EntraDeviceAction = "Deleted"
                        $entraDeletedCount++
                        Write-RjRbLog -Message "Deleted Entra device object '$($devObj.id)' (deviceId $($candidate.AzureAdDeviceId)) for serial '$($candidate.SerialNumber)'." -Verbose
                    }
                    else {
                        $candidate.EntraDeviceAction = "No Entra device"
                        Write-RjRbLog -Message "No Entra device object found for deviceId $($candidate.AzureAdDeviceId) (serial '$($candidate.SerialNumber)') - nothing to delete." -Verbose
                    }
                }
                catch {
                    $emessage = $_.Exception.Message
                    if ($emessage -like "*404*" -or $emessage -like "*Not Found*") {
                        $candidate.EntraDeviceAction = "Deleted"
                        $entraDeletedCount++
                        Write-RjRbLog -Message "Entra device for deviceId $($candidate.AzureAdDeviceId) (serial '$($candidate.SerialNumber)') was already deleted (404) - treated as removed." -Verbose
                    }
                    else {
                        $candidate.EntraDeviceAction = "DeleteFailed"
                        $entraFailedCount++
                        $entraFailedSerials.Add($candidate.SerialNumber)
                        Write-RjRbLog -Message "WARNING: Failed to delete Entra device for deviceId $($candidate.AzureAdDeviceId) (serial '$($candidate.SerialNumber)'). Error: $emessage" -NoDebugOnly
                    }
                }
            }

            Start-Sleep -Milliseconds 200
        }
        Write-Output "Deletion complete. Autopilot removed: $deletedCount. Autopilot failed: $failedCount."
        if ($deleteEntraDevice) {
            Write-Output "Entra devices removed: $entraDeletedCount. Entra failed: $entraFailedCount."
        }
        if ($failedCount -gt 0) {
            Write-RjRbLog -Message "WARNING: $failedCount Autopilot deletion(s) failed and require manual review. Failed serials: $($deleteFailedSerials -join ', ')." -NoDebugOnly
        }
        if ($entraFailedCount -gt 0) {
            Write-RjRbLog -Message "WARNING: $entraFailedCount Entra device deletion(s) failed and require manual review." -NoDebugOnly
        }
    }
}
elseif ($notEvaluatedDevices.Count -gt 0) {
    Write-Output ""
    Write-Output "No evaluated Autopilot device matched the cleanup criteria. $($notEvaluatedDevices.Count) device(s) could not be evaluated (see above)."
}
else {
    Write-Output ""
    Write-Output "No Autopilot devices matched the cleanup criteria. Nothing to do."
}

# --- Reporting: CSV/XLSX export (only when needed for the email report and/or download link) ---
$tempDir = $null
$csvFilePath = $null
$xlsxFilePath = $null
$reportFiles = @()
if (($EmailTo -or $CreateDownloadLink) -and $cleanupResults.Count -gt 0) {
    $tempDir = Join-Path -Path $env:TEMP -ChildPath "AutopilotCleanup_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    if (-not (Test-Path -Path $tempDir)) {
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    }
    $fileNameBase = "AutopilotCleanup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    if ($ReportFileFormat -ne 'XLSX only') {
        $csvFilePath = Join-Path -Path $tempDir -ChildPath "$fileNameBase.csv"
        $cleanupResults | Export-Csv -Path $csvFilePath -NoTypeInformation -Encoding UTF8
        $reportFiles += $csvFilePath
        Write-RjRbLog -Message "Exported $($cleanupResults.Count) cleanup record(s) to $csvFilePath" -Verbose
    }
    if ($ReportFileFormat -ne 'CSV only') {
        $xlsxFilePath = Join-Path -Path $tempDir -ChildPath "$fileNameBase.xlsx"
        $cleanupResults | Export-RjRbXlsx -Path $xlsxFilePath -WorksheetName "Autopilot Devices"
        $reportFiles += $xlsxFilePath
        Write-RjRbLog -Message "Exported $($cleanupResults.Count) cleanup record(s) to $xlsxFilePath" -Verbose
    }
}

# --- Upload / Download Link (optional) ---
if ($CreateDownloadLink) {
    Write-Output ""
    if ($reportFiles.Count -gt 0) {
        Write-Output "Uploading report to storage account..."

        # Publish-RjRbFilesToStorageContainer authenticates against Azure (Az.Accounts) and
        # transparently connects the managed identity if no Az context is active.
        $uploadResults = Publish-RjRbFilesToStorageContainer `
            -FilePaths $reportFiles `
            -ContainerName $ContainerName `
            -ResourceGroupName $ResourceGroupName `
            -StorageAccountName $StorageAccountName `
            -SubscriptionId $SubscriptionId `
            -LinkExpiryDays $LinkExpiryDays `
            -AddBlobNamePrefix $true

        foreach ($uploadResult in $uploadResults) {
            Write-Output "Download link ($($uploadResult.BlobName)) - expires $($uploadResult.EndTime):"
            $uploadResult.SASLink | Out-String | Write-Output
        }
    }
    else {
        Write-Output "No Autopilot devices matched the cleanup criteria - skipping report upload."
    }
}

# Tenant display name for the report
$tenantDisplayName = "Unknown Tenant"
try {
    $orgInfo = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/organization" -Method GET -ErrorAction Stop
    if ($orgInfo.value -and $orgInfo.value[0].displayName) {
        $tenantDisplayName = $orgInfo.value[0].displayName
    }
}
catch {
    Write-Warning "Failed to retrieve tenant display name: $($_.Exception.Message)"
}

$runMode = if ($whatIfMode) { "WhatIf (report only)" }
elseif ($deleteEntraDevice) { "Execution (Autopilot + Entra devices deleted)" }
else { "Execution (Autopilot devices deleted)" }

if ($CleanupNeverEnrolledDevices) {
$NeverEnrolledOut = "- Never-enrolled candidates (never contacted, inactive >$NeverEnrolledAgeDays day(s)): **$neverEnrolledCount**"
}

if ($CleanupOrphanedDevices) {
$OrphandNoSerialOut = "- Orphaned candidates (last contacted >$OrphanedLastContactedDays day(s) ago, serial not in Intune): **$orphanedCount**"
}

if ($deleteEntraDevice) {
    if ($whatIfMode) {
        $entraWouldDeleteCount = ($cleanupResults | Where-Object { $_.EntraDeviceAction -eq "WouldDelete" }).Count
        $EntraOut = "- Matching Entra device objects that would be deleted: **$entraWouldDeleteCount**"
    }
    else {
        $EntraOut = "- Entra device objects deleted: **$entraDeletedCount** (failed: **$entraFailedCount**)"
    }
}

$NotEvaluatedOut = ""
if ($notEvaluatedDevices.Count -gt 0) {
    $NotEvaluatedOut = "`n- Not evaluated (detail lookup failed, not deleted): **$($notEvaluatedDevices.Count)**"
}

$markdownContent = @"
# Autopilot Device Cleanup Report

**Tenant:** $tenantDisplayName
**Run mode:** $runMode
**Date:** $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

## Summary

$OrphandNoSerialOut
$NeverEnrolledOut
- Total candidates: **$($cleanupResults.Count)**
- Autopilot identities deleted: **$deletedCount**
- Would delete (WhatIf): **$wouldDeleteCount**
- Failed: **$failedCount**$NotEvaluatedOut
$EntraOut

The attached report file(s) list every candidate device with its category and the action taken.

---

*This email was automatically generated. Please do not reply to this email.*
"@

Write-Output ""
Write-Output "Summary"
Write-Output "---------------------"
Write-Output "Tenant: $tenantDisplayName"
Write-Output "Run mode: $runMode"
Write-Output "Orphaned candidates: $orphanedCount"
Write-Output "Never-enrolled candidates: $neverEnrolledCount"
Write-Output "Deleted: $deletedCount | Would delete: $wouldDeleteCount | Failed: $failedCount"
if ($deleteEntraDevice) {
    Write-Output "Entra devices deleted: $entraDeletedCount | Entra failed: $entraFailedCount"
}
if ($notEvaluatedDevices.Count -gt 0) {
    Write-Output "Not evaluated (detail lookup failed, not deleted): $($notEvaluatedDevices.Count)"
    Write-Output ([PSCustomObject]@{ RjTableTitle = "Not evaluated" })
    Write-Output $notEvaluatedDevices
}

if ($sendEmail -and $reportFiles.Count -gt 0) {
    $subject = "Autopilot Cleanup - $tenantDisplayName - $(Get-Date -Format 'yyyy-MM-dd')"

    $markdownFallback = @"
# Autopilot Device Cleanup Report

**Tenant:** $tenantDisplayName
**Run mode:** $runMode
**Date:** $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

## Summary

- Total candidates: **$($cleanupResults.Count)**$NotEvaluatedOut

- **$($fileNameBase).xlsx**: Formatted Excel workbook with the complete candidate list

> **Note:** The CSV file was not attached because it exceeds the email attachment size limit. The Excel workbook contains the complete data. Enable the download link option (CreateDownloadLink) to obtain the raw CSV file.

---

*This email was automatically generated. Please do not reply to this email.*
"@

    # Send email (attachment size guarded; "CSV & XLSX" falls back to the workbook alone when the CSV is too large)
    # Resolve optional tenant email branding once per run (never fails the send)
    $brandingMailParams = Get-RjRbBrandingMailParams -HeaderImageUrl $BrandingHeaderImageUrl -FooterImageUrl $BrandingFooterImageUrl -FooterLink $BrandingFooterLink -AccentColor $BrandingAccentColor -TextColor $BrandingTextColor

    try {
        $guardParams = @{
            EmailFrom         = $EmailFrom
            EmailTo           = $EmailTo
            Subject           = $subject
            MarkdownContent   = $markdownContent
            TenantDisplayName = $tenantDisplayName
            ReportVersion     = $Version
            UseNativeGraphRequest = $true
        }
        if ($ReportFileFormat -eq 'CSV & XLSX' -and $xlsxFilePath) {
            Send-RjRbReportEmail @guardParams @brandingMailParams -Attachments $reportFiles -FallbackAttachments @($xlsxFilePath) -FallbackMarkdownContent $markdownFallback
        }
        else {
            Send-RjRbReportEmail @guardParams @brandingMailParams -Attachments $reportFiles
        }
        Write-RjRbLog -Message "Cleanup report email sent to '$EmailTo'." -Verbose
    }
    catch {
        Write-Error "Failed to send cleanup report email: $($_.Exception.Message)" -ErrorAction Continue
        Write-RjRbLog -Message "WARNING: Cleanup report email could not be sent to '$EmailTo'. The cleanup itself completed; review the error above." -NoDebugOnly
    }
}
elseif ($sendEmail -and $cleanupResults.Count -eq 0) {
    Write-Output "Email requested but there are no candidate devices - no report email sent."
}

#endregion

########################################################
#region     Cleanup
########################################################
# Remove the downloaded branding images, if any were used.
foreach ($brandingKey in @('HeaderImage', 'FooterImage')) {
    if ($brandingMailParams -and $brandingMailParams.ContainsKey($brandingKey) -and (Test-Path -LiteralPath $brandingMailParams[$brandingKey])) {
        Remove-Item -LiteralPath $brandingMailParams[$brandingKey] -Force -ErrorAction SilentlyContinue
    }
}

# Remove the temporary report exports, if any were created.
foreach ($reportFilePath in $reportFiles) {
    if ($reportFilePath -and (Test-Path -Path $reportFilePath)) {
        Remove-Item -Path $reportFilePath -Force -ErrorAction SilentlyContinue
    }
}
if ($tempDir -and (Test-Path -Path $tempDir)) {
    Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}

# Disconnect Microsoft Graph (tolerate an already-disconnected session).
try {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
}
catch {
    # Already disconnected - nothing to do.
}

# Fail the job only now, after the report delivery and the cleanup, so a scheduled run shows that something needs a look
$failureMessages = [System.Collections.Generic.List[string]]::new()
if ($notEvaluatedDevices.Count -gt 0) {
    $failureMessages.Add("$($notEvaluatedDevices.Count) Autopilot device(s) could not be evaluated because their detail lookup failed and were not deleted. Run the runbook again later. Serial numbers: $(Format-SerialList -Serials @($notEvaluatedDevices | ForEach-Object { $_.SerialNumber }))")
}
if ($failedCount -gt 0) {
    $failureMessages.Add("$failedCount Autopilot device(s) could not be deleted and need a manual check. Serial numbers: $(Format-SerialList -Serials $deleteFailedSerials)")
}
if ($entraFailedCount -gt 0) {
    $failureMessages.Add("The Entra ID device object of $entraFailedCount Autopilot device(s) could not be deleted and needs a manual check. Serial numbers: $(Format-SerialList -Serials $entraFailedSerials)")
}
if ($failureMessages.Count -gt 0) {
    throw ($failureMessages -join ' ')
}

Write-Output "Done!"

#endregion
