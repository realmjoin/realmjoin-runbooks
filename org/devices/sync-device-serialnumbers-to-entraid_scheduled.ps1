<#
    .SYNOPSIS
    Copy Intune serial numbers into an Entra ID extension attribute

    .DESCRIPTION
    Writes the serial number of each Intune managed device into one of the extension attributes of its Entra ID device object. That makes the serial number usable in dynamic groups and filters. By default only devices with a missing or different value are updated. A report can be sent by email.

    .PARAMETER ExtensionAttributeNumber
    Which of the Entra ID extension attributes (1 to 15) receives the serial number.

    .PARAMETER ProcessAllDevices
    Writes the attribute on every device, not only where it is missing or differs.

    .PARAMETER MaxDevicesToProcess
    Stops after this many devices; 0 means no limit.

    .PARAMETER sendReportTo
    Address the report is sent to. Leave empty to send none.

    .PARAMETER sendReportFrom
    Sender address of the report email. Use a mailbox that exists in the tenant.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "ExtensionAttributeNumber": {
                "DisplayName": "Extension attribute number"
            },
            "ProcessAllDevices": {
                "DisplayName": "Process all devices?"
            },
            "MaxDevicesToProcess": {
                "DisplayName": "Maximum devices per run"
            },
            "sendReportTo": {
                "DisplayName": "Report recipient"
            },
            "sendReportFrom": {
                "DisplayName": "Report sender"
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
    [int] $ExtensionAttributeNumber = 1,
    [bool] $ProcessAllDevices = $false,
    [int] $MaxDevicesToProcess = 0,
    [string] $sendReportTo = "",
    [string] $sendReportFrom = "runbook@glueckkanja.com",
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

# Validate extension attribute number
if ($ExtensionAttributeNumber -lt 1 -or $ExtensionAttributeNumber -gt 15) {
    Write-Output "Error: ExtensionAttributeNumber must be between 1 and 15."
    exit 1
}

# Define the extension attribute name based on the number
$ExtensionAttributeName = "extensionAttribute$ExtensionAttributeNumber"

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.1.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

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

# Connect to Microsoft Graph
try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph: $($_.Exception.Message)" -ErrorAction Continue
    throw
}
# Return Graph responses as objects, as the device and report code below expects them
$PSDefaultParameterValues['Invoke-MgGraphRequest:OutputType'] = 'PSObject'

# Get tenant information
Write-Output "## Retrieving tenant information..."
$tenantDisplayName = "Unknown Tenant"
try {
    $organizationResponse = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/organization?`$select=displayName" -Method GET -ErrorAction Stop
    if ($organizationResponse.value -and @($organizationResponse.value).Count -gt 0) {
        $tenantDisplayName = @($organizationResponse.value)[0].displayName
        Write-Output "## Tenant: $tenantDisplayName"
    }
}
catch {
    Write-RjRbLog -Message "Failed to retrieve tenant information: $($_.Exception.Message)" -Verbose
}
Write-Output ""

# Define the properties to select from Intune devices
$intuneSelectString = "deviceName,id,serialNumber,azureADDeviceId"

# Get all managed devices from Intune
Write-Output "## Retrieving managed devices from Intune..."
$intuneDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?`$select=$intuneSelectString")

Write-Output "Found $($intuneDevices.Count) devices in Intune."
Write-Output ""

# Get all devices from Azure AD
Write-Output "## Retrieving devices from Entra ID..."
$aadDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/devices?`$select=id,deviceId,displayName,extensionAttributes")

Write-Output "Found $($aadDevices.Count) devices in Entra ID."
Write-Output ""

# Index the Entra ID devices by their device ID, which Intune stores as azureADDeviceId. Display names are not unique
# (stale duplicates, default names such as "iPhone"), so they are never used to match devices. A device ID that
# several Entra ID devices share is ambiguous; such devices are skipped.
$aadDevicesByDeviceId = @{}
$duplicateDeviceIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($entraDevice in $aadDevices) {
    if ([string]::IsNullOrWhiteSpace($entraDevice.deviceId)) {
        continue
    }
    if ($aadDevicesByDeviceId.ContainsKey($entraDevice.deviceId)) {
        [void]$duplicateDeviceIds.Add($entraDevice.deviceId)
    }
    else {
        $aadDevicesByDeviceId[$entraDevice.deviceId] = $entraDevice
    }
}

# Initialize counters and arrays for reporting
$processedCount = 0
$updatedCount = 0
$skippedCount = 0
$errorCount = 0
$noEntraDeviceIdCount = 0
$noMatchingEntraDeviceCount = 0
$ambiguousEntraDeviceCount = 0
$updatedDevices = @()
$skippedDevices = @()
$errorDevices = @()

# Process each Intune device
Write-Output "## Processing devices..."
foreach ($intuneDevice in $intuneDevices) {
    # Check if we've reached the maximum number of devices to process
    if ($MaxDevicesToProcess -gt 0 -and $processedCount -ge $MaxDevicesToProcess) {
        Write-Output "Reached maximum number of devices to process ($MaxDevicesToProcess). Stopping."
        break
    }

    $processedCount++

    # Skip devices without a serial number
    if ([string]::IsNullOrEmpty($intuneDevice.serialNumber)) {
        Write-Output "[$($processedCount)/$($intuneDevices.Count)] Device $($intuneDevice.deviceName) (ID: $($intuneDevice.id)) has no serial number. Skipping."
        $skippedDevices += [PSCustomObject]@{
            DeviceName   = $intuneDevice.deviceName
            IntuneID     = $intuneDevice.id
            AzureADID    = ""
            SerialNumber = "N/A"
            Reason       = "No serial number in Intune"
        }
        $skippedCount++
        continue
    }

    # Find the corresponding Entra ID device by its device ID (azureADDeviceId in Intune; all zeros when the device
    # is not registered in Entra ID)
    $entraDeviceId = "$($intuneDevice.azureADDeviceId)".Trim()
    if ([string]::IsNullOrEmpty($entraDeviceId) -or $entraDeviceId -eq "00000000-0000-0000-0000-000000000000") {
        Write-Output "[$($processedCount)/$($intuneDevices.Count)] Device $($intuneDevice.deviceName) (ID: $($intuneDevice.id)) has no Entra ID device ID in Intune. Skipping."
        $skippedDevices += [PSCustomObject]@{
            DeviceName   = $intuneDevice.deviceName
            IntuneID     = $intuneDevice.id
            AzureADID    = "N/A"
            SerialNumber = $intuneDevice.serialNumber
            Reason       = "No Entra ID device ID in Intune"
        }
        $skippedCount++
        $noEntraDeviceIdCount++
        continue
    }

    if ($duplicateDeviceIds.Contains($entraDeviceId)) {
        Write-Output "[$($processedCount)/$($intuneDevices.Count)] Several Entra ID devices have the device ID $entraDeviceId of $($intuneDevice.deviceName) (ID: $($intuneDevice.id)). Skipping."
        $skippedDevices += [PSCustomObject]@{
            DeviceName   = $intuneDevice.deviceName
            IntuneID     = $intuneDevice.id
            AzureADID    = "N/A"
            SerialNumber = $intuneDevice.serialNumber
            Reason       = "Several Entra ID devices with the same device ID"
        }
        $skippedCount++
        $ambiguousEntraDeviceCount++
        continue
    }

    $matchingAadDevice = $aadDevicesByDeviceId[$entraDeviceId]

    if (-not $matchingAadDevice) {
        $noMatchingEntraDeviceCount++
        Write-Output "[$($processedCount)/$($intuneDevices.Count)] No matching Entra ID device found for $($intuneDevice.deviceName) (ID: $($intuneDevice.id)). Skipping."
        $skippedDevices += [PSCustomObject]@{
            DeviceName   = $intuneDevice.deviceName
            IntuneID     = $intuneDevice.id
            AzureADID    = "N/A"
            SerialNumber = $intuneDevice.serialNumber
            Reason       = "No matching Entra ID device found"
        }
        $skippedCount++
        continue
    }

    # Get the corresponding Azure AD device
    try {
        $aadDevice = $matchingAadDevice

        # Check if the extension attribute already exists and has the correct value
        $currentExtensionValue = $null
        if ($aadDevice.extensionAttributes -and $aadDevice.extensionAttributes.$ExtensionAttributeName) {
            $currentExtensionValue = $aadDevice.extensionAttributes.$ExtensionAttributeName
        }

        # If we're only processing devices with missing or mismatched serial numbers and this one matches, skip it
        if (-not $ProcessAllDevices -and $currentExtensionValue -eq $intuneDevice.serialNumber) {
            Write-Output "[$($processedCount)/$($intuneDevices.Count)] Device $($intuneDevice.deviceName) (ID: $($intuneDevice.id)) already has correct serial number in Entra ID. Skipping."
            $skippedDevices += [PSCustomObject]@{
                DeviceName   = $intuneDevice.deviceName
                IntuneID     = $intuneDevice.id
                AzureADID    = $aadDevice.id
                SerialNumber = $intuneDevice.serialNumber
                Reason       = "Serial number already matches"
            }
            $skippedCount++
            continue
        }

        # Prepare the update body
        $updateBody = @{
            extensionAttributes = @{
                $ExtensionAttributeName = $intuneDevice.serialNumber
            }
        }

        # Try to update the Azure AD device
        $updateUri = "https://graph.microsoft.com/v1.0/devices/$($aadDevice.id)"
        $updateJson = $updateBody | ConvertTo-Json -Depth 5
        try {
            Invoke-MgGraphRequest -Uri $updateUri -Method PATCH -Body $updateJson -ContentType "application/json" -ErrorAction Stop | Out-Null
        }
        catch {
            # If we get an authentication error, try to reconnect and retry
            if ("$($_.ErrorDetails.Message) $($_.Exception.Message)" -like "*InvalidAuthenticationToken*") {
                Write-Output "Authentication token expired. Reconnecting to Microsoft Graph..."
                Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
                Invoke-MgGraphRequest -Uri $updateUri -Method PATCH -Body $updateJson -ContentType "application/json" -ErrorAction Stop | Out-Null
            }
            else {
                throw
            }
        }

        Write-Output "[$($processedCount)/$($intuneDevices.Count)] Updated device $($intuneDevice.deviceName) (ID: $($intuneDevice.id)) with serial number $($intuneDevice.serialNumber)"
        $updatedDevices += [PSCustomObject]@{
            DeviceName    = $intuneDevice.deviceName
            IntuneID      = $intuneDevice.id
            AzureADID     = $aadDevice.id
            SerialNumber  = $intuneDevice.serialNumber
            PreviousValue = $currentExtensionValue
        }
        $updatedCount++
    }
    catch {
        Write-Output "[$($processedCount)/$($intuneDevices.Count)] Error processing device $($intuneDevice.deviceName) (ID: $($intuneDevice.id)): $_"
        Write-RjRbLog -Message "Error processing device $($intuneDevice.deviceName) (ID: $($intuneDevice.id)): $_" -Verbose
        $errorDevices += [PSCustomObject]@{
            DeviceName   = $intuneDevice.deviceName
            IntuneID     = $intuneDevice.id
            AzureADID    = $matchingAadDevice ? $matchingAadDevice.id : "N/A"
            SerialNumber = $intuneDevice.serialNumber
            Error        = $_.Exception.Message
        }
        $errorCount++
    }
}

# Display summary
Write-Output ""
Write-Output "## Summary:"
Write-Output "Total devices in Intune: $($intuneDevices.Count)"
Write-Output "Devices processed: $processedCount"
Write-Output "Devices updated: $updatedCount"
Write-Output "Devices skipped: $skippedCount"
Write-Output "  Without Entra ID device ID in Intune: $noEntraDeviceIdCount"
Write-Output "  Without matching Entra ID device: $noMatchingEntraDeviceCount"
if ($ambiguousEntraDeviceCount -gt 0) {
    Write-Output "  With several Entra ID devices of the same device ID: $ambiguousEntraDeviceCount"
}
Write-Output "Devices with errors: $errorCount"
Write-Output ""

# Send email report if requested
if (-not [string]::IsNullOrEmpty($sendReportTo)) {
    Write-Output "## Preparing email report to send to $sendReportTo"

    # Create HTML content for email
    $HTMLBody = "<h2>Device Serial Number Sync Report - $tenantDisplayName</h2>"
    $HTMLBody += "<p>This report shows the results of syncing serial numbers from Intune devices to Entra ID device extension attributes.</p>"

    # Add summary section
    $HTMLBody += "<h3>Summary</h3>"
    $HTMLBody += "<ul>"
    $HTMLBody += "<li>Total devices in Intune: $($intuneDevices.Count)</li>"
    $HTMLBody += "<li>Devices processed: $processedCount</li>"
    $HTMLBody += "<li>Devices updated: $updatedCount</li>"
    $HTMLBody += "<li>Devices skipped: $skippedCount</li>"
    $HTMLBody += "<li>Devices with errors: $errorCount</li>"
    $HTMLBody += "</ul>"

    # Add updated devices section
    if ($updatedDevices.Count -gt 0) {
        $HTMLBody += "<h3>Updated Devices</h3>"
        $HTMLBody += "<table border='1' style='border-collapse: collapse; width: 100%;'>"
        $HTMLBody += "<tr style='background-color: #f2f2f2;'>"
        $HTMLBody += "<th style='padding: 8px; text-align: left;'>Device Name</th>"
        $HTMLBody += "<th style='padding: 8px; text-align: left;'>Serial Number</th>"
        $HTMLBody += "<th style='padding: 8px; text-align: left;'>Previous Value</th>"
        $HTMLBody += "</tr>"

        foreach ($device in $updatedDevices) {
            $HTMLBody += "<tr>"
            $HTMLBody += "<td style='padding: 8px;'>$($device.DeviceName)</td>"
            $HTMLBody += "<td style='padding: 8px;'>$($device.SerialNumber)</td>"
            $HTMLBody += "<td style='padding: 8px;'>$($device.PreviousValue)</td>"
            $HTMLBody += "</tr>"
        }

        $HTMLBody += "</table>"
    }

    # Add skipped devices section
    if ($skippedDevices.Count -gt 0) {
        $HTMLBody += "<h3>Skipped Devices</h3>"
        $HTMLBody += "<table border='1' style='border-collapse: collapse; width: 100%;'>"
        $HTMLBody += "<tr style='background-color: #f2f2f2;'>"
        $HTMLBody += "<th style='padding: 8px; text-align: left;'>Device Name</th>"
        $HTMLBody += "<th style='padding: 8px; text-align: left;'>Serial Number</th>"
        $HTMLBody += "<th style='padding: 8px; text-align: left;'>Reason</th>"
        $HTMLBody += "</tr>"

        foreach ($device in $skippedDevices) {
            $HTMLBody += "<tr>"
            $HTMLBody += "<td style='padding: 8px;'>$($device.DeviceName)</td>"
            $HTMLBody += "<td style='padding: 8px;'>$($device.SerialNumber)</td>"
            $HTMLBody += "<td style='padding: 8px;'>$($device.Reason)</td>"
            $HTMLBody += "</tr>"
        }

        $HTMLBody += "</table>"
    }

    # Add error devices section
    if ($errorDevices.Count -gt 0) {
        $HTMLBody += "<h3>Devices with Errors</h3>"
        $HTMLBody += "<table border='1' style='border-collapse: collapse; width: 100%;'>"
        $HTMLBody += "<tr style='background-color: #f2f2f2;'>"
        $HTMLBody += "<th style='padding: 8px; text-align: left;'>Device Name</th>"
        $HTMLBody += "<th style='padding: 8px; text-align: left;'>Serial Number</th>"
        $HTMLBody += "<th style='padding: 8px; text-align: left;'>Error</th>"
        $HTMLBody += "</tr>"

        foreach ($device in $errorDevices) {
            $HTMLBody += "<tr>"
            $HTMLBody += "<td style='padding: 8px;'>$($device.DeviceName)</td>"
            $HTMLBody += "<td style='padding: 8px;'>$($device.SerialNumber)</td>"
            $HTMLBody += "<td style='padding: 8px;'>$($device.Error)</td>"
            $HTMLBody += "</tr>"
        }

        $HTMLBody += "</table>"
    }

    # Send email
    $message = @{
        subject      = "[Automated Report] Device Serial Number Sync - $tenantDisplayName"
        body         = @{
            contentType = "HTML"
            content     = $HTMLBody
        }
        toRecipients = @(
            @{
                emailAddress = @{
                    address = $sendReportTo
                }
            }
        )
    }

    Write-Output "Sending report to '$sendReportTo'..."
    try {
        $sendMailUri = "https://graph.microsoft.com/v1.0/users/$([uri]::EscapeDataString($sendReportFrom))/sendMail"
        Invoke-MgGraphRequest -Uri $sendMailUri -Method POST -Body (@{ message = $message } | ConvertTo-Json -Depth 10) -ContentType "application/json" -ErrorAction Stop | Out-Null
        Write-Output "Report successfully sent to '$sendReportTo'."
    }
    catch {
        Write-Output "Error sending email: $_"
        Write-RjRbLog -Message "Error sending email: $_" -Verbose
    }
}

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

# Fail the job only now, after the summary and the report, so a scheduled run shows that devices need a look
if ($errorCount -gt 0) {
    $failedDeviceNames = @($errorDevices | Select-Object -First 10 | ForEach-Object { "$($_.DeviceName) ($($_.SerialNumber))" }) -join ', '
    if ($errorCount -gt 10) {
        $failedDeviceNames += " and $($errorCount - 10) more"
    }
    Write-Error "The serial number could not be written for $errorCount device(s): $failedDeviceNames. The errors are listed above; 403 Forbidden means the managed identity lacks the Graph permission Device.ReadWrite.All." -ErrorAction Continue
    throw "Writing the serial number failed for $errorCount device(s)."
}

Write-Output "## Operation completed."