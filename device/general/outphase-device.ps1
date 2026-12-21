<#
    .SYNOPSIS
    Wipe this Windows device and clean up Intune, Autopilot and Entra ID

    .DESCRIPTION
    Takes this Windows device out of service. You choose whether the device is wiped or only deleted from Intune, and whether it leaves the Autopilot database. Its Entra ID object can be deleted, disabled or kept. Optionally the device is tagged in Microsoft Defender for Endpoint so rules that use the tag can exclude it from automated remediation. A wipe removes all user and enrollment data from the device and cannot be undone.

    .PARAMETER DeviceId
    Entra ID device ID of the device the runbook acts on. Set by the portal from the selected device.

    .PARAMETER intuneAction
    Completely wipe erases all user and enrollment data on the device. Delete from Intune only removes the device record, for devices that are already wiped or destroyed. Do not wipe or remove leaves Intune untouched.

    .PARAMETER aadAction
    Delete removes the device object from Entra ID, Disable keeps it but blocks sign-ins from the device, and Keep leaves Entra ID untouched.

    .PARAMETER wipeDevice
    Legacy switch kept for compatibility. The choice under "Intune action" decides whether the device is wiped.

    .PARAMETER removeIntuneDevice
    Legacy switch kept for compatibility. The choice under "Intune action" decides whether the Intune record is deleted.

    .PARAMETER removeAutopilotDevice
    Removing the device from the Autopilot database lets it leave the tenant and be registered elsewhere. Keeping it allows a later redeployment in this tenant.

    .PARAMETER removeAADDevice
    Legacy switch kept for compatibility. The choice under "Entra ID object" decides whether the Entra ID object is deleted.

    .PARAMETER disableAADDevice
    Legacy switch kept for compatibility. The choice under "Entra ID object" decides whether the Entra ID object is disabled.

    .PARAMETER excludeFromDefender
    Tags the device in Microsoft Defender for Endpoint with the exclusion tag so rules that use the tag can exclude it from automated remediation. Skip leaves Defender untouched.

    .PARAMETER defenderExclusionTag
    Tag name written to the device in Defender for Endpoint, for use in your exclusion rules.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "DeviceId": {
                "Hide": true
            },
            "intuneAction": {
                "DisplayName": "Intune action",
                "Select": {
                    "Options": [
                        {
                            "Display": "Completely wipe device (not keeping user or enrollment data)",
                            "Value": 2
                        },
                        {
                            "Display": "Delete device from Intune (only if device is already wiped or destroyed)",
                            "Value": 1
                        },
                        {
                            "Display": "Do not wipe or remove device from Intune",
                            "Value": 0
                        }
                    ],
                    "ShowValue": false
                }
            },
            "wipeDevice": {
                "Hide": true
            },
            "removeIntuneDevice": {
                "Hide": true
            },
            "removeAutopilotDevice": {
                "DisplayName": "Delete device from Autopilot database?",
                "SelectSimple": {
                    "Remove from Autopilot (the device can leave the tenant)": true,
                    "Keep the device in Autopilot": false
                }
            },
            "aadAction": {
                "DisplayName": "Entra ID object",
                "Select": {
                    "Options": [
                        {
                            "Display": "Delete device in Entra ID",
                            "Value": 2
                        },
                        {
                            "Display": "Disable device in Entra ID",
                            "Value": 1
                        },
                        {
                            "Display": "Keep the Entra ID device",
                            "Value": 0
                        }
                    ],
                    "ShowValue": false
                }
            },
            "removeAADDevice": {
                "Hide": true
            },
            "disableAADDevice": {
                "Hide": true
            },
            "excludeFromDefender": {
                "DisplayName": "Tag as excluded in Defender for Endpoint?",
                "SelectSimple": {
                    "Tag device as excluded in Defender for Endpoint": true,
                    "Skip Defender operations": false
                }
            },
            "defenderExclusionTag": {
                "DisplayName": "Defender exclusion tag",
                "Default": "ExcludeFromRemediation"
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
    [int] $intuneAction = 2,
    [int] $aadAction = 2,
    [bool] $wipeDevice = $true,
    [bool] $removeIntuneDevice = $false,
    [bool] $removeAutopilotDevice = $true,
    [bool] $removeAADDevice = $true,
    [bool] $disableAADDevice = $false,
    [bool] $excludeFromDefender = $false,
    [string] $defenderExclusionTag = "ExcludeFromRemediation",
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

############################################################
#region RJ Log Part
#
############################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.1.0"
Write-RjRbLog -Message "Version: $Version" -Verbose
Write-RjRbLog -Message "Submitted parameters:" -Verbose
Write-RjRbLog -Message "DeviceId: $DeviceId" -Verbose
Write-RjRbLog -Message "intuneAction: $intuneAction" -Verbose
Write-RjRbLog -Message "aadAction: $aadAction" -Verbose
Write-RjRbLog -Message "removeAutopilotDevice: $removeAutopilotDevice" -Verbose
Write-RjRbLog -Message "excludeFromDefender: $excludeFromDefender" -Verbose
Write-RjRbLog -Message "defenderExclusionTag: $defenderExclusionTag" -Verbose

#endregion RJ Log Part

############################################################
#region Parameter Validation
#
############################################################

# Only modify parameters if "actions" are set to non-default values
switch ($intuneAction) {
    1 {
        $wipeDevice = $false
        $removeIntuneDevice = $true
    }
    0 {
        $wipeDevice = $false
        $removeIntuneDevice = $false
    }
}
switch ($aadAction) {
    1 {
        $removeAADDevice = $false
        $disableAADDevice = $true
    }
    0 {
        $removeAADDevice = $false
        $disableAADDevice = $false
    }
}

#endregion Parameter Validation

############################################################
#region Function Definitions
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

#endregion Function Definitions

############################################################
#region Connect Part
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

if ($excludeFromDefender) {
    Connect-RjRbDefenderATP
}

#endregion Connect Part

############################################################
#region StatusQuo & Preflight-Check Part
#
############################################################

# Search for device in Entra ID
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
    throw ("DeviceId $DeviceId not found in EntraID.")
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

"## Outphasing device '$($targetDevice.displayName)' (DeviceId '$DeviceId')"
if ($owner) {
    "## Device owner: '$($owner.UserPrincipalName)'"
}

# Find device in Defender for Endpoint
# Several Defender records can exist for one device; the one seen last is the current one.
# A failed lookup stops the run: an empty result means "not found", an error does not.
$atpDevice = $null
if ($excludeFromDefender) {
    try {
        $atpDeviceCandidates = @(Invoke-RjRbRestMethodDefenderATP -Resource "/machines" -OdFilter "aadDeviceId eq $DeviceId" -ErrorAction Stop | Where-Object { $null -ne $_ })
    }
    catch {
        "## Error Message: $($_.Exception.Message)"
        "## Please see 'All logs' for more details."
        "## Execution stopped before any change."
        throw "Looking up DeviceId $DeviceId in Defender for Endpoint failed. The exclusion tag cannot be added; nothing was changed."
    }
    if ($atpDeviceCandidates.Count -gt 0) {
        $atpDevice = $atpDeviceCandidates | Sort-Object { if ($_.lastSeen) { [datetime]$_.lastSeen } else { [datetime]::MinValue } } -Descending | Select-Object -First 1
        "## Device found in Defender for Endpoint: '$($atpDevice.computerDnsName)' (MDE ID: $($atpDevice.id))"
    }
    else {
        "## Device not found in Defender for Endpoint. Defender exclusion tag will be skipped."
    }
}
else {
    "## Defender operations are disabled. Skipping."
}

# Find device in Intune and Autopilot
# All records are resolved before the first change. The Entra ID object is changed last, so a failed or
# impossible wipe never leaves the device without the Entra ID object a rerun needs.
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
        "## Execution stopped before any change. To only clean up the remaining records, run the runbook again with 'Do not wipe or remove device from Intune'."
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

#endregion StatusQuo & Preflight-Check Part

############################################################
#region Main Part
#
############################################################

    #region Defender for Endpoint - Exclusion Tag
    ##############################

    if ($atpDevice) {
        "## Adding exclusion tag '$defenderExclusionTag' to device in Defender for Endpoint"
        $tagBody = @{
            Value  = $defenderExclusionTag
            Action = "Add"
        }
        try {
            Invoke-RjRbRestMethodDefenderATP -Method Post -Resource "/machines/$($atpDevice.id)/tags" -Body $tagBody | Out-Null
            "## Successfully added tag '$defenderExclusionTag' to device '$($atpDevice.computerDnsName)' in Defender for Endpoint"
            "## Note: The tag is applied to the device, but it only shows up in the Defender portal's 'Tags' filter once it has been"
            "##       created once via the portal (Device > Manage tags > 'Create new tag'). The tag is effective for automation/"
            "##       remediation rules regardless of this. See https://learn.microsoft.com/defender-endpoint/machine-tags#create-tags"
        }
        catch {
            "## Error Message: $($_.Exception.Message)"
            "## Please see 'All logs' for more details."
            "## Execution stopped."
            throw "Adding Defender exclusion tag to device '$($atpDevice.computerDnsName)' (MDE ID: $($atpDevice.id)) failed!"
        }
    }

    #endregion Defender for Endpoint - Exclusion Tag

    # Destructive steps: Intune first, then Autopilot, then Entra ID. Each failure stops the run, so the
    # remaining steps are skipped and the Entra ID object stays in place for a rerun.

    #region Intune Operations
    ##############################

    # The preflight guarantees exactly one Intune record ($mgdDevice) when a wipe or deletion is requested.
    if ($mgdDevice) {
        if ($wipeDevice) {
            "## Wiping DeviceId $DeviceID (Intune ID: $($mgdDevice.id))"
            $body = @{
                "keepEnrollmentData" = $false
                "keepUserData"       = $false
            }
            try {
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$($mgdDevice.id)/wipe" -Method POST -Body $body -ErrorAction Stop | Out-Null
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

    #region AutoPilot Operations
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

    #endregion AutoPilot Operations

    #region Entra ID Operations
    ##############################

    if ($disableAADDevice) {
        # Currently MS Graph only allows to update windows devices when used "as App" (vs "delegated").
        if ($targetDevice.operatingSystem -eq "Windows") {
            "## Disabling $($targetDevice.displayName) (Object ID $($targetDevice.id)) in EntraID"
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
                throw "Disabling Object ID $($targetDevice.id) in EntraID failed!"
            }
        }
        else {
            "## Disabling non-windows devices in EntraID is currently not supported. Skipping."
        }
    }

    if ($removeAADDevice) {
        "## Deleting $($targetDevice.displayName) (Object ID $($targetDevice.id)) from EntraID"
        try {
            Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/devices/$($targetDevice.id)" -Method DELETE -ErrorAction Stop | Out-Null
        }
        catch {
            "## Error Message: $($_.Exception.Message)"
            "## Please see 'All logs' for more details."
            "## Execution stopped."
            throw "Deleting Object ID $($targetDevice.id) from EntraID failed!"
        }
    }

    if ((-not $disableAADDevice) -and (-not $removeAADDevice)) {
        "## Skipping EntraID object operations."
    }

    #endregion Entra ID Operations

#endregion Main Part

############################################################
#region Cleanup
#
############################################################

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

""
"## Device $($targetDevice.displayName) with DeviceId $DeviceId successfully removed/outphased."

#endregion Cleanup
