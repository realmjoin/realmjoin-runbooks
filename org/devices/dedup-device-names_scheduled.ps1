<#
	.SYNOPSIS
	List or rename Intune devices that share a display name

	.DESCRIPTION
	Finds Intune devices that share the same display name and either lists them or renames the most recently enrolled one of each set. A new name is a fixed prefix followed by random digits up to the chosen total length and is also written to the matching Windows Autopilot record. Sets whose records all have the same serial number are stale records of one re-enrolled device and are only listed. An OS filter limits which platforms are checked.

	.PARAMETER Action
	"Rename duplicate devices" gives the most recently enrolled device of each set a new name. "Only list duplicate devices" changes nothing and shows which devices would be renamed.

	.PARAMETER NamePrefix
	Fixed start of every generated name, for example PC-. Needed only for renaming; Windows device names allow letters, digits and hyphens.

	.PARAMETER NameLength
	Length of the generated name including the prefix; the rest is filled with random digits, so it must be longer than the prefix. Windows device names have at most 15 characters.

	.PARAMETER OsFilter
	Which platforms are checked: all, Windows only, macOS only, or the others (Android, iOS, ChromeOS).

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
		RunbookCustomization: {
			"Parameters": {
				"Action": {
					"DisplayName": "Action",
					"Select": {
						"Options": [
							{
								"Display": "Rename duplicate devices",
								"ParameterValue": "Rename",
								"Customization": {
									"Show": [
										"NamePrefix",
										"NameLength"
									],
									"Mandatory": [
										"NamePrefix",
										"NameLength"
									]
								}
							},
							{
								"Display": "Only list duplicate devices",
								"ParameterValue": "ListOnly",
								"Customization": {
									"Hide": [
										"NamePrefix",
										"NameLength"
									],
									"Optional": [
										"NamePrefix",
										"NameLength"
									]
								}
							}
						]
					}
				},
				"NamePrefix": {
					"DisplayName": "Device name prefix"
				},
				"NameLength": {
					"DisplayName": "Total name length"
				},
				"OsFilter": {
					"DisplayName": "Operating system filter",
					"Select": {
						"Options": [
							{
								"Display": "All platforms",
								"ParameterValue": "All"
							},
							{
								"Display": "Windows only",
								"ParameterValue": "Windows"
							},
							{
								"Display": "macOS only",
								"ParameterValue": "MacOS"
							},
							{
								"Display": "Other (Android, iOS, ChromeOS)",
								"ParameterValue": "Other"
							}
						]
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

param(
    [ValidateSet("Rename", "ListOnly")]
    [string]$Action = "Rename",

    [string]$NamePrefix,

    [int]$NameLength,

    [Parameter(Mandatory = $false)]
    [ValidateSet("All", "Windows", "MacOS", "Other")]
    [string]$OsFilter = "All",

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

function Get-GraphPagedResult {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri
    )
    $results = @()
    $nextLink = $Uri
    do {
        $response = Invoke-MgGraphRequest -Uri $nextLink -Method GET -ErrorAction Stop
        if ($response.value) {
            $results += $response.value
        }
        $nextLink = $response.'@odata.nextLink'
    } while ($nextLink)
    return $results
}

function ConvertTo-NormalizedSerial {
    param([string]$SerialNumber)

    if ([string]::IsNullOrWhiteSpace($SerialNumber)) {
        return $null
    }

    # Whitespace is removed because the same value is reported with and without spaces
    # ("Default string" / "Defaultstring")
    return ($SerialNumber -replace '\s', '').ToUpperInvariant()
}

function Test-PlaceholderSerial {
    param([string]$NormalizedSerial)

    # OEM default values that unrelated machines share - they never identify a device
    $placeholderSerials = @(
        'DEFAULTSTRING', 'TOBEFILLEDBYO.E.M.', 'TOBEFILLEDBYOEM', 'SYSTEMSERIALNUMBER', 'CHASSISSERIALNUMBER',
        'SERIALNUMBER', 'SERIAL', 'NONE', 'N/A', 'NA', 'UNKNOWN', 'INVALID', 'NOTSPECIFIED', 'NOTAPPLICABLE',
        'NOTAVAILABLE', 'O.E.M.', 'OEM', '123456789', '1234567890', '0123456789', '0123456789ABCDEF'
    )

    if ([string]::IsNullOrEmpty($NormalizedSerial)) {
        return $true
    }
    if ($NormalizedSerial -in $placeholderSerials) {
        return $true
    }
    # One repeated character, for example "0", "00000000" or "XXXXXXXX"
    if ($NormalizedSerial -match '^(.)\1*$') {
        return $true
    }

    return $false
}

function Get-SharedSerialNumber {
    # Returns the serial number all devices share, or $null when one of them has an empty or placeholder
    # serial number or the serial numbers differ
    param([object[]]$Devices)

    $sharedSerial = $null
    foreach ($device in $Devices) {
        $serial = ConvertTo-NormalizedSerial -SerialNumber $device.serialNumber
        if (Test-PlaceholderSerial -NormalizedSerial $serial) {
            return $null
        }
        if ($null -eq $sharedSerial) {
            $sharedSerial = $serial
        }
        elseif ($serial -cne $sharedSerial) {
            return $null
        }
    }
    return $sharedSerial
}

function ConvertTo-UtcDateTime {
    param($Value)
    if ($null -eq $Value -or "$Value" -eq "") { return $null }
    if ($Value -is [datetime]) {
        $parsed = $Value.ToUniversalTime()
    }
    else {
        $parsed = [datetime]::MinValue
        $styles = [System.Globalization.DateTimeStyles]::AdjustToUniversal -bor [System.Globalization.DateTimeStyles]::AssumeUniversal
        if (-not [datetime]::TryParse([string]$Value, [System.Globalization.CultureInfo]::InvariantCulture, $styles, [ref]$parsed)) {
            return $null
        }
    }
    if ($parsed.Year -le 1) { return $null }
    return $parsed
}

function Format-UtcText {
    param($Value)
    $parsed = ConvertTo-UtcDateTime -Value $Value
    if ($parsed) { return "$($parsed.ToString('yyyy-MM-dd HH:mm')) UTC" }
    return "$Value"
}

# One row of the Output Data table for every record of a duplicate name
function New-DuplicateRow {
    param($Device, [string]$Result)
    $enrolled = ConvertTo-UtcDateTime -Value $Device.enrolledDateTime
    [PSCustomObject]@{
        DeviceName      = $Device.deviceName
        SerialNumber    = $Device.serialNumber
        OperatingSystem = $Device.operatingSystem
        Ownership       = $Device.managedDeviceOwnerType
        EnrolledUtc     = $(if ($enrolled) { $enrolled.ToString('yyyy-MM-dd HH:mm:ss') } else { '' })
        Result          = $Result
        IntuneDeviceId  = $Device.id
    }
}

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.1.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "Action: $Action" -Verbose
Write-RjRbLog -Message "NamePrefix: $NamePrefix" -Verbose
Write-RjRbLog -Message "NameLength: $NameLength" -Verbose
Write-RjRbLog -Message "OsFilter: $OsFilter" -Verbose

#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################

Write-Output ""
Write-Output "Parameter Validation"
Write-Output "---------------------"

Write-Output "Action: $Action"
if ($Action -eq 'Rename') {
    if ([string]::IsNullOrEmpty($NamePrefix)) {
        Write-Error "Renaming needs a device name prefix. Enter one, or choose 'Only list duplicate devices' to list the duplicates without renaming them." -ErrorAction Continue
        throw "Invalid parameter: NamePrefix is empty"
    }
    if ($NameLength -le $NamePrefix.Length) {
        Write-Error "NameLength ($NameLength) must be greater than the length of NamePrefix ('$NamePrefix', length $($NamePrefix.Length)). There must be room for at least one random digit suffix character." -ErrorAction Continue
        throw "Invalid parameter: NameLength must be greater than NamePrefix.Length"
    }
    # The random digits are drawn as one 64-bit number
    if (($NameLength - $NamePrefix.Length) -gt 18) {
        Write-Error "NameLength ($NameLength) leaves $($NameLength - $NamePrefix.Length) random digits after the prefix '$NamePrefix'; at most 18 are supported. Use a shorter total name length." -ErrorAction Continue
        throw "Invalid parameter: more than 18 random digits"
    }

    Write-Output "NamePrefix: '$NamePrefix' (length $($NamePrefix.Length))"
    Write-Output "NameLength: $NameLength (suffix digits: $($NameLength - $NamePrefix.Length))"
}
Write-Output "OsFilter: $OsFilter"
Write-Output "Parameter validation passed."

#endregion Parameter Validation

########################################################
#region     Connect Part
########################################################

Write-Output ""
Write-Output "Connect Part"
Write-Output "---------------------"

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
    Write-RjRbLog -Message "Connected to Microsoft Graph via managed identity." -Verbose
}
catch {
    Write-Error "Failed to connect to Microsoft Graph using the managed identity. Ensure that 'Connect-MgGraph -Identity' is supported in this Azure Automation account and that the system-assigned managed identity is enabled. Required Graph application permissions: DeviceManagementManagedDevices.Read.All and DeviceManagementManagedDevices.ReadWrite.All. Error: $_" -ErrorAction Continue
    throw $_
}

#endregion Connect Part

########################################################
#region     StatusQuo & Preflight-Check Part
########################################################

Write-Output ""
Write-Output "Get StatusQuo"
Write-Output "---------------------"

try {
    $countResponse = Invoke-MgGraphRequest `
        -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?`$count=true&`$top=1&`$select=id" `
        -Method GET `
        -Headers @{ "ConsistencyLevel" = "eventual" } `
        -ErrorAction Stop
    $totalDeviceCount = $countResponse."@odata.count"
}
catch {
    Write-Error "Failed to retrieve the managed device count from Intune (GET /deviceManagement/managedDevices). If the error is 403 Forbidden, grant the managed identity the 'DeviceManagementManagedDevices.Read.All' application permission in Entra ID and wait up to 10 minutes for propagation. Error: $_" -ErrorAction Continue
    throw $_
}

Write-RjRbLog -Message "Total managed devices in Intune: $totalDeviceCount" -Verbose
Write-Output "Total managed devices: $totalDeviceCount"

if ($totalDeviceCount -eq 0) {
    Write-Error "No managed devices found in Intune. Nothing to process." -ErrorAction Continue
    throw "Preflight failed: no managed devices found"
}

#endregion StatusQuo & Preflight-Check Part

########################################################
#region     Main Part
########################################################

Write-Output ""
Write-Output "Main Part"
Write-Output "---------------------"

# Retrieve all managed devices with pagination
Write-Output ""
Write-Output "Retrieving all Intune managed devices..."
Write-Output "---------------------"
Write-RjRbLog -Message "Retrieving all Intune managed devices via pagination." -Verbose

try {
    $allDevices = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?`$select=id,deviceName,operatingSystem,managedDeviceOwnerType,enrolledDateTime,azureADDeviceId,serialNumber"
    Write-RjRbLog -Message "Retrieved $($allDevices.Count) managed devices." -Verbose
    Write-Output "Retrieved $($allDevices.Count) managed devices."
}
catch {
    Write-Error "Failed to retrieve the full list of Intune managed devices via pagination (GET /deviceManagement/managedDevices). If the error is 403 Forbidden, grant the managed identity the 'DeviceManagementManagedDevices.Read.All' application permission in Entra ID and wait up to 10 minutes for propagation. Error: $_" -ErrorAction Continue
    throw $_
}

# Pre-fetch all Autopilot device identities for in-memory lookup (avoids per-device filter queries that return 500)
Write-Output ""
Write-Output "Retrieving all Windows Autopilot device identities..."
Write-Output "---------------------"
Write-RjRbLog -Message "Retrieving all Windows Autopilot device identities via pagination." -Verbose

$autopilotLookup = @{}
try {
    $allAutopilotDevices = Get-GraphPagedResult -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeviceIdentities"
    foreach ($ap in $allAutopilotDevices) {
        if ($ap.azureActiveDirectoryDeviceId) {
            $autopilotLookup[$ap.azureActiveDirectoryDeviceId] = $ap
        }
    }
    Write-RjRbLog -Message "Retrieved $($allAutopilotDevices.Count) Autopilot device identities." -Verbose
    Write-Output "Retrieved $($allAutopilotDevices.Count) Autopilot device identities."
}
catch {
    Write-RjRbLog -Message "WARNING: Failed to retrieve Windows Autopilot device identities. Autopilot display name sync will be skipped for this run. Error: $_" -Verbose
    Write-Output "WARNING: Autopilot device retrieval failed - Autopilot sync skipped for this run. Error: $_"
}

# Apply OS filter
$filteredDevices = switch ($OsFilter) {
    'Windows' { $allDevices | Where-Object { $_.operatingSystem -eq 'Windows' } }
    'MacOS'   { $allDevices | Where-Object { $_.operatingSystem -eq 'macOS' } }
    'Other'   { $allDevices | Where-Object { $_.operatingSystem -notin @('Windows', 'macOS') } }
    default   { $allDevices }
}
if ($OsFilter -ne 'All') {
    Write-RjRbLog -Message "Devices after OS filter ($OsFilter): $($filteredDevices.Count) of $($allDevices.Count)." -Verbose
    Write-Output "Devices after OS filter ($OsFilter): $($filteredDevices.Count) of $($allDevices.Count)."
}

# Group devices by deviceName to detect duplicates
$deviceGroups = $filteredDevices | Group-Object -Property deviceName

$renamedCount = 0
$wouldRenameCount = 0
$notRenamedCount = 0
$pendingRenameCount = 0
$syncedCount = 0
$autopilotDifferentCount = 0
$sameSerialCount = 0
$duplicateRows = [System.Collections.Generic.List[object]]::new()

# Intune reports a rename as done once the device accepted it, but Windows applies the new name only at the next
# restart and reports the duplicate name until then. A rename done this recently is therefore not sent again.
$renameRestartWindowDays = 14
$renameRestartCutoff = (Get-Date).ToUniversalTime().AddDays(-$renameRestartWindowDays)

if ($Action -eq 'Rename') {
    $suffixLength = $NameLength - $NamePrefix.Length
    $maxSuffix = [long][Math]::Pow(10, $suffixLength) - 1
    $usedNames = [System.Collections.Generic.HashSet[string]]::new(
        [string[]]($allDevices | ForEach-Object { $_.deviceName }),
        [System.StringComparer]::OrdinalIgnoreCase
    )

    # Windows accepts only names of at most 15 letters, digits and hyphens that are not all digits. This is checked
    # before the first change and only when a Windows device would be renamed, so a macOS-only setup keeps its names.
    $windowsCandidates = @(foreach ($group in $deviceGroups) {
            if ($group.Count -lt 2 -or (Get-SharedSerialNumber -Devices $group.Group)) { continue }
            $newest = $group.Group | Sort-Object -Property enrolledDateTime -Descending | Select-Object -First 1
            if ($newest.managedDeviceOwnerType -eq 'company' -and $newest.operatingSystem -eq 'Windows') { $newest }
        })
    if ($windowsCandidates.Count -gt 0) {
        $nameProblems = @()
        if ($NameLength -gt 15) {
            $nameProblems += "the total name length is $NameLength, but Windows device names have at most 15 characters"
        }
        if ($NamePrefix -notmatch '^[A-Za-z0-9-]+$') {
            $nameProblems += "the prefix '$NamePrefix' contains characters other than letters, digits and hyphens"
        }
        elseif ($NamePrefix -notmatch '[A-Za-z-]') {
            $nameProblems += "the prefix '$NamePrefix' has only digits, so the new names would consist of digits only"
        }
        if ($nameProblems.Count -gt 0) {
            Write-Error "$($windowsCandidates.Count) Windows device(s) would be renamed, but $($nameProblems -join '; and '). Adjust 'Device name prefix' or 'Total name length', or set the operating system filter to macOS only. Nothing was changed." -ErrorAction Continue
            throw "Invalid parameter: the generated names are not valid Windows device names"
        }
    }
}

foreach ($group in $deviceGroups) {
    # Records that all carry the same serial number are one device that re-enrolled: the newest record is the
    # live device and the others are stale records with the old name. Renaming would only rename the live
    # device, so the group is left unchanged; removing stale records is the job of the duplicate cleanup runbook.
    $sharedSerial = $null
    if ($group.Count -gt 1) {
        $sharedSerial = Get-SharedSerialNumber -Devices $group.Group
    }
    if ($sharedSerial) {
        $sameSerialCount++
        Write-Output "Skipping duplicate name '$($group.Name)': all $($group.Count) records have the serial number '$($group.Group[0].serialNumber)' (stale records of one re-enrolled device). Remove the stale records with the runbook Cleanup Duplicate Intune Devices."
        Write-RjRbLog -Message "Skipping duplicate name '$($group.Name)': $($group.Count) records share serial number '$sharedSerial' (ids: $(@($group.Group | ForEach-Object { $_.id }) -join ', '))." -Verbose
        foreach ($record in @($group.Group | Sort-Object -Property enrolledDateTime -Descending)) {
            $duplicateRows.Add((New-DuplicateRow -Device $record -Result "Not renamed: all records have the same serial number (stale records of one re-enrolled device)"))
        }
    }
    elseif ($group.Count -gt 1) {
        # Duplicate group — sort by enrolledDateTime descending, rename the most recently enrolled
        $sortedDevices = $group.Group | Sort-Object -Property enrolledDateTime -Descending
        $deviceToRename = $sortedDevices[0]
        foreach ($record in @($sortedDevices | Select-Object -Skip 1)) {
            $duplicateRows.Add((New-DuplicateRow -Device $record -Result "Keeps its name (enrolled earlier)"))
        }

        # Intune renames only corporate-owned Windows and macOS devices, and a rename sent by an earlier run is not
        # sent again. In these cases nothing is written, not to Autopilot either, so both keep the same name.
        $skipReason = $null
        $pendingRename = $null
        $sentRename = $null
        if ($deviceToRename.managedDeviceOwnerType -ne 'company') {
            $skipReason = "it is personally owned, and Intune renames only corporate-owned devices"
        }
        elseif ($deviceToRename.operatingSystem -notin @('Windows', 'macOS')) {
            $skipReason = "it is $($deviceToRename.operatingSystem), and Intune renames only Windows and macOS devices"
        }
        else {
            try {
                $actionCheck = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$($deviceToRename.id)?`$select=deviceActionResults" -Method GET -ErrorAction Stop
                $renameActions = @($actionCheck.deviceActionResults | Where-Object { $_.actionName -eq 'setDeviceName' })
                $pendingRename = $renameActions | Where-Object { $_.actionState -in @('pending', 'active') } | Select-Object -First 1
                if (-not $pendingRename) {
                    $sentRename = $renameActions | Where-Object {
                        $doneAt = ConvertTo-UtcDateTime -Value $(if ($_.lastUpdatedDateTime) { $_.lastUpdatedDateTime } else { $_.startDateTime })
                        $_.actionState -eq 'done' -and $doneAt -and $doneAt -ge $renameRestartCutoff
                    } | Select-Object -First 1
                }
            }
            catch {
                Write-RjRbLog -Message "WARNING: Could not check pending actions for '$($deviceToRename.deviceName)'. Proceeding with rename. Error: $_" -Verbose
            }
        }

        if ($skipReason) {
            $notRenamedCount++
            Write-Output "Not renaming duplicate device '$($deviceToRename.deviceName)' (id: $($deviceToRename.id)): $skipReason. Intune and Autopilot stay unchanged."
            Write-RjRbLog -Message "Not renaming duplicate device '$($deviceToRename.deviceName)' (id: $($deviceToRename.id), ownership: $($deviceToRename.managedDeviceOwnerType), OS: $($deviceToRename.operatingSystem))." -Verbose
            $duplicateRows.Add((New-DuplicateRow -Device $deviceToRename -Result "Not renamed: $skipReason"))
            continue
        }
        if ($pendingRename) {
            $pendingRenameCount++
            $pendingSince = Format-UtcText -Value $pendingRename.startDateTime
            Write-Output "Not renaming duplicate device '$($deviceToRename.deviceName)' (id: $($deviceToRename.id)): a rename is already $($pendingRename.actionState) since $pendingSince. Intune and Autopilot stay unchanged."
            Write-RjRbLog -Message "Rename action already $($pendingRename.actionState) for '$($deviceToRename.deviceName)' (started: $pendingSince). Skipping." -Verbose
            $duplicateRows.Add((New-DuplicateRow -Device $deviceToRename -Result "Not renamed: a rename is already $($pendingRename.actionState) since $pendingSince"))
            continue
        }
        if ($sentRename) {
            $pendingRenameCount++
            $sentAt = Format-UtcText -Value $(if ($sentRename.lastUpdatedDateTime) { $sentRename.lastUpdatedDateTime } else { $sentRename.startDateTime })
            Write-Output "Not renaming duplicate device '$($deviceToRename.deviceName)' (id: $($deviceToRename.id)): a rename was sent on $sentAt and takes effect when the device restarts. Intune and Autopilot stay unchanged."
            Write-RjRbLog -Message "Rename action done for '$($deviceToRename.deviceName)' on $sentAt, waiting for a restart of the device. Skipping." -Verbose
            $duplicateRows.Add((New-DuplicateRow -Device $deviceToRename -Result "Not renamed: a rename was sent on $sentAt and takes effect when the device restarts"))
            continue
        }

        if ($Action -eq 'ListOnly') {
            $wouldRenameCount++
            Write-Output "Would rename duplicate device '$($deviceToRename.deviceName)' (id: $($deviceToRename.id)). Nothing is changed in this mode."
            $duplicateRows.Add((New-DuplicateRow -Device $deviceToRename -Result "Would be renamed"))
            continue
        }

        if ($maxSuffix -lt 1000) {
            # Few random digits: pick one of the names that are still free, so the run does not give up while names are left
            $freeNames = @(for ($suffix = 0; $suffix -le $maxSuffix; $suffix++) {
                    $candidate = "$NamePrefix$($suffix.ToString().PadLeft($suffixLength, '0'))"
                    if (-not $usedNames.Contains($candidate)) { $candidate }
                })
            if ($freeNames.Count -eq 0) {
                Write-Error "All $($maxSuffix + 1) names from the prefix '$NamePrefix' with $suffixLength random digit(s) are in use, so the duplicate device '$($deviceToRename.deviceName)' (id: $($deviceToRename.id)) cannot get a new name. Increase 'Total name length'." -ErrorAction Continue
                throw "No free device name left for the prefix $NamePrefix"
            }
            $newName = $freeNames[(Get-Random -Minimum 0 -Maximum $freeNames.Count)]
        }
        else {
            $attempts = 0
            do {
                $randomSuffix = (Get-Random -Minimum 0 -Maximum ($maxSuffix + 1)).ToString().PadLeft($suffixLength, '0')
                $newName = "$NamePrefix$randomSuffix"
                $attempts++
                if ($attempts -gt 100) {
                    Write-Error "Could not generate a unique device name after 100 attempts for device '$($deviceToRename.deviceName)' (id: $($deviceToRename.id))." -ErrorAction Continue
                    throw "Failed to generate unique name for device $($deviceToRename.id)"
                }
            } while ($usedNames.Contains($newName))
        }
        $usedNames.Add($newName) | Out-Null

        Write-Output "Renaming duplicate device '$($deviceToRename.deviceName)' (id: $($deviceToRename.id)) -> '$newName'"
        Write-RjRbLog -Message "Renaming duplicate device '$($deviceToRename.deviceName)' (id: $($deviceToRename.id)) to '$newName'." -Verbose

        # Rename the Intune managed device (setDeviceName via beta; ownership, platform and pending renames are checked above)
        try {
            Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/beta/deviceManagement/managedDevices/$($deviceToRename.id)/setDeviceName" -Method POST -Body (@{ deviceName = $newName } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
            Write-RjRbLog -Message "Intune device rename queued successfully (takes effect at next check-in)." -Verbose
            Write-Output "  Intune rename queued (takes effect at next device check-in and reboot)."
        }
        catch {
            Write-Error "Failed to rename Intune managed device '$($deviceToRename.deviceName)' (Intune id: $($deviceToRename.id)) via POST beta/deviceManagement/managedDevices/$($deviceToRename.id)/setDeviceName. If the error is 403 Forbidden, the managed identity requires the 'DeviceManagementManagedDevices.ReadWrite.All' application permission in Entra ID. Note: the rename is applied at next device check-in; it does not take effect immediately. Error: $_" -ErrorAction Continue
            throw $_
        }

        # Persist new name in matching Autopilot device object
        if ($deviceToRename.azureADDeviceId) {
            $autopilotDevice = $autopilotLookup[$deviceToRename.azureADDeviceId]
            if ($autopilotDevice) {
                try {
                    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeviceIdentities/$($autopilotDevice.id)/updateDeviceProperties" -Method POST -Body (@{ displayName = $newName } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
                    Write-RjRbLog -Message "Autopilot device display name updated to '$newName'." -Verbose
                    Write-Output "  Autopilot display name updated to '$newName'."
                }
                catch {
                    Write-Error "Failed to update the Windows Autopilot device display name for '$($deviceToRename.deviceName)' (Entra device ID: $($deviceToRename.azureADDeviceId)) via POST /deviceManagement/windowsAutopilotDeviceIdentities/.../updateDeviceProperties. If the error is 403 Forbidden, the managed identity requires the 'DeviceManagementServiceConfig.ReadWrite.All' application permission in Entra ID. Error: $_" -ErrorAction Continue
                    throw $_
                }
            }
            else {
                Write-RjRbLog -Message "No matching Autopilot device found for azureADDeviceId '$($deviceToRename.azureADDeviceId)'. Skipping Autopilot sync." -Verbose
                Write-Output "  No Windows Autopilot record for this device, so only the Intune name changes."
            }
        }

        $renamedCount++
        $duplicateRows.Add((New-DuplicateRow -Device $deviceToRename -Result "Renamed to '$newName' (applies when the device restarts)"))
    }
    else {
        # Unique device — persist current name in Autopilot object (idempotent sync)
        $device = $group.Group[0]
        if ($device.azureADDeviceId) {
            $autopilotDevice = $autopilotLookup[$device.azureADDeviceId]
            if ($autopilotDevice -and $autopilotDevice.displayName -ne $device.deviceName) {
                if ($Action -eq 'ListOnly') {
                    $autopilotDifferentCount++
                    continue
                }
                try {
                    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeviceIdentities/$($autopilotDevice.id)/updateDeviceProperties" -Method POST -Body (@{ displayName = $device.deviceName } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
                    Write-RjRbLog -Message "Synced Autopilot display name for unique device '$($device.deviceName)'." -Verbose
                    $syncedCount++
                }
                catch {
                    Write-Error "Failed to sync the Windows Autopilot device display name for unique device '$($device.deviceName)' (Entra device ID: $($device.azureADDeviceId)) via POST /deviceManagement/windowsAutopilotDeviceIdentities/.../updateDeviceProperties. If the error is 403 Forbidden, the managed identity requires the 'DeviceManagementServiceConfig.ReadWrite.All' application permission in Entra ID. Error: $_" -ErrorAction Continue
                    throw $_
                }
            }
        }
    }
}

Write-Output ""
Write-Output "Summary"
Write-Output "---------------------"
if ($Action -eq 'Rename') {
    Write-Output "Devices renamed (duplicate resolution): $renamedCount"
}
else {
    Write-Output "Devices that would be renamed (nothing was changed): $wouldRenameCount"
}
Write-Output "Duplicate names not renamed (personal device or unsupported OS): $notRenamedCount"
Write-Output "Duplicate names with a rename already sent (pending or waiting for a restart): $pendingRenameCount"
if ($Action -eq 'Rename') {
    Write-Output "Autopilot display names synced (unique devices): $syncedCount"
}
else {
    Write-Output "Autopilot display names that differ (unique devices, not changed in this mode): $autopilotDifferentCount"
}
Write-Output "Duplicate names skipped (all records share one serial number): $sameSerialCount"
Write-RjRbLog -Message "Run complete. Action: $Action, Renamed: $renamedCount, Would rename: $wouldRenameCount, Not renamed (personal or unsupported OS): $notRenamedCount, Rename sent: $pendingRenameCount, Synced: $syncedCount, Autopilot names differing: $autopilotDifferentCount, Skipped (same serial number): $sameSerialCount." -Verbose

if ($duplicateRows.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Duplicate device names' })
    Write-Output $duplicateRows
}
else {
    Write-Output ""
    Write-Output "No duplicate device names found."
}

#endregion Main Part

########################################################
#region     Cleanup
########################################################

Write-Output ""
Write-Output "Cleanup"
Write-Output "---------------------"

try {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
    Write-RjRbLog -Message "Disconnected from Microsoft Graph." -Verbose
}
catch {
    Write-Warning "Could not cleanly disconnect from Microsoft Graph: $_"
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
