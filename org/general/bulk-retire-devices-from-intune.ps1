<#
  .SYNOPSIS
  Retire several Intune devices by serial number

  .DESCRIPTION
  Retires the Intune devices with the given serial numbers. A retire removes company data and management from each device but leaves personal data in place. Serial numbers that are not found are reported and skipped.

  .PARAMETER SerialNumbers
  Serial numbers of the devices to retire, separated by commas.

  .PARAMETER CallerName
  Name of the user who started the runbook. Set by the portal and recorded for auditing.

  .INPUTS
  RunbookCustomization: {
    "Parameters": {
      "SerialNumbers": {
        "DisplayName": "Serial numbers"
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
  [string] $SerialNumbers,
  [Parameter(Mandatory = $true)]
  [string] $CallerName
)

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.2"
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

try {
  Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
  Write-Error "Failed to connect to Microsoft Graph with the managed identity: $($_.Exception.Message)" -ErrorAction Continue
  throw
}
$PSDefaultParameterValues['Invoke-MgGraphRequest:OutputType'] = 'PSObject'

# Trim the entries and drop empty and duplicate ones (an empty serial number would match every device without one)
$serialNumberList = [System.Collections.Generic.List[string]]::new()
foreach ($entry in ($SerialNumbers -split ',')) {
  $entry = $entry.Trim()
  if ($entry -and -not ($serialNumberList -icontains $entry)) {
    $serialNumberList.Add($entry)
  }
}

$retiredCount = 0
$notFoundSerials = [System.Collections.Generic.List[string]]::new()
$failedSerials = [System.Collections.Generic.List[string]]::new()

if ($serialNumberList.Count -eq 0) {
  "## No serial numbers given. Nothing to retire."
}

foreach ($serialNumber in $serialNumberList) {
  "## Processing device with serial number: $serialNumber"

  # Find the device in Intune using serial number
  $serialFilter = [uri]::EscapeDataString("serialNumber eq '$($serialNumber -replace "'", "''")'")
  try {
    $mgdDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?`$filter=$serialFilter")
  }
  catch {
    "## Error searching for serial number $($serialNumber): $($_.Exception.Message)"
    $failedSerials.Add($serialNumber)
    continue
  }

  if ($mgdDevices.Count -eq 1) {
    $mgdDevice = $mgdDevices[0]
    "## Retiring device $($mgdDevice.deviceName) (Intune ID: $($mgdDevice.id))"
    try {
      Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$($mgdDevice.id)/retire" -Method POST -ErrorAction Stop | Out-Null
      "## Successfully retired device $($mgdDevice.deviceName)"
      $retiredCount++
    }
    catch {
      "## Error retiring device $($mgdDevice.deviceName): $($_.Exception.Message)"
      $failedSerials.Add($serialNumber)
    }
  }
  elseif ($mgdDevices.Count -gt 1) {
    "## Serial number $serialNumber matches $($mgdDevices.Count) Intune devices. None of them is retired:"
    foreach ($mgdDevice in $mgdDevices) {
      "##   - $($mgdDevice.deviceName) (Intune ID: $($mgdDevice.id), last sync: $($mgdDevice.lastSyncDateTime))"
    }
    $failedSerials.Add($serialNumber)
  }
  else {
    "## Device not found with serial number: $serialNumber"
    $notFoundSerials.Add($serialNumber)
  }
}

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

""
"## Summary: $retiredCount retired, $($notFoundSerials.Count) not found, $($failedSerials.Count) failed (of $($serialNumberList.Count) serial numbers)."
if ($failedSerials.Count -gt 0) {
  throw "Retiring Intune devices failed for $($failedSerials.Count) serial number(s): $($failedSerials -join ', ')"
}

"## Bulk retire process completed."