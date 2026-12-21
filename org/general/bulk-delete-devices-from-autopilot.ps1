<#
	.SYNOPSIS
	Delete several Autopilot registrations by serial number

	.DESCRIPTION
	Removes the Windows Autopilot registrations of the devices with the given serial numbers, for example before a device is handed to another tenant or disposed of. Serial numbers that are not found are reported and skipped.

	.PARAMETER SerialNumbers
	Serial numbers of the devices to remove, separated by commas.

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
    # CallerName is tracked purely for auditing purposes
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

# Split the comma-separated serial numbers into an array, trim whitespace and drop empty and duplicate entries
$SerialNumberArray = [System.Collections.Generic.List[string]]::new()
foreach ($entry in ($SerialNumbers -split ",")) {
    $entry = $entry.Trim()
    if ($entry -and -not ($SerialNumberArray -icontains $entry)) {
        $SerialNumberArray.Add($entry)
    }
}

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph with the managed identity: $($_.Exception.Message)" -ErrorAction Continue
    throw
}
$PSDefaultParameterValues['Invoke-MgGraphRequest:OutputType'] = 'PSObject'

$deletedCount = 0
$notFoundSerials = [System.Collections.Generic.List[string]]::new()
$failedSerials = [System.Collections.Generic.List[string]]::new()

if ($SerialNumberArray.Count -eq 0) {
    "No serial numbers given. Nothing to delete."
}

foreach ($SerialNumber in $SerialNumberArray) {
    # contains() is a substring search: only a device whose serial number matches exactly (ignoring case) is deleted
    $serialFilter = [uri]::EscapeDataString("contains(serialNumber,'$($SerialNumber -replace "'", "''")')")
    try {
        $autopilotdevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities?`$filter=$serialFilter" | Where-Object { $_.serialNumber -ieq $SerialNumber })
    }
    catch {
        "Failed to search Autopilot devices for Serial Number: $($SerialNumber). Error: $($_.Exception.Message)"
        $failedSerials.Add($SerialNumber)
        continue
    }

    if ($autopilotdevices.Count -eq 1) {
        $autopilotdevice = $autopilotdevices[0]
        "Deleting Autopilot device with Serial Number: $($autopilotdevice.serialNumber)"
        try {
            Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/windowsAutopilotDeviceIdentities/$($autopilotdevice.id)" -Method DELETE -ErrorAction Stop | Out-Null
            "Deleted Autopilot device with Serial Number: $($autopilotdevice.serialNumber) and Device ID: $($autopilotdevice.id)"
            $deletedCount++
        }
        catch {
            "Failed to delete Autopilot device with Serial Number: $($autopilotdevice.serialNumber) and Device ID: $($autopilotdevice.id). Error: $($_.Exception.Message)"
            $failedSerials.Add($SerialNumber)
        }
    }
    elseif ($autopilotdevices.Count -gt 1) {
        "Serial Number: $($SerialNumber) matches $($autopilotdevices.Count) Autopilot devices. None of them is deleted:"
        foreach ($autopilotdevice in $autopilotdevices) {
            "  - Serial Number: $($autopilotdevice.serialNumber), Device ID: $($autopilotdevice.id)"
        }
        $failedSerials.Add($SerialNumber)
    }
    else {
        "# $SerialNumber not found."
        $notFoundSerials.Add($SerialNumber)
    }
}

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

""
"Summary: $deletedCount deleted, $($notFoundSerials.Count) not found, $($failedSerials.Count) failed (of $($SerialNumberArray.Count) serial numbers)."
if ($failedSerials.Count -gt 0) {
    throw "Deleting Autopilot devices failed for $($failedSerials.Count) serial number(s): $($failedSerials -join ', ')"
}

"Mass deletion of Autopilot objects based on Serial Number is complete."
