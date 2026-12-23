<#
    .SYNOPSIS
    Unenroll this group's devices from Windows Update for Business

    .DESCRIPTION
    Removes every device in this group from Windows Update for Business, either for one update category or by deleting the updatable asset registration entirely. Optionally the devices owned by the group's user members are included. Use it to offboard devices from Windows Update for Business reporting or to reset their enrollment.

    .PARAMETER GroupId
    Object ID of the group the runbook acts on. Set by the portal from the selected group.

    .PARAMETER UpdateCategory
    Update category (driver, feature or quality) to unenroll the devices from. Choose all to delete the updatable asset registration entirely.

    .PARAMETER IncludeUserOwnedDevices
    Also unenrolls every device owned by the users in this group, nested groups included.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "CallerName": {
                "Hide": true
            },
            "GroupId": {
                "Hide": true
            },
            "UpdateCategory": {
                "DisplayName": "Update category"
            },
            "IncludeUserOwnedDevices": {
                "DisplayName": "Include devices owned by user members?"
            }
        }
    }
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }

param(
    [Parameter(Mandatory = $true)]
    [string] $GroupId,
    [Parameter(Mandatory = $true)]
    [ValidateSet("driver", "feature", "quality", "all")]
    [string] $UpdateCategory = "all",

    [Parameter(Mandatory = $false)]
    [bool] $IncludeUserOwnedDevices = $false,
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

############################################################
#region RJ Log Part
#
############################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.2.0"
Write-RjRbLog -Message "Version: $Version" -Verbose
Write-RjRbLog -Message "Submitted parameters:" -Verbose
Write-RjRbLog -Message "GroupId: $GroupId" -Verbose
Write-RjRbLog -Message "UpdateCategory: $UpdateCategory" -Verbose
Write-RjRbLog -Message "IncludeUserOwnedDevices: $IncludeUserOwnedDevices" -Verbose

#endregion RJ Log Part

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
# Return PSCustomObjects like the earlier RunbookHelper calls
$PSDefaultParameterValues['Invoke-MgGraphRequest:OutputType'] = 'PSObject'

#endregion Connect Part

############################################################
#region Function Definitions
#
############################################################

function Get-RjRbGroupTransitiveMember {
    param(
        [Parameter(Mandatory = $true)]
        [string] $GroupId,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string] $GraphTypeCast,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string] $Select
    )

    $transitiveUri = "https://graph.microsoft.com/v1.0/groups/$GroupId/transitiveMembers/$($GraphTypeCast)?`$select=$Select"

    try {
        Write-RjRbLog -Message "Fetching group members via transitiveMembers ($GraphTypeCast)." -Verbose
        return Get-GraphPagedResult -Uri $transitiveUri
    }
    catch {
        Write-RjRbLog -Message "transitiveMembers query failed. Falling back to members endpoint. Error: $_" -Verbose

        $members = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$GroupId/members"
        return @($members) | Where-Object { $_.'@odata.type' -eq "#$GraphTypeCast" }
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

function Get-GraphErrorMessage {
    <#
        .SYNOPSIS
        Returns the exception message of a failed Graph call together with the error message from the response body.
    #>
    param (
        [System.Management.Automation.ErrorRecord] $ErrorRecord
    )

    $message = $ErrorRecord.Exception.Message
    # The error details hold the JSON body of the Graph response, possibly after the request and status lines
    if ($ErrorRecord.ErrorDetails -and $ErrorRecord.ErrorDetails.Message -match '(?s)\{.*\}') {
        try {
            $errorBody = $Matches[0] | ConvertFrom-Json -ErrorAction Stop
            if ($errorBody.error.message) {
                $message = "$message $($errorBody.error.message)"
            }
        }
        catch {
            Write-RjRbLog -Message "Graph error details are not JSON: $($ErrorRecord.ErrorDetails.Message)" -Verbose
        }
    }
    return $message
}

function Remove-RjRbUpdatableAssetEnrollment {
    param (
        [string]$DeviceId,
        [string]$DeviceName,
        [string]$UpdateCategory
    )

    Write-Output "Unenrolling device '$DeviceName' (ID: $DeviceId) from $UpdateCategory updates"

    $unenrollBody = @{
        updateCategory = $UpdateCategory
        assets         = @(
            @{
                "@odata.type" = "#microsoft.graph.windowsUpdates.azureADDevice"
                id            = $DeviceId
            }
        )
    }

    # The result lists are defined in the Main Part; a failed call is reported and counted, never shown as triggered
    try {
        if ($UpdateCategory -eq "all") {
            $unenrollResponse = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/beta/admin/windows/updates/updatableAssets/$DeviceId" -Method DELETE -ErrorAction Stop
            Write-Output "- Triggered unenroll from updatableAssets via deletion."
        }
        else {
            $unenrollResponse = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/beta/admin/windows/updates/updatableAssets/unenrollAssets" -Method POST -Body ($unenrollBody | ConvertTo-Json -Depth 5) -ContentType "application/json" -ErrorAction Stop
            # unenrollAssets answers 202 Accepted without a body, so an empty response is the normal success case
            Write-Output "- Triggered unenroll from updatableAssets for category $UpdateCategory."
        }
        $unenrolledDevices.Add($DeviceName)
    }
    catch {
        $errorMessage = Get-GraphErrorMessage -ErrorRecord $_
        $statusCode = $_.Exception.Response.StatusCode
        if ($null -ne $statusCode -and [int]$statusCode -eq 404) {
            # Not registered with the deployment service: there is nothing to unenroll
            Write-Output "- Device is not registered with Windows Update for Business. Nothing to unenroll."
            Write-RjRbLog -Message "- Not registered: $errorMessage" -Verbose
            $notRegisteredDevices.Add($DeviceName)
        }
        else {
            Write-Output "- Error: $errorMessage"
            Write-RjRbLog -Message "- Error: $errorMessage" -Verbose
            $failedDevices.Add("$DeviceName ($DeviceId)")
            # The deployment service answers 403 without details when the permission or the tenant prerequisites are missing
            if ($null -ne $statusCode -and [int]$statusCode -eq 403) {
                $script:deploymentServiceDenied = $true
            }
        }
    }
}

function Get-RjRbDeviceObjectId {
    param(
        [Parameter(Mandatory = $true)]
        $DeviceObject
    )

    # Windows Update for Business identifies a device by its Entra device ID (deviceId), not by its object ID (id)
    if ($DeviceObject.deviceId) {
        return [string] $DeviceObject.deviceId
    }
    return $null
}

#endregion Function Definitions

############################################################
#region Main Part
#
############################################################

Write-Output "Unenrolling group members of Group ID: $GroupId"

# Get Group Members (Devices)
Write-Output "Fetching device members for Group ID: $GroupId"

$processedDeviceIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

# Results for the summary, filled by Remove-RjRbUpdatableAssetEnrollment and the loops below
$unenrolledDevices = [System.Collections.Generic.List[string]]::new()
$deploymentServiceDenied = $false
$deploymentServiceHint = "The Windows Update for Business deployment service refused the request (403). The managed identity needs the Graph permission WindowsUpdates.ReadWrite.All, and the tenant needs Windows Enterprise E3/E5 licenses (or equivalent) with the Windows license verification and the features that require Windows diagnostic data turned on in Intune (Tenant administration > Connectors and tokens > Windows data)."
$notRegisteredDevices = [System.Collections.Generic.List[string]]::new()
$failedDevices = [System.Collections.Generic.List[string]]::new()
$failedUsers = [System.Collections.Generic.List[string]]::new()

$deviceObjects = Get-RjRbGroupTransitiveMember -GroupId $GroupId -GraphTypeCast "microsoft.graph.device" -Select "id,displayName,deviceId"
foreach ($deviceObject in @($deviceObjects)) {
    $DeviceId = Get-RjRbDeviceObjectId -DeviceObject $deviceObject
    $deviceName = [string] $deviceObject.displayName

    if (-not $DeviceId) {
        # Without a device read permission Graph returns group member devices without their deviceId
        Write-Output "Skipping device '$deviceName' (object ID: $($deviceObject.id)): Graph returned no Entra device ID."
        $failedDevices.Add("$deviceName (object ID: $($deviceObject.id), no Entra device ID)")
        continue
    }

    if ($processedDeviceIds.Add($DeviceId)) {
        Remove-RjRbUpdatableAssetEnrollment -DeviceId $DeviceId -DeviceName $deviceName -UpdateCategory $UpdateCategory
    }
}

if ($IncludeUserOwnedDevices) {
    # Get Group Members (Users)
    Write-Output "Fetching user members for Group ID: $GroupId"

    $userObjects = Get-RjRbGroupTransitiveMember -GroupId $GroupId -GraphTypeCast "microsoft.graph.user" -Select "id,displayName,userPrincipalName"

    foreach ($userObject in @($userObjects)) {
        $userId = [string] $userObject.id
        $userDisplay = if ($userObject.userPrincipalName) { [string] $userObject.userPrincipalName } else { [string] $userObject.displayName }

        if (-not $userId) {
            Write-RjRbLog -Message "Skipping user object without id." -Verbose
            continue
        }

        Write-Output "Fetching owned devices for user '$userDisplay' (ID: $userId)"

        try {
            $ownedDevices = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/users/$userId/ownedDevices/microsoft.graph.device?`$select=id,displayName,deviceId"
        }
        catch {
            $errorMessage = Get-GraphErrorMessage -ErrorRecord $_
            Write-Output "- Error fetching ownedDevices for user '$userDisplay': $errorMessage"
            Write-RjRbLog -Message "- Error: $errorMessage" -Verbose
            $failedUsers.Add($userDisplay)
            continue
        }

        foreach ($ownedDevice in @($ownedDevices)) {
            $ownedDeviceId = Get-RjRbDeviceObjectId -DeviceObject $ownedDevice
            $ownedDeviceName = [string] $ownedDevice.displayName

            if (-not $ownedDeviceId) {
                Write-Output "Skipping owned device '$ownedDeviceName' (object ID: $($ownedDevice.id)): Graph returned no Entra device ID."
                $failedDevices.Add("$ownedDeviceName (object ID: $($ownedDevice.id), no Entra device ID)")
                continue
            }

            if ($processedDeviceIds.Add($ownedDeviceId)) {
                Remove-RjRbUpdatableAssetEnrollment -DeviceId $ownedDeviceId -DeviceName $ownedDeviceName -UpdateCategory $UpdateCategory
            }
        }
    }
}

Write-Output ""
Write-Output "Summary"
Write-Output "---------------------"
Write-Output "Unenroll triggered:     $($unenrolledDevices.Count)"
Write-Output "Not registered:         $($notRegisteredDevices.Count)"
Write-Output "Failed or skipped:      $($failedDevices.Count)"
foreach ($failedDevice in $failedDevices) {
    Write-Output "- $failedDevice"
}
if ($deploymentServiceDenied) {
    Write-Output ""
    Write-Output $deploymentServiceHint
}
if ($IncludeUserOwnedDevices) {
    Write-Output "Users not readable:     $($failedUsers.Count)"
}

#endregion Main Part

########################################################
#region     Cleanup
########################################################

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

if (($failedDevices.Count -gt 0) -or ($failedUsers.Count -gt 0)) {
    if (@($failedDevices | Where-Object { $_ -like '*no Entra device ID*' }).Count -gt 0) {
        Write-Error "Graph returned devices without their Entra device ID. The managed identity needs the Device.Read.All application permission." -ErrorAction Continue
    }
    if ($deploymentServiceDenied) {
        Write-Error $deploymentServiceHint -ErrorAction Continue
    }
    throw "Unenrolling failed for $($failedDevices.Count) device(s) and the owned devices of $($failedUsers.Count) user(s) could not be read."
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup