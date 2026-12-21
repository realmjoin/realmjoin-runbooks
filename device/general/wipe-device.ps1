<#
    .SYNOPSIS
    Wipe this Windows or macOS device and clean up its records

    .DESCRIPTION
    Wipes this Windows or macOS device. Optionally it also cleans up what is left of it: the Intune record, the Autopilot registration and the Entra ID object can be deleted or disabled. For Windows you can choose a protected wipe and a longer compliance grace period after re-enrollment, for macOS a recovery code and how the OS is erased. A wipe removes all data on the device and cannot be undone. The wipe can be skipped when Defender for Endpoint rates the device as medium or high risk.

    .PARAMETER DeviceId
    Entra ID device ID of the device the runbook acts on. Set by the portal from the selected device.

    .PARAMETER wipeDevice
    Completely wipe erases all user and enrollment data on the device. Do not wipe leaves the device untouched and only runs the selected cleanup steps.

    .PARAMETER useProtectedWipe
    Keeps trying to wipe even if the device is switched off in between, so the wipe cannot be dodged by powering off. Windows only.

    .PARAMETER removeIntuneDevice
    Deletes the device record in Intune. Only sensible when the device is already wiped or destroyed.

    .PARAMETER removeAutopilotDevice
    Removing the device from the Autopilot database lets it leave the tenant and be registered elsewhere. Keeping it allows a later redeployment in this tenant. Windows only.

    .PARAMETER removeAADDevice
    Whether the Entra ID device object is deleted after the wipe. Preset in the runbook customization.

    .PARAMETER disableAADDevice
    Disabling blocks sign-ins from the device but keeps its object in Entra ID. Keep leaves the Entra ID object unchanged.

    .PARAMETER skipWipeIfAtRisk
    Skips the wipe when Microsoft Defender for Endpoint rates the device as medium or high risk. That keeps evidence intact on a device that may be part of a security incident.

    .PARAMETER addToExclusionGroup
    Adds the device to the compliance exclusion group so it gets a longer compliance grace period when it is re-enrolled through Autopilot. Windows only.

    .PARAMETER exclusionGroupName
    Display name of the exclusion group the device is added to. An object ID preset in the runbook customization takes precedence.

    .PARAMETER exclusionGroupId
    Object ID of the exclusion group. Preset in the runbook customization and used instead of the group name to avoid name clashes.

    .PARAMETER macOsRecoveryCode
    Recovery code for older Macs that need one to be wiped. Newer devices ignore it. Preset in the runbook customization.

    .PARAMETER macOsObliterationBehavior
    How a Mac is erased: erase user data first and fall back to erasing the OS, never erase the OS, warn before erasing the OS, or always erase the OS.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "DeviceId": {
                "Hide": true
            },
            "removeAADDevice": {
                "Hide": true
            },
            "disableAADDevice": {
                "DisplayName": "Disable Entra ID device object?",
                "SelectSimple": {
                    "Disable device in Entra ID": true,
                    "Keep the Entra ID device unchanged": false
                }
            },
            "wipeDevice": {
                "DisplayName": "Wipe this device?",
                "Select": {
                    "Options": [
                        {
                            "Display": "Completely wipe device (Windows: not keeping user or enrollment data)",
                            "Value": true,
                            "Customization": {
                                "Hide": [
                                    "removeIntuneDevice"
                                ]
                            }
                        },
                        {
                            "Display": "Do not wipe device",
                            "Value": false,
                            "Customization": {
                                "Hide": [
                                    "useProtectedWipe",
                                    "skipWipeIfAtRisk"
                                ]
                            }
                        }
                    ],
                    "ShowValue": false
                }
            },
            "useProtectedWipe": {
                "DisplayName": "Use protected wipe (Windows)?"
            },
            "skipWipeIfAtRisk": {
                "DisplayName": "Only wipe if the device is not at risk?",
                "SelectSimple": {
                    "Only wipe if the Defender risk score is not medium or high": true,
                    "Wipe regardless of the Defender risk score": false
                }
            },
            "addToExclusionGroup": {
                "DisplayName": "Add to compliance exclusion group (Windows)?",
                "Select": {
                    "Options": [
                        {
                            "Display": "Add device to the compliance exclusion group",
                            "Value": true
                        },
                        {
                            "Display": "Do not add to the exclusion group",
                            "Value": false,
                            "Customization": {
                                "Hide": [
                                    "exclusionGroupName"
                                ]
                            }
                        }
                    ],
                    "ShowValue": false
                }
            },
            "exclusionGroupName": {
                "DisplayName": "Compliance exclusion group name"
            },
            "exclusionGroupId": {
                "DisplayName": "Compliance exclusion group object ID",
                "Hide": true
            },
            "removeIntuneDevice": {
                "DisplayName": "Delete device from Intune?",
                "SelectSimple": {
                    "Delete device from Intune (only if device is already wiped or destroyed)": true,
                    "Keep the Intune record": false
                }
            },
            "removeAutopilotDevice": {
                "DisplayName": "Delete from Autopilot database (Windows)?",
                "SelectSimple": {
                    "Remove from Autopilot (the device can leave the tenant)": true,
                    "Keep the device in Autopilot": false
                }
            },
            "macOsRecoveryCode": {
                "DisplayName": "Recovery code (macOS)",
                "Hide": true
            },
            "macOsObliterationBehavior": {
                "DisplayName": "Obliteration behavior (macOS)",
                "SelectSimple": {
                    "Erase user data (EACS), erase the OS if that fails": "default",
                    "Erase user data (EACS), never erase the OS": "doNotObliterate",
                    "Erase user data (EACS), else warn and erase the OS": "obliterateWithWarning",
                    "Always erase the OS": "always"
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

param (
    [Parameter(Mandatory = $true)]
    [string] $DeviceId,
    [bool] $wipeDevice = $true,
    [bool] $useProtectedWipe = $false,
    [bool] $removeIntuneDevice = $false,
    [bool] $removeAutopilotDevice = $false,
    [bool] $removeAADDevice = $false,
    [bool] $disableAADDevice = $false,
    # If true, only wipe the device when its Defender risk score is not Medium or High (protects forensic data of devices involved in a security incident).
    [bool] $skipWipeIfAtRisk = $false,
    # Windows-only. If true, add the device to the compliance exclusion group for a longer grace period after re-enrollment.
    [bool] $addToExclusionGroup = $false,
    # EntraID exclusion group granting a longer compliance grace period to freshly (re)enrolled Autopilot devices.
    [string] $exclusionGroupName = "cfg - Intune - Windows - Compliance for unenrolled Autopilot devices (devices)",
    # Optional. Object ID of the exclusion group. If set, it overrides $exclusionGroupName (avoids name conflicts). Hidden by default; set via Runbook Customization.
    [string] $exclusionGroupId = "",
    # Only for old MacOS devices. Newer devices can be wiped without a recovery code.
    [string] $macOsRecoveryCode = "123456",
    # "default": Use EACS to wipe user data, reatining the OS. Will wipe the OS, if EACS fails.
    [string] $macOsObliterationBehavior = "default",
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.2.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

############################################################
#region     RJ Log Part
#
############################################################

Write-RjRbLog -Message "Submitted parameters:" -Verbose
Write-RjRbLog -Message "DeviceId: $DeviceId" -Verbose
Write-RjRbLog -Message "wipeDevice: $wipeDevice" -Verbose
Write-RjRbLog -Message "useProtectedWipe: $useProtectedWipe" -Verbose
Write-RjRbLog -Message "removeIntuneDevice: $removeIntuneDevice" -Verbose
Write-RjRbLog -Message "removeAutopilotDevice: $removeAutopilotDevice" -Verbose
Write-RjRbLog -Message "removeAADDevice: $removeAADDevice" -Verbose
Write-RjRbLog -Message "disableAADDevice: $disableAADDevice" -Verbose
Write-RjRbLog -Message "skipWipeIfAtRisk: $skipWipeIfAtRisk" -Verbose
Write-RjRbLog -Message "addToExclusionGroup: $addToExclusionGroup" -Verbose
Write-RjRbLog -Message "exclusionGroupName: $exclusionGroupName" -Verbose
Write-RjRbLog -Message "exclusionGroupId: $exclusionGroupId" -Verbose
Write-RjRbLog -Message "macOsObliterationBehavior: $macOsObliterationBehavior" -Verbose

#endregion RJ Log Part

############################################################
#region     Function Definitions
#
############################################################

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

#endregion Function Definitions

############################################################
#region     Connect Part
#
############################################################

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph: $($_.Exception.Message)" -ErrorAction Continue
    throw
}
# Return Graph responses as objects, the same shape the earlier RunbookHelper REST calls returned.
$PSDefaultParameterValues['Invoke-MgGraphRequest:OutputType'] = 'PSObject'

# Defender for Endpoint is only required when the risk-based wipe protection is enabled.
if ($wipeDevice -and $skipWipeIfAtRisk) {
    Connect-RjRbDefenderATP
}

#endregion Connect Part

############################################################
#region     Defender Risk Preflight (runs first, may abort)
#
############################################################

# Evaluate the device's Defender for Endpoint risk score before doing anything else.
# If the device is at risk (Medium/High), abort immediately to protect forensic data
# (e.g. logs) of a device that may be involved in a security incident.
if ($wipeDevice -and $skipWipeIfAtRisk) {
    "## 'Skip wipe if at risk' is enabled. Checking Microsoft Defender for Endpoint risk score..."
    try {
        # From experience the first result seems to be the "freshest" candidate.
        $atpDevice = Invoke-RjRbRestMethodDefenderATP -Resource "/machines" -OdFilter "aadDeviceId eq $DeviceId" -ErrorAction Stop |
            Sort-Object { [datetime]$_.lastSeen } -Descending |
            Select-Object -First 1
    }
    catch {
        "## Error Message: $($_.Exception.Message)"
        "## Please see 'All logs' for more details."
        "## Execution stopped."
        throw "Could not determine the device's Defender risk score. Aborting to avoid wiping a potentially at-risk device."
    }

    if ($atpDevice) {
        "## Defender risk score: '$($atpDevice.riskScore)'"
        if ($atpDevice.riskScore -in @('Medium', 'High')) {
            ""
            "!!!!! Warning !!!!!"
            "Defender risk score of this device is '$($atpDevice.riskScore)'."
            "The device may be involved in a security incident. Wiping it now could destroy forensic data (e.g. logs)."
            "Please align with your security team before wiping this device."
            "To wipe it anyway, disable 'Only wipe if device is not at risk' and re-run this runbook."
            "!!!!!!!!!!!!!!!!!!!!!!!!!!"
            ""
            throw "Execution stopped: Defender risk score is '$($atpDevice.riskScore)'. Wipe cancelled to protect forensic data. Align with security or disable 'Only wipe if device is not at risk'."
        }
    }
    else {
        "## Device not found in Defender for Endpoint. Risk score could not be determined; proceeding with wipe."
    }
}

#endregion Defender Risk Preflight

############################################################
#region     StatusQuo & Preflight-Check Part
#
############################################################

    #region Resolve Target Device
    ##############################

    # "Searching DeviceId $DeviceID."
    # $DeviceId is the Entra device ID (deviceId property), not the object ID, so it is resolved via $filter.
    $entraFilter = "deviceId eq '$($DeviceId -replace "'", "''")'"
    try {
        $entraDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/devices?`$filter=$([uri]::EscapeDataString($entraFilter))")
    }
    catch {
        "## Error: DeviceId $DeviceId could not be looked up in Entra ID. Nothing was changed."
        throw "Looking up DeviceId $DeviceId in Entra ID failed: $($_.Exception.Message)"
    }
    if ($entraDevices.Count -eq 0) {
        throw ("DeviceId $DeviceId not found in Entra ID.")
    }
    if ($entraDevices.Count -gt 1) {
        "## Error: $($entraDevices.Count) Entra ID device objects have the DeviceId $($DeviceId):"
        foreach ($entraDevice in $entraDevices) {
            "##   '$($entraDevice.displayName)' (Object ID $($entraDevice.id))"
        }
        "## Execution stopped before any change."
        throw "Several Entra ID device objects found for DeviceId $DeviceId. Nothing was changed."
    }
    $targetDevice = $entraDevices[0]

    # The owner is shown for information only; the run goes on without it.
    $owner = $null
    try {
        $owner = (Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/devices/$($targetDevice.id)/registeredOwners" -Method GET -ErrorAction Stop).value
    }
    catch {
        Write-RjRbLog -Message "Could not read the registered owners of the device: $($_.Exception.Message)" -Verbose
    }

    "## Processing device '$($targetDevice.displayName)' (DeviceId '$DeviceId')"
    if ($owner) {
        "## Device owner: '$($owner.UserPrincipalName)'"
    }

    #endregion Resolve Target Device

    #region Exclusion Group Preflight
    ##############################

    # Resolve the exclusion group upfront so the runbook fails BEFORE any destructive action
    # (wipe / delete / disable) if the group is missing. This avoids leaving the device in a
    # "half-baked" state (e.g. wiped but never added to the compliance exclusion group).
    $exclusionGroup = $null
    if ($addToExclusionGroup) {
        if ($targetDevice.operatingSystem -ne "Windows") {
            "## The compliance exclusion group is intended for Windows devices only. It will be skipped for this '$($targetDevice.operatingSystem)' device."
        }
        elseif ($removeAADDevice) {
            "## Device is being deleted from EntraID. Adding it to the exclusion group is not possible; it will be skipped."
        }
        else {
            if ($exclusionGroupId) {
                # An explicit Object ID always overrides the display name to avoid ambiguity from name conflicts.
                "## An exclusion group Object ID was provided; it overrides the group name."
                try {
                    $exclusionGroup = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$([uri]::EscapeDataString($exclusionGroupId))" -Method GET -ErrorAction Stop
                }
                catch {
                    if (-not (Test-GraphNotFound -ErrorRecord $_)) {
                        "## Error: Exclusion group with Object ID '$exclusionGroupId' could not be read: $($_.Exception.Message)"
                        "## Execution stopped before any destructive action to avoid leaving the device in an inconsistent state."
                        throw "Reading exclusion group with Object ID '$exclusionGroupId' failed. Aborting before wipe/delete."
                    }
                    $exclusionGroup = $null
                }
                if (-not $exclusionGroup) {
                    "## Error: Exclusion group with Object ID '$exclusionGroupId' not found in EntraID."
                    "## Execution stopped before any destructive action to avoid leaving the device in an inconsistent state."
                    throw "Exclusion group with Object ID '$exclusionGroupId' not found in EntraID. Aborting before wipe/delete. Please verify the group Object ID or disable 'Add device to compliance exclusion group'."
                }
                "## Preflight OK: exclusion group '$($exclusionGroup.displayName)' (Object ID '$exclusionGroupId') found."
            }
            else {
                $groupFilter = "displayName eq '$($exclusionGroupName -replace "'", "''")'"
                try {
                    $exclusionGroupCandidates = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=$([uri]::EscapeDataString($groupFilter))")
                }
                catch {
                    "## Error: Exclusion group '$exclusionGroupName' could not be looked up: $($_.Exception.Message)"
                    "## Execution stopped before any destructive action to avoid leaving the device in an inconsistent state."
                    throw "Looking up exclusion group '$exclusionGroupName' failed. Aborting before wipe/delete."
                }
                $exclusionGroup = $exclusionGroupCandidates | Select-Object -First 1
                if (-not $exclusionGroup) {
                    "## Error: Exclusion group '$exclusionGroupName' not found in EntraID."
                    "## Execution stopped before any destructive action to avoid leaving the device in an inconsistent state."
                    throw "Exclusion group '$exclusionGroupName' not found in EntraID. Aborting before wipe/delete. Please verify the group name or disable 'Add device to compliance exclusion group'."
                }
                "## Preflight OK: exclusion group '$exclusionGroupName' found."
            }
        }
    }

    #endregion Exclusion Group Preflight

    #region Resolve Intune Device
    ##############################

    # Intune and Autopilot records are resolved before the first change. The Entra ID object is changed last, so
    # a failed or impossible wipe never leaves the device without the Entra ID object a rerun needs.
    $mgdDevice = $null
    $mgdDevices = @()
    if ($wipeDevice -or $removeIntuneDevice -or $removeAutopilotDevice) {
        $intuneFilter = "azureADDeviceId eq '$($DeviceId -replace "'", "''")'"
        try {
            $mgdDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?`$filter=$([uri]::EscapeDataString($intuneFilter))")
        }
        catch {
            "## Error: DeviceId $DeviceId could not be looked up in Intune. Nothing was changed."
            throw "Looking up DeviceId $DeviceId in Intune failed: $($_.Exception.Message)"
        }
        if ($mgdDevices.Count -eq 1) {
            $mgdDevice = $mgdDevices[0]
        }
    }

    if ($wipeDevice -or $removeIntuneDevice) {
        $intuneActionText = $(if ($wipeDevice) { "wipe" } else { "deletion from Intune" })
        if ($mgdDevices.Count -eq 0) {
            "## Error: Device not found in Intune. The requested $intuneActionText is not possible."
            if ($wipeDevice) {
                "## Execution stopped before any change. To only clean up the remaining records, run the runbook again with 'Do not wipe device'."
            }
            else {
                "## Execution stopped before any change. To only clean up the remaining records, run the runbook again with 'Keep the Intune record'."
            }
            throw "DeviceId $DeviceId not found in Intune. The requested $intuneActionText was not done; nothing was changed."
        }
        if ($mgdDevices.Count -gt 1) {
            "## Error: $($mgdDevices.Count) Intune records found for DeviceId $($DeviceId):"
            foreach ($intuneRecord in $mgdDevices) {
                $lastSync = "never"
                if ($intuneRecord.lastSyncDateTime) {
                    $lastSyncUtc = ([datetime]$intuneRecord.lastSyncDateTime).ToUniversalTime()
                    if ($lastSyncUtc.Year -gt 1) {
                        $lastSync = "$($lastSyncUtc.ToString('yyyy-MM-dd HH:mm')) UTC"
                    }
                }
                "##   '$($intuneRecord.deviceName)' (Intune ID: $($intuneRecord.id), last sync: $lastSync)"
            }
            "## Execution stopped before any change. Delete the stale Intune records in the Intune admin center, then run the runbook again."
            throw "Several Intune records found for DeviceId $DeviceId. The requested $intuneActionText was not done; nothing was changed."
        }
        "## Intune record found: '$($mgdDevice.deviceName)' (Intune ID: $($mgdDevice.id))"
    }

    #endregion Resolve Intune Device

    #region Resolve Autopilot Device
    ##############################

    $apDevice = $null
    if ($removeAutopilotDevice) {
        $apFilter = "azureActiveDirectoryDeviceId eq '$($DeviceId -replace "'", "''")'"
        try {
            $apDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities?`$filter=$([uri]::EscapeDataString($apFilter))")
        }
        catch {
            "## Error: DeviceId $DeviceId could not be looked up in the Autopilot database. Nothing was changed."
            throw "Looking up DeviceId $DeviceId in Autopilot failed: $($_.Exception.Message)"
        }

        if ($apDevices.Count -eq 0) {
            # Hybrid joined devices: their Autopilot record points to another Entra ID device object, so the serial
            # number of the Intune record is used to find it. Only an exact match counts.
            $serialNumbers = @($mgdDevices | ForEach-Object { "$($_.serialNumber)".Trim() } | Where-Object { $_ } | Sort-Object -Unique)
            if ($serialNumbers.Count -gt 1) {
                "## Error: No Autopilot record points to this Entra ID device, and its Intune records have different serial numbers ($($serialNumbers -join ', '))."
                "## Execution stopped before any change. Delete the stale Intune records in the Intune admin center, then run the runbook again."
                throw "Autopilot record of DeviceId $DeviceId could not be determined. Nothing was changed."
            }
            if ($serialNumbers.Count -eq 1) {
                $serialNumber = $serialNumbers[0]
                "## No Autopilot record points to this Entra ID device. Looking it up by serial number '$serialNumber'."
                $serialFilter = "contains(serialNumber,'$($serialNumber -replace "'", "''")')"
                try {
                    $apCandidates = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities?`$filter=$([uri]::EscapeDataString($serialFilter))")
                }
                catch {
                    "## Error: Serial number '$serialNumber' could not be looked up in the Autopilot database. Nothing was changed."
                    throw "Looking up serial number '$serialNumber' in Autopilot failed: $($_.Exception.Message)"
                }
                $apDevices = @($apCandidates | Where-Object { "$($_.serialNumber)".Trim() -ieq $serialNumber })
            }
        }

        if ($apDevices.Count -gt 1) {
            "## Error: $($apDevices.Count) Autopilot records match this device:"
            foreach ($apRecord in $apDevices) {
                "##   Serial number '$($apRecord.serialNumber)' (Autopilot ID: $($apRecord.id), model: '$($apRecord.model)')"
            }
            "## Execution stopped before any change. Remove the correct record in the Intune admin center, or run the runbook again with 'Keep the device in Autopilot'."
            throw "Several Autopilot records found for DeviceId $DeviceId. Nothing was changed."
        }
        if ($apDevices.Count -eq 1) {
            $apDevice = $apDevices[0]
            "## Autopilot record found: serial number '$($apDevice.serialNumber)' (Autopilot ID: $($apDevice.id))"
        }
    }

    #endregion Resolve Autopilot Device

#endregion StatusQuo & Preflight-Check Part

############################################################
#region     Main Part
#
############################################################

    #region Exclusion Group Operations
    ##############################

    # Add the device to the compliance exclusion group so it receives a longer grace period
    # after it is re-enrolled via Autopilot. The group was already resolved (and validated to
    # exist) in the preflight above; $exclusionGroup is only set when an add should be attempted.
    if ($exclusionGroup) {
        # "Is device already member of the group?" (404 means not a member; any other error stops the run)
        $isGroupMember = $false
        try {
            Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($exclusionGroup.id)/members/$($targetDevice.id)" -Method GET -ErrorAction Stop | Out-Null
            $isGroupMember = $true
        }
        catch {
            if (-not (Test-GraphNotFound -ErrorRecord $_)) {
                "## Error Message: $($_.Exception.Message)"
                "## Please see 'All logs' for more details."
                "## Execution stopped before any change."
                throw "Checking whether device $($targetDevice.id) is a member of exclusion group '$($exclusionGroup.displayName)' failed!"
            }
        }
        if ($isGroupMember) {
            "## Device '$($targetDevice.displayName)' is already a member of '$($exclusionGroup.displayName)'. No action taken."
        }
        else {
            "## Adding device '$($targetDevice.displayName)' to exclusion group '$($exclusionGroup.displayName)'"
            try {
                $body = @{
                    "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$($targetDevice.id)"
                }
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($exclusionGroup.id)/members/`$ref" -Method POST -Body $body -ErrorAction Stop | Out-Null
                "## Device successfully added to exclusion group."
            }
            catch {
                "## Error Message: $($_.Exception.Message)"
                "## Please see 'All logs' for more details."
                "## Execution stopped."
                throw "Adding device $($targetDevice.id) to exclusion group '$($exclusionGroup.displayName)' failed!"
            }
        }
    }
    else {
        "## Skipping exclusion group operations."
    }

    #endregion Exclusion Group Operations

    # Destructive steps: Intune first, then Autopilot, then Entra ID. Each failure stops the run, so the
    # remaining steps are skipped and the Entra ID object stays in place for a rerun.

    #region Intune Operations
    ##############################

    # The preflight guarantees exactly one Intune record ($mgdDevice) when a wipe or deletion is requested.
    if ($mgdDevice) {
        if ($wipeDevice) {
            "## Wiping DeviceId $DeviceID (Intune ID: $($mgdDevice.id))"
            $body = @{
                "keepEnrollmentData" = "false"
                "keepUserData"       = "false"
            }
            if ($mgdDevice.operatingSystem -eq "macOS") {
                "## MacOS device detected."
                $body["macOsUnlockCode"] = $macOsRecoveryCode
                $body["obliterationBehavior"] = $macOsObliterationBehavior
            }
            if ($mgdDevice.operatingSystem -eq "Windows") {
                "## Windows device detected."
                $body["useProtectedWipe"] = $useProtectedWipe
            }
            try {
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/beta/deviceManagement/managedDevices/$($mgdDevice.id)/wipe" -Method POST -Body $body -ErrorAction Stop | Out-Null
            }
            catch {
                "## Error Message: $($_.Exception.Message)"
                "## Please see 'All logs' for more details."
                "## Execution stopped."
                throw "Wiping DeviceID $DeviceID (Intune ID: $($mgdDevice.id)) failed!"
            }
            # Intune only queues the wipe; whether it works is known after the device ran it
            "## The device runs the wipe at its next contact with Intune. Intune shows the result in the device's action status (pending, done or failed)."
            if ($removeAADDevice -or $disableAADDevice) {
                "## The Entra ID device is changed in this run, before the wipe has run on the device, so a wipe that fails there is only shown in Intune."
            }
        }
        elseif ($removeIntuneDevice) {
            "## Deleting DeviceId $DeviceID (Intune ID: $($mgdDevice.id)) from Intune"
            try {
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$($mgdDevice.id)" -Method DELETE -ErrorAction Stop | Out-Null
            }
            catch {
                "## Error Message: $($_.Exception.Message)"
                "## Please see 'All logs' for more details."
                "## Execution stopped."
                throw "Deleting Intune ID: $($mgdDevice.id) from Intune failed!"
            }
        }
        else {
            "## Skipping Intune operations."
        }
    }
    else {
        "## Skipping Intune operations."
    }

    #endregion Intune Operations

    #region Autopilot Operations
    ##############################

    if ($removeAutopilotDevice) {
        if ($apDevice) {
            "## Deleting DeviceId $DeviceID (Autopilot ID: $($apDevice.id)) from Autopilot"
            try {
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities/$($apDevice.id)" -Method DELETE -ErrorAction Stop | Out-Null
            }
            catch {
                "## Error Message: $($_.Exception.Message)"
                "## Please see 'All logs' for more details."
                "## Execution stopped."
                throw "Deleting Autopilot ID: $($apDevice.id) from Autopilot failed!"
            }
        }
        else {
            "## Device not found in AutoPilot database. Skipping."
        }
    }
    else {
        "## Skipping AutoPilot operations."
    }

    #endregion Autopilot Operations

    #region AzureAD Object Operations
    ##############################

    if ($disableAADDevice) {
        # Currentls MS Graph only allows to update windows devices when used "as App" (vs "delegated").
        if ($targetDevice.operatingSystem -eq "Windows") {
            "## Disabling $($targetDevice.displayName) (Object ID $($targetDevice.id)) in Entra ID"
            try {
                $body = @{
                    "accountEnabled" = $false
                }
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/devices/$($targetDevice.id)" -Method PATCH -Body $body -ErrorAction Stop | Out-Null
            }
            catch {
                "## Error Message: $($_.Exception.Message)"
                "## Please see 'All logs' for more details."
                "## Execution stopped."
                throw "Disabling Object ID $($targetDevice.id) in Entra ID failed!"
            }
        }
        else {
            "## Disabling non-windows devices in Entra ID is currently not supported. Skipping."
        }
    }

    if ($removeAADDevice) {
        "## Deleting $($targetDevice.displayName) (Object ID $($targetDevice.id)) from Entra ID"
        try {
            Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/devices/$($targetDevice.id)" -Method DELETE -ErrorAction Stop | Out-Null
        }
        catch {
            "## Error Message: $($_.Exception.Message)"
            "## Please see 'All logs' for more details."
            "## Execution stopped."
            throw "Deleting Object ID $($targetDevice.id) from Entra ID failed!"

        }
    }

    if ((-not $disableAADDevice) -and (-not $removeAADDevice)) {
        "## Skipping Entra ID object operations."
    }

    #endregion AzureAD Object Operations

#endregion Main Part

############################################################
#region     Cleanup
#
############################################################

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

""
"## Device $($targetDevice.displayName) with DeviceId $DeviceId successfully removed/outphased."

#endregion Cleanup