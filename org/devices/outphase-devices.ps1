<#
    .SYNOPSIS
    Wipe and clean up several devices at once

    .DESCRIPTION
    Takes several devices out of service in one go, given as a list of device IDs or serial numbers. You choose whether the devices are wiped or only deleted from Intune, and whether their Autopilot registration is removed. Their Entra ID objects can be deleted, disabled or kept. Optionally the devices are tagged in Microsoft Defender for Endpoint so rules that use the tag can exclude them from automated remediation. A wipe removes all data and cannot be undone.

    .PARAMETER DeviceListChoice
    Whether the list holds Entra ID device IDs or serial numbers.

    .PARAMETER DeviceList
    Device IDs or serial numbers, separated by commas.

    .PARAMETER intuneAction
    Completely wipe erases all user and enrollment data on the devices. Delete from Intune only removes the device records, for devices that are already wiped or destroyed. Do not wipe or remove leaves Intune untouched.

    .PARAMETER aadAction
    Delete removes the device objects from Entra ID, Disable keeps them but blocks sign-ins from the devices, and Keep leaves Entra ID untouched.

    .PARAMETER wipeDevice
    Legacy switch kept for compatibility. The choice under "Intune action" decides whether the devices are wiped.

    .PARAMETER removeIntuneDevice
    Legacy switch kept for compatibility. The choice under "Intune action" decides whether the Intune records are deleted.

    .PARAMETER removeAutopilotDevice
    Removing the devices from the Autopilot database lets them leave the tenant and be registered elsewhere. Keeping them allows a later redeployment in this tenant.

    .PARAMETER removeAADDevice
    Legacy switch kept for compatibility. The choice under "Entra ID object" decides whether the Entra ID objects are deleted.

    .PARAMETER disableAADDevice
    Legacy switch kept for compatibility. The choice under "Entra ID object" decides whether the Entra ID objects are disabled.

    .PARAMETER excludeFromDefender
    Tags the devices in Microsoft Defender for Endpoint with the exclusion tag so rules that use the tag can exclude them from automated remediation. Skip leaves Defender untouched.

    .PARAMETER defenderExclusionTag
    Tag name written to the devices in Defender for Endpoint, for use in your exclusion rules.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "DeviceListChoice": {
                "DisplayName": "List contains",
                "Select": {
                    "Options": [
                        {
                            "Display": "Device IDs",
                            "Value": 0
                        },
                        {
                            "Display": "Serial numbers",
                            "Value": 1
                        }
                    ]
                }
            },
            "DeviceList": {
                "DisplayName": "Device list"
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
                            "Display": "Delete device from Intune",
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
                "DisplayName": "Delete from Autopilot database?",
                "SelectSimple": {
                    "Remove the device from Autopilot": true,
                    "Keep device": false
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
                    "Tag devices as excluded in Defender for Endpoint": true,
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

# Suppress false positive from PSScriptAnalyzer - variable is assigned inside ForEach-Object but used in a later if-condition
[Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSUseDeclaredVarsMoreThanAssignments", "FoundDeviceSerialNotInIntune")]
param (
    [Parameter(Mandatory = $true)]
    [int] $DeviceListChoice = 0,
    [Parameter(Mandatory = $true)]
    [string] $DeviceList,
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

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.3.0"
Write-RjRbLog -Message "Version: $Version" -Verbose
Write-RjRbLog -Message "excludeFromDefender: $excludeFromDefender" -Verbose
Write-RjRbLog -Message "defenderExclusionTag: $defenderExclusionTag" -Verbose

# only modify parameters, if "actions" are set to non-default values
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

function Write-OutphaseFailure {
    <#
        .SYNOPSIS
        Writes a failed lookup or step to the output and, with an error record, to the error stream.
    #>
    param(
        [string]$Message,
        [System.Management.Automation.ErrorRecord]$ErrorRecord
    )

    if ($ErrorRecord) {
        "## Error Message: $($ErrorRecord.Exception.Message)"
        "## Please see 'All logs' for more details."
        Write-Error "$Message $($ErrorRecord.Exception.Message)" -ErrorAction Continue
    }
    "## Warning Message: $Message"
}

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph with the managed identity: $($_.Exception.Message)" -ErrorAction Continue
    throw
}
$PSDefaultParameterValues['Invoke-MgGraphRequest:OutputType'] = 'PSObject'
if ($excludeFromDefender) {
    Connect-RjRbDefenderATP
    "## Note: Defender exclusion tags are applied to the devices, but a tag only shows up in the Defender portal's 'Tags' filter"
    "##       once it has been created once via the portal (Device > Manage tags > 'Create new tag'). The tag is effective for"
    "##       automation/remediation rules regardless of this. See https://learn.microsoft.com/defender-endpoint/machine-tags#create-tags"
    ""
}

$DeviceIds = @()
$FoundDeviceSerialNotInIntune = $false
$DeviceSerialNotInIntune = @()
# Intune device found for a serial number, by DeviceId, so a missing Entra ID object is reported as a failure
$DeviceSerialSource = @{}
$seenEntries = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$outphasedDevices = [System.Collections.Generic.List[string]]::new()
$autopilotDeletedBySerial = [System.Collections.Generic.List[string]]::new()
$notFoundEntries = [System.Collections.Generic.List[string]]::new()
$failedEntries = [System.Collections.Generic.List[string]]::new()
$wipesSent = 0
if ($DeviceListChoice -eq 1) {
    $DeviceList.Split(",") | ForEach-Object {
        $DeviceSerial = $_.Trim()
        if ($DeviceSerial -and $seenEntries.Add($DeviceSerial)) {
            "## Searching Serialnumber '$DeviceSerial' ..."
            $serialFilter = [uri]::EscapeDataString("serialNumber eq '$($DeviceSerial -replace "'", "''")'")
            try {
                $targetDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?`$filter=$serialFilter")
            }
            catch {
                Write-OutphaseFailure -Message "Searching Serialnumber '$DeviceSerial' in Intune failed! The serial number is skipped." -ErrorRecord $_
                $failedEntries.Add("Serialnumber '$DeviceSerial': Intune lookup failed")
                return
            }
            if ($targetDevices.Count -eq 0) {
                "## Warning Message: Serialnumber '$DeviceSerial' not found in Intune."
                $FoundDeviceSerialNotInIntune = $true
                $DeviceSerialNotInIntune += $DeviceSerial
                if (-not $removeAutopilotDevice) {
                    $notFoundEntries.Add("Serialnumber '$DeviceSerial'")
                }
            }
            elseif ($targetDevices.Count -gt 1) {
                Write-OutphaseFailure -Message "Serialnumber '$DeviceSerial' matches $($targetDevices.Count) devices in Intune. The serial number is skipped:"
                foreach ($candidate in $targetDevices) {
                    "##   - '$($candidate.deviceName)' (Intune ID: $($candidate.id), DeviceId $($candidate.azureADDeviceId), last sync: $($candidate.lastSyncDateTime))"
                }
                $failedEntries.Add("Serialnumber '$DeviceSerial': several Intune devices")
            }
            else {
                $targetDevice = $targetDevices[0]
                $targetDeviceId = "$($targetDevice.azureADDeviceId)".Trim()
                if ((-not $targetDeviceId) -or ($targetDeviceId -eq '00000000-0000-0000-0000-000000000000')) {
                    Write-OutphaseFailure -Message "Device '$($targetDevice.deviceName)' (Serialnumber '$DeviceSerial') has no Entra ID device ID in Intune. The device is not processed."
                    $failedEntries.Add("Serialnumber '$DeviceSerial': no Entra ID device ID in Intune")
                }
                elseif ($DeviceSerialSource.ContainsKey($targetDeviceId)) {
                    Write-OutphaseFailure -Message "Device '$($targetDevice.deviceName)' (Serialnumber '$DeviceSerial') has the same DeviceId $targetDeviceId as device $($DeviceSerialSource[$targetDeviceId]). The serial number is skipped."
                    $failedEntries.Add("Serialnumber '$DeviceSerial': DeviceId $targetDeviceId already in the list")
                }
                else {
                    "## Found device '$($targetDevice.deviceName)' (Serialnumber '$DeviceSerial') with DeviceId $targetDeviceId"
                    $DeviceIds += $targetDeviceId
                    $DeviceSerialSource[$targetDeviceId] = "'$($targetDevice.deviceName)' (Serialnumber '$DeviceSerial')"
                }
            }
        }
    }
    $DeviceList = @()
    $DeviceList = $DeviceIds -join ","
}

$processedDeviceIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$DeviceList.Split(",") | ForEach-Object {
    $DeviceId = $_.Trim()
    if ($DeviceId -and $processedDeviceIds.Add($DeviceId)) {
        "## Searching DeviceId '$DeviceID' ..."
        $escapedDeviceId = $DeviceId -replace "'", "''"

        # Resolve every record of the device before anything is changed; a failed or ambiguous lookup skips the device
        $deviceFilter = [uri]::EscapeDataString("deviceId eq '$escapedDeviceId'")
        try {
            $targetDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/devices?`$filter=$deviceFilter")
        }
        catch {
            Write-OutphaseFailure -Message "Searching DeviceId '$DeviceId' in Entra ID failed! The device is skipped." -ErrorRecord $_
            $failedEntries.Add("DeviceId '$DeviceId': Entra ID lookup failed")
            return
        }
        if ($targetDevices.Count -eq 0) {
            if ($DeviceSerialSource.ContainsKey($DeviceId)) {
                Write-OutphaseFailure -Message "Device $($DeviceSerialSource[$DeviceId]) is in Intune, but its DeviceId '$DeviceId' was not found in Entra ID. The device is not processed."
                $failedEntries.Add("Device $($DeviceSerialSource[$DeviceId]): not found in Entra ID")
            }
            else {
                "## Warning Message: DeviceId '$DeviceId' not found in Entra ID."
                $notFoundEntries.Add("DeviceId '$DeviceId'")
            }
            return
        }
        if ($targetDevices.Count -gt 1) {
            Write-OutphaseFailure -Message "DeviceId '$DeviceId' matches $($targetDevices.Count) devices in Entra ID. The device is skipped:"
            foreach ($candidate in $targetDevices) {
                "##   - '$($candidate.displayName)' (Object ID $($candidate.id))"
            }
            $failedEntries.Add("DeviceId '$DeviceId': several Entra ID devices")
            return
        }
        $targetDevice = $targetDevices[0]
        $deviceLabel = "'$($targetDevice.displayName)' (DeviceId '$DeviceId')"

        try {
            $owner = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/devices/$($targetDevice.id)/registeredOwners")
        }
        catch {
            Write-OutphaseFailure -Message "Reading the owner of device $deviceLabel failed! The device is skipped." -ErrorRecord $_
            $failedEntries.Add("Device $($deviceLabel): owner lookup failed")
            return
        }

        "## Outphasing device '$($targetDevice.displayName)' (DeviceId '$DeviceId')"
        if ($owner) {
            "## Device owner: '$($owner.UserPrincipalName)'"
        }

        $mgdDevice = $null
        if ($wipeDevice -or $removeIntuneDevice) {
            $intuneFilter = [uri]::EscapeDataString("azureADDeviceId eq '$escapedDeviceId'")
            try {
                $mgdDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?`$filter=$intuneFilter")
            }
            catch {
                Write-OutphaseFailure -Message "Searching device $deviceLabel in Intune failed! The device is skipped." -ErrorRecord $_
                $failedEntries.Add("Device $($deviceLabel): Intune lookup failed")
                return
            }
            if ($mgdDevices.Count -gt 1) {
                Write-OutphaseFailure -Message "Device $deviceLabel has $($mgdDevices.Count) records in Intune. The device is skipped:"
                foreach ($candidate in $mgdDevices) {
                    "##   - '$($candidate.deviceName)' (Intune ID: $($candidate.id), Serialnumber '$($candidate.serialNumber)', last sync: $($candidate.lastSyncDateTime))"
                }
                $failedEntries.Add("Device $($deviceLabel): several Intune devices")
                return
            }
            $mgdDevice = $mgdDevices | Select-Object -First 1
        }

        $apDevice = $null
        if ($removeAutopilotDevice) {
            $autopilotFilter = [uri]::EscapeDataString("azureActiveDirectoryDeviceId eq '$escapedDeviceId'")
            try {
                $apDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities?`$filter=$autopilotFilter" | Where-Object { $_.azureActiveDirectoryDeviceId -ieq $DeviceId })
            }
            catch {
                Write-OutphaseFailure -Message "Searching device $deviceLabel in the AutoPilot database failed! The device is skipped." -ErrorRecord $_
                $failedEntries.Add("Device $($deviceLabel): Autopilot lookup failed")
                return
            }
            if ($apDevices.Count -gt 1) {
                Write-OutphaseFailure -Message "Device $deviceLabel has $($apDevices.Count) records in the AutoPilot database. The device is skipped:"
                foreach ($candidate in $apDevices) {
                    "##   - Autopilot ID: $($candidate.id), Serialnumber '$($candidate.serialNumber)'"
                }
                $failedEntries.Add("Device $($deviceLabel): several Autopilot devices")
                return
            }
            $apDevice = $apDevices | Select-Object -First 1
        }

        $atpDevice = $null
        if ($excludeFromDefender) {
            # Find device in Defender for Endpoint; of several candidates the one seen last is used
            try {
                $atpDevice = @(Invoke-RjRbRestMethodDefenderATP -Resource "/machines" -OdFilter "aadDeviceId eq $DeviceId" -ErrorAction Stop) |
                    Where-Object { $_ } |
                    Sort-Object -Property { $_.lastSeen -as [datetime] } -Descending |
                    Select-Object -First 1
            }
            catch {
                Write-OutphaseFailure -Message "Searching device $deviceLabel in Defender for Endpoint failed! The device is skipped." -ErrorRecord $_
                $failedEntries.Add("Device $($deviceLabel): Defender for Endpoint lookup failed")
                return
            }
        }

        # Change the device in this order: Defender tag, Intune, Autopilot, Entra ID last; a failed step skips the remaining ones
        $deviceFailed = $false

        if ($excludeFromDefender) {
            if ($atpDevice) {
                "## Device found in Defender for Endpoint: '$($atpDevice.computerDnsName)' (MDE ID: $($atpDevice.id))"
                "## Adding exclusion tag '$defenderExclusionTag' to device in Defender for Endpoint"
                $tagBody = @{
                    Value  = $defenderExclusionTag
                    Action = "Add"
                }
                try {
                    Invoke-RjRbRestMethodDefenderATP -Method Post -Resource "/machines/$($atpDevice.id)/tags" -Body $tagBody -ErrorAction Stop | Out-Null
                    "## Successfully added tag '$defenderExclusionTag' to device '$($atpDevice.computerDnsName)' in Defender for Endpoint"
                }
                catch {
                    Write-OutphaseFailure -Message "Adding Defender exclusion tag to device '$($atpDevice.computerDnsName)' (MDE ID: $($atpDevice.id)) failed!" -ErrorRecord $_
                    $deviceFailed = $true
                }
            }
            else {
                "## Device not found in Defender for Endpoint. Defender exclusion tag will be skipped."
            }
        }

        if (-not $deviceFailed) {
            if (-not ($wipeDevice -or $removeIntuneDevice)) {
                "## Skipping Intune operations."
            }
            elseif (-not $mgdDevice) {
                "## Device not found in Intune. Skipping."
            }
            elseif ($wipeDevice) {
                "## Wiping DeviceId $DeviceID (Intune ID: $($mgdDevice.id))"
                $body = @{
                    "keepEnrollmentData" = $false
                    "keepUserData"       = $false
                }
                try {
                    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$($mgdDevice.id)/wipe" -Method POST -Body ($body | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop | Out-Null
                    $wipesSent++
                }
                catch {
                    Write-OutphaseFailure -Message "Wiping DeviceID $DeviceID (Intune ID: $($mgdDevice.id)) failed!" -ErrorRecord $_
                    $deviceFailed = $true
                }
            }
            else {
                "## Deleting DeviceId $DeviceID (Intune ID: $($mgdDevice.id)) from Intune"
                try {
                    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$($mgdDevice.id)" -Method DELETE -ErrorAction Stop | Out-Null
                }
                catch {
                    Write-OutphaseFailure -Message "Deleting Intune ID: $($mgdDevice.id) from Intune failed!" -ErrorRecord $_
                    $deviceFailed = $true
                }
            }
        }

        if (-not $deviceFailed) {
            if (-not $removeAutopilotDevice) {
                "## Skipping AutoPilot operations."
            }
            elseif (-not $apDevice) {
                "## Device not found in AutoPilot database. Skipping."
            }
            else {
                "## Deleting DeviceId $DeviceID (Autopilot ID: $($apDevice.id)) from Autopilot"
                try {
                    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities/$($apDevice.id)" -Method DELETE -ErrorAction Stop | Out-Null
                }
                catch {
                    Write-OutphaseFailure -Message "Deleting Autopilot ID: $($apDevice.id) from Autopilot failed!" -ErrorRecord $_
                    $deviceFailed = $true
                }
            }
        }

        if (-not $deviceFailed) {
            if ($disableAADDevice) {
                # Currentls MS Graph only allows to update windows devices when used "as App" (vs "delegated").
                if ($targetDevice.operatingSystem -eq "Windows") {
                    "## Disabling $($targetDevice.displayName) (Object ID $($targetDevice.id)) in Entra ID"
                    try {
                        $body = @{
                            "accountEnabled" = $false
                        }
                        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/devices/$($targetDevice.id)" -Method PATCH -Body ($body | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop | Out-Null
                    }
                    catch {
                        Write-OutphaseFailure -Message "Disabling Object ID $($targetDevice.id) in Entra ID failed!" -ErrorRecord $_
                        $deviceFailed = $true
                    }
                }
                else {
                    "## Disabling non-windows devices in Entra ID is currently not supported. Skipping."
                }
            }

            if ($removeAADDevice -and (-not $deviceFailed)) {
                "## Deleting $($targetDevice.displayName) (Object ID $($targetDevice.id)) from Entra ID"
                try {
                    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/devices/$($targetDevice.id)" -Method DELETE -ErrorAction Stop | Out-Null
                }
                catch {
                    Write-OutphaseFailure -Message "Deleting Object ID $($targetDevice.id) from Entra ID failed!" -ErrorRecord $_
                    $deviceFailed = $true
                }
            }

            if ((-not $disableAADDevice) -and (-not $removeAADDevice)) {
                "## Skipping Entra ID object operations."
            }
        }

        ""
        if ($deviceFailed) {
            "## Device $($targetDevice.displayName) with DeviceId $DeviceId was NOT completely outphased. The steps after the failed one were skipped."
            $failedEntries.Add("Device $($deviceLabel): a step failed")
        }
        else {
            "## Device $($targetDevice.displayName) with DeviceId $DeviceId successfully removed/outphased."
            $outphasedDevices.Add("Device $deviceLabel")
        }
        ""
    }
}

# If "Remove the device from AutoPilot" and a serialnumber was not found in Intune, search for it in AutoPilot database and remove it from there
if ($removeAutopilotDevice -and $FoundDeviceSerialNotInIntune) {
    foreach ($DeviceSerial in $DeviceSerialNotInIntune) {
        ""
        "## Searching Serialnumber '$DeviceSerial' in AutoPilot database ..."
        # contains() is a substring search: only a device whose serial number matches exactly (ignoring case) is deleted
        $serialFilter = [uri]::EscapeDataString("contains(serialNumber,'$($DeviceSerial -replace "'", "''")')")
        try {
            $apDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities?`$filter=$serialFilter" | Where-Object { $_.serialNumber -ieq $DeviceSerial })
        }
        catch {
            Write-OutphaseFailure -Message "Searching Serialnumber '$DeviceSerial' in AutoPilot database failed!" -ErrorRecord $_
            $failedEntries.Add("Serialnumber '$DeviceSerial': Autopilot lookup failed")
            continue
        }
        if ($apDevices.Count -eq 1) {
            $apDevice = $apDevices[0]
            "## Deleting Serialnumber '$($apDevice.serialNumber)' (Autopilot ID: $($apDevice.id)) from Autopilot"
            try {
                Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities/$($apDevice.id)" -Method DELETE -ErrorAction Stop | Out-Null
                $autopilotDeletedBySerial.Add("Serialnumber '$($apDevice.serialNumber)'")
            }
            catch {
                Write-OutphaseFailure -Message "Deleting Autopilot ID: $($apDevice.id) from Autopilot failed!" -ErrorRecord $_
                $failedEntries.Add("Serialnumber '$DeviceSerial': Autopilot deletion failed")
            }
        }
        elseif ($apDevices.Count -gt 1) {
            Write-OutphaseFailure -Message "Serialnumber '$DeviceSerial' matches $($apDevices.Count) devices in AutoPilot database. None of them is deleted:"
            foreach ($candidate in $apDevices) {
                "##   - Autopilot ID: $($candidate.id), Serialnumber '$($candidate.serialNumber)'"
            }
            $failedEntries.Add("Serialnumber '$DeviceSerial': several Autopilot devices")
        }
        else {
            "## Serialnumber '$DeviceSerial' not found in AutoPilot database. Skipping."
            $notFoundEntries.Add("Serialnumber '$DeviceSerial'")
        }
    }
}

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

""
"## Summary"
"## Devices outphased: $($outphasedDevices.Count)"
if ($DeviceListChoice -eq 1 -and $removeAutopilotDevice) {
    "## Autopilot registrations deleted for serial numbers not in Intune: $($autopilotDeletedBySerial.Count)"
}
"## Not found: $($notFoundEntries.Count)"
"## Failed or skipped: $($failedEntries.Count)"
foreach ($failedEntry in $failedEntries) {
    "##   - $failedEntry"
}
if ($wipesSent -gt 0) {
    # Intune only queues the wipes; whether they work is known after the devices ran them
    "## Wipes sent: $wipesSent. Each device runs its wipe at its next contact with Intune; Intune shows the result in the device's action status (pending, done or failed)."
    if ($removeAADDevice -or $disableAADDevice) {
        "## The Entra ID devices were changed in this run, before the wipes ran, so a wipe that fails on a device is only shown in Intune."
    }
}
if ($failedEntries.Count -gt 0) {
    throw "Outphasing failed or was skipped for $($failedEntries.Count) device(s) or serial number(s): $($failedEntries -join '; ')"
}