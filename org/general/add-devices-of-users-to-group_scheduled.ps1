<#
    .SYNOPSIS
    Add the devices of a user group's members to a device group

    .DESCRIPTION
    Adds the devices of all users in a user group to a device group on every run, so device-based policies can follow user membership. Devices already in the group are skipped, and nothing is removed.

    .PARAMETER UserGroup
    Name or object ID of the group whose members' devices are collected.

    .PARAMETER DeviceGroup
    Name or object ID of the group the devices are added to.

    .PARAMETER IncludeWindowsDevice
    Includes Windows devices.

    .PARAMETER IncludeMacOSDevice
    Includes macOS devices.

    .PARAMETER IncludeLinuxDevice
    Includes Linux devices.

    .PARAMETER IncludeAndroidDevice
    Includes Android devices, also Android Enterprise and AOSP devices.

    .PARAMETER IncludeIOSDevice
    Includes iOS devices.

    .PARAMETER IncludeIPadOSDevice
    Includes iPadOS devices.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "CallerName": {
                "Hide": true
            },
            "UserGroup": {
                "DisplayName": "User group"
            },
            "DeviceGroup": {
                "DisplayName": "Device group"
            },
            "IncludeWindowsDevice": {
                "DisplayName": "Include Windows devices?"
            },
            "IncludeMacOSDevice": {
                "DisplayName": "Include macOS devices?"
            },
            "IncludeLinuxDevice": {
                "DisplayName": "Include Linux devices?"
            },
            "IncludeAndroidDevice": {
                "DisplayName": "Include Android devices?"
            },
            "IncludeIOSDevice": {
                "DisplayName": "Include iOS devices?"
            },
            "IncludeIPadOSDevice": {
                "DisplayName": "Include iPadOS devices?"
            }
        }
    }

#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }

param(
    [Parameter(Mandatory = $true)]
    [string] $UserGroup,
    [Parameter(Mandatory = $true)]
    [string] $DeviceGroup,
    [bool] $IncludeWindowsDevice = $false,
    [bool] $IncludeMacOSDevice = $false,
    [bool] $IncludeLinuxDevice = $false,
    [bool] $IncludeAndroidDevice = $false,
    [bool] $IncludeIOSDevice = $false,
    [bool] $IncludeIPadOSDevice = $false,
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

############################################################
#region Variables
#
############################################################
    $Version = "1.1.2"
#endregion Variables

############################################################
#region Functions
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

    #region Get Graph Error Message
    ##############################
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
    ##############################
    #endregion Get Graph Error Message

    #region Resolve Group Id
    ##############################
    function Resolve-GroupId {
        <#
            .SYNOPSIS
            Resolves a group hint to a single object identifier.
            .DESCRIPTION
            Validates if the provided value already is an object identifier or queries Microsoft Graph by display name.
        #>
        param (
            [Parameter(Mandatory = $true)]
            [string] $Group
        )

        if ($Group -match '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$') {
            return $Group
        }
        else {
            # Double the apostrophes so a name like "O'Brien devices" stays a valid filter value
            $groupFilter = [uri]::EscapeDataString("displayName eq '$($Group -replace "'", "''")'")
            $resolvedGroups = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=$groupFilter&`$select=id,displayName")

            if ($resolvedGroups.Count -eq 1) {
                return $resolvedGroups[0].id
            }
            elseif ($resolvedGroups.Count -gt 1) {
                throw "Multiple groups found with name '$Group'. Please specify the Object ID."
            }
            else {
                throw "No group found with name '$Group'."
            }
        }
    }
    ##############################
    #endregion Resolve Group Id

    #region Get User Group Members
    ##############################
    function Get-UserGroupMember {
        <#
            .SYNOPSIS
            Retrieves all user members of a group including nested memberships.
            .DESCRIPTION
            Calls the transitiveMembers endpoint with a user cast so nested groups do not stop processing.
        #>
        param (
            [Parameter(Mandatory = $true)]
            [string] $GroupId
        )

        $members = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$GroupId/transitiveMembers/microsoft.graph.user"

        if (-not $members) {
            return @()
        }

        return $members
    }
    ##############################
    #endregion Get User Group Members

#endregion Functions

############################################################
#region Main Logic
#
############################################################

    #region Initialization
    ##############################
    Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose
    Write-RjRbLog -Message "Version: $Version" -Verbose

    if ($IncludeWindowsDevice) { Write-RjRbLog -Message "Selected OS: Windows" -Verbose }
    if ($IncludeMacOSDevice) { Write-RjRbLog -Message "Selected OS: MacOS" -Verbose }
    if ($IncludeLinuxDevice) { Write-RjRbLog -Message "Selected OS: Linux" -Verbose }
    if ($IncludeAndroidDevice) { Write-RjRbLog -Message "Selected OS: Android" -Verbose }
    if ($IncludeIOSDevice) { Write-RjRbLog -Message "Selected OS: iOS" -Verbose }
    if ($IncludeIPadOSDevice) { Write-RjRbLog -Message "Selected OS: iPadOS" -Verbose }

    try {
        Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
    }
    catch {
        Write-Error "Failed to connect to Microsoft Graph: $($_.Exception.Message)" -ErrorAction Continue
        throw
    }
    # Return PSCustomObjects like the earlier RunbookHelper calls
    $PSDefaultParameterValues['Invoke-MgGraphRequest:OutputType'] = 'PSObject'
    ##############################
    #endregion Initialization

    #region Resolve Group Identifiers
    ##############################
    $UserGroupId = Resolve-GroupId -Group $UserGroup
    $DeviceGroupId = Resolve-GroupId -Group $DeviceGroup
    ##############################
    #endregion Resolve Group Identifiers

    #region Retrieve Group Members
    ##############################
    $UserGroupMembers = Get-UserGroupMember -GroupId $UserGroupId
    $UserGroupMemberCount = @($UserGroupMembers).Count

    if ($UserGroupMemberCount -eq 0) {
        Write-RjRbLog -Message "No members found in the user group hierarchy: $UserGroupId" -Verbose
    }
    else {
        "## Found $UserGroupMemberCount members in the user group hierarchy: $UserGroupId"
        Write-RjRbLog -Message "Found $UserGroupMemberCount members in the user group hierarchy: $UserGroupId" -Verbose
    }

    $DeviceGroupMembers = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$DeviceGroupId/members?`$select=id"
    $DeviceGroupMemberIds = $DeviceGroupMembers | ForEach-Object { $_.id }
    ##############################
    #endregion Retrieve Group Members

    #region Process Users
    ##############################
    # Devices added in this run (a device owned by several users is added once) and the failures for the summary
    $AddedDeviceIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    $FailedDevices = [System.Collections.Generic.List[string]]::new()
    $FailedUsers = [System.Collections.Generic.List[string]]::new()

    foreach ($User in $UserGroupMembers) {
        $UserId = $User.id

        Write-RjRbLog -Message "Retrieving owned devices for user: $($User.displayName), ID: $UserId" -Verbose

        try {
            $UserDevices = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/users/$UserId/ownedDevices" | Where-Object {
                # Filter by allowed OS types and trust type if the caller requested specific platforms.
                ($IncludeWindowsDevice -and $_.operatingSystem -eq "Windows" -and $_.trustType -eq "AzureAd") -or
                ($IncludeMacOSDevice -and $_.operatingSystem -eq "MacMDM") -or
                ($IncludeLinuxDevice -and $_.operatingSystem -eq "Linux") -or
                # Entra ID reports Android, AndroidForWork, AndroidEnterprise or AndroidAOSP
                ($IncludeAndroidDevice -and $_.operatingSystem -like "Android*") -or
                ($IncludeIOSDevice -and ($_.operatingSystem -eq "iOS" -or $_.operatingSystem -eq "IPhone")) -or
                ($IncludeIPadOSDevice -and ($_.operatingSystem -eq "iPadOS" -or $_.operatingSystem -eq "IPad"))
            }
        }
        catch {
            "## Failed to read the devices of user $($User.displayName). Skipping this user."
            $FailedUsers.Add([string]$User.displayName)
            continue
        }

        $UserDeviceCount = @($UserDevices).Count

        if ($UserDeviceCount -eq 0) {
            Write-RjRbLog -Message "No devices found for user: $($User.displayName)" -Verbose
            continue
        }
        else {
            "## Found $UserDeviceCount devices for user: $($User.displayName)"
            Write-RjRbLog -Message "Found $UserDeviceCount devices for user: $($User.displayName)" -Verbose
        }

        foreach ($Device in $UserDevices) {
            if (($DeviceGroupMemberIds -notcontains $Device.id) -and -not $AddedDeviceIds.Contains([string]$Device.id)) {
                Write-RjRbLog -Message "Adding device $($Device.displayName) of user $($User.displayName) to device group" -Verbose
                $body = @{
                    "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$($Device.id)"
                }
                try {
                    Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$DeviceGroupId/members/`$ref" -Method POST -Body ($body | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop | Out-Null
                    [void]$AddedDeviceIds.Add([string]$Device.id)
                    "## Successfully added device $($Device.displayName) to device group"
                    Write-RjRbLog -Message "Successfully added device $($Device.displayName) to device group" -Verbose
                }
                catch {
                    $errorMessage = Get-GraphErrorMessage -ErrorRecord $_
                    if ($errorMessage -match 'already exist') {
                        # Added in the meantime, for example by a parallel run
                        "## Device $($Device.displayName) of user $($User.displayName) already in device group"
                    }
                    else {
                        $FailedDevices.Add("$($Device.displayName) of user $($User.displayName)")
                        Write-Error "Failed to add device $($Device.displayName) of user $($User.displayName) to the device group: $errorMessage" -ErrorAction Continue
                        Write-RjRbLog -Message "Failed to add device $($Device.displayName) to device group. Error: $_" -Verbose
                    }
                }
            }
            else {
                "## Device $($Device.displayName) of user $($User.displayName) already in device group"
                Write-RjRbLog -Message "Device $($Device.displayName) of user $($User.displayName) already in device group" -Verbose
            }
        }
    }
    ##############################
    #endregion Process Users

    #region Summary
    ##############################
    ""
    "## Added $($AddedDeviceIds.Count) device(s) to the device group."
    if ($FailedDevices.Count -gt 0) {
        "## Failed to add $($FailedDevices.Count) device(s): $($FailedDevices -join ', ')"
    }
    if ($FailedUsers.Count -gt 0) {
        "## Could not read the devices of $($FailedUsers.Count) user(s): $($FailedUsers -join ', ')"
    }

    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

    if (($FailedDevices.Count -gt 0) -or ($FailedUsers.Count -gt 0)) {
        throw "Adding devices to the device group failed for $($FailedDevices.Count) device(s) and $($FailedUsers.Count) user(s)."
    }
    ##############################
    #endregion Summary

#endregion Main Logic
