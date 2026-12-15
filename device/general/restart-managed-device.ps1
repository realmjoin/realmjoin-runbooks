#Requires -Version 5.1
#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }

<#
.SYNOPSIS
    Restarts an Intune managed device using Microsoft Graph.

.DESCRIPTION
    Resolves the Intune managed device based on the Entra ID device ID,
    validates the management state and sends a remote restart request.

    Supports Windows and macOS devices.

.PARAMETER DeviceId
    Entra ID device ID provided by the RealmJoin portal.

.PARAMETER ConfirmRestart
    Confirms that the selected device may be restarted.
    Unsaved work may be lost.

.PARAMETER CallerName
    Name of the user who started the runbook.

.INPUTS
    RunbookCustomization: {
        "Parameters": {
            "DeviceId": {
                "Hide": true
            },
            "ConfirmRestart": {
                "DisplayName": "Confirm device restart (unsaved work may be lost)"
            },
            "CallerName": {
                "Hide": true
            }
        }
    }
#>

param(
    [Parameter(Mandatory = $true)]
    [guid]$DeviceId,

    [bool]$ConfirmRestart = $false,

    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

$ErrorActionPreference = 'Stop'
$Version = '1.0.0'

# ============================================================
# HELPER FUNCTIONS
# ============================================================

function Write-Log {
    <#
    .DESCRIPTION
        Writes a timestamped log message.
    #>
    param(
        [string]$Message,
        [ValidateSet('INFO','WARN','ERROR')][string]$Level = 'INFO'
    )

    Write-Output ("[{0}] [{1}] {2}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level.PadRight(5), $Message)
}

# ============================================================
# MAIN EXECUTION
# ============================================================

Write-Log "=== Runbook started ==="

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose
Write-RjRbLog -Message "Version: $Version" -Verbose
Write-RjRbLog -Message "DeviceId: $DeviceId" -Verbose
Write-RjRbLog -Message "ConfirmRestart: $ConfirmRestart" -Verbose

Write-Log "Version : $Version"
Write-Log "Caller : $CallerName"
Write-Log "Device ID : $DeviceId"

# Step 1: Confirmation
Write-Log "--- Step 1: Confirmation ---"

if (-not $ConfirmRestart) {
    Write-Log "Restart not confirmed - no changes made" -Level 'WARN'
    throw "Device restart requires explicit confirmation."
}

Write-Log "Restart confirmed"

try {

    # Step 2: Authentication
    Write-Log "--- Step 2: Authentication ---"

    try {
        Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop | Out-Null
        Write-Log "Microsoft Graph connection successful"
    }
    catch {
        Write-Log "Authentication failed: $($_.Exception.Message)" -Level 'ERROR'
        throw
    }

    # Step 3: Load Intune device
    Write-Log "--- Step 3: Load Intune device ---"

    $filter = [uri]::EscapeDataString("azureADDeviceId eq '$DeviceId'")
    $uri = "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?`$filter=$filter&`$select=id,deviceName,operatingSystem,osVersion,userPrincipalName,complianceState,managementState,lastSyncDateTime"

    $devices = @()
    $nextLink = $uri

    while ($nextLink) {
        $response = Invoke-MgGraphRequest -Uri $nextLink -Method GET -ErrorAction Stop
        $devices += @($response.value | Where-Object { $_.id })
        $nextLink = $response.'@odata.nextLink'
    }

    Write-Log "Intune devices found: $($devices.Count)"

    if ($devices.Count -eq 0) {
        throw "No Intune managed device found for Device ID '$DeviceId'."
    }

    if ($devices.Count -gt 1) {
        Write-Log "Multiple Intune device records found" -Level 'WARN'
        throw "Resolve duplicate device records before restarting."
    }

    $device = $devices[0]

    $managedDeviceId = $device.id
    $deviceName      = $device.deviceName
    $operatingSystem = $device.operatingSystem
    $osVersion       = $device.osVersion
    $managementState = $device.managementState
    $complianceState = $device.complianceState
    $primaryUser     = if ($device.userPrincipalName) { $device.userPrincipalName } else { 'N/A' }
    $lastSync        = 'N/A'

    if ($device.lastSyncDateTime) {
        $lastSyncUtc = ([datetime]$device.lastSyncDateTime).ToUniversalTime()

        if ($lastSyncUtc.Year -gt 1) {
            $lastSync = $lastSyncUtc.ToString('yyyy-MM-dd HH:mm:ss') + ' UTC'
        }
    }

    Write-Log "Device name : $deviceName"
    Write-Log "Managed Device ID : $managedDeviceId"
    Write-Log "Operating System : $operatingSystem"
    Write-Log "OS Version : $osVersion"
    Write-Log "Primary User : $primaryUser"
    Write-Log "Management State : $managementState"
    Write-Log "Compliance State : $complianceState"
    Write-Log "Last Sync : $lastSync"

    # Step 4: Validate device
    Write-Log "--- Step 4: Validate device ---"

    if ($operatingSystem -notin @('Windows','macOS')) {
        Write-Log "Unsupported operating system: $operatingSystem" -Level 'ERROR'
        throw "Only Windows and macOS devices are supported."
    }

    if ($managementState -ne 'managed') {
        Write-Log "Invalid management state: $managementState" -Level 'ERROR'
        throw "Device is not in an active managed state."
    }

    Write-Log "Device validation successful"

    # Step 5: Restart device
    Write-Log "--- Step 5: Restart device ---"

    $restartUri = "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$managedDeviceId/rebootNow"

    Write-Log "Sending restart request to '$deviceName'"
    Write-Log "POST URL : $restartUri"
    Write-Log "Unsaved work may be lost" -Level 'WARN'

    Write-RjRbLog -Message "Restart requested for '$deviceName' ($managedDeviceId) by '$CallerName'." -Verbose

    try {
        Invoke-MgGraphRequest -Uri $restartUri -Method POST -ErrorAction Stop | Out-Null

        Write-Log "Restart request submitted successfully"
        Write-Log "Device: $deviceName"

        Write-RjRbLog -Message "Restart request successfully submitted for '$deviceName'." -Verbose
    }
    catch {
        Write-Log "Restart failed: $($_.Exception.Message)" -Level 'ERROR'

        if ($_.Exception.Message -match '403|Forbidden|Authorization_RequestDenied') {
            Write-Log "Check Microsoft Graph application permission: DeviceManagementManagedDevices.PrivilegedOperations.All" -Level 'ERROR'
        }

        throw
    }

    # Step 6: Status
    Write-Log "--- Step 6: Status ---"

    Write-Log "Restart request accepted by Microsoft Graph"
    Write-Log "Offline devices may restart once connectivity resumes" -Level 'WARN'
    Write-Log "Actual device restart has not been verified"

}
catch {
    Write-Log "Runbook failed: $($_.Exception.Message)" -Level 'ERROR'
    throw
}
finally {

    # Cleanup
    Write-Log "--- Cleanup ---"

    if (Get-MgContext -ErrorAction SilentlyContinue) {
        Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
        Write-Log "Microsoft Graph connection closed"
    }
}

Write-Log "=== Runbook completed successfully ==="