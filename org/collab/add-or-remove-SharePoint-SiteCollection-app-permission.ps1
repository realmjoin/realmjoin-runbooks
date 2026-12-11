<#
    .SYNOPSIS
    Grant or remove a Sites.Selected app permission on a SharePoint site collection

    .DESCRIPTION
    Grants an Entra ID application a permission (Read, Write, Manage or FullControl) on one SharePoint site collection, or removes it again. This is how apps with the Microsoft Graph or SharePoint permission Sites.Selected get access to a site, both as an application permission (no signed-in user) and as a delegated permission (on behalf of a user). Uses Grant-PnPEntraIDAppSitePermission, Set-PnPEntraIDAppSitePermission and Revoke-PnPEntraIDAppSitePermission. If the app already has a permission on the site, Add changes it to the selected level instead of creating a second one. Remove deletes every permission the app has on the site. The permissions of the app on the site are shown before and after the change.

    .PARAMETER SiteUrl
    Full URL of the site collection, e.g. https://contoso.sharepoint.com/sites/project.

    .PARAMETER AppId
    Application (client) ID of the Entra ID app registration that has the Sites.Selected permission.

    .PARAMETER Action
    "Add" grants the permission or changes an existing one to the selected level. "Remove" deletes all permissions of the app on the site.

    .PARAMETER Permission
    Permission level to grant: Read, Write, Manage or FullControl. Only used with Add.

    .PARAMETER DisplayName
    Name stored with the permission so it can be recognized later, e.g. "Move-IT Automation - Write". It does not have to match the app name. Leave empty to use the app's name from Entra ID. Only used when a new permission is created.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "SiteUrl": {
                "DisplayName": "Site collection URL"
            },
            "AppId": {
                "DisplayName": "Application (client) ID"
            },
            "Action": {
                "DisplayName": "Add or remove permission",
                "SelectSimple": {
                    "Add or change permission": "Add",
                    "Remove permission": "Remove"
                }
            },
            "Permission": {
                "DisplayName": "Permission level (only for Add)",
                "SelectSimple": {
                    "Read": "Read",
                    "Write": "Write",
                    "Manage": "Manage",
                    "Full control": "FullControl"
                }
            },
            "DisplayName": {
                "DisplayName": "Display name for the permission (optional)"
            },
            "CallerName": {
                "Hide": true
            }
        }
    }

#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "PnP.PowerShell"; ModuleVersion = "3.4.1" }

param(
    [Parameter(Mandatory = $true)]
    [string]$SiteUrl,

    [Parameter(Mandatory = $true)]
    [string]$AppId,

    [ValidateSet("Add", "Remove")]
    [string]$Action = "Add",

    [ValidateSet("Read", "Write", "Manage", "FullControl")]
    [string]$Permission = "Read",

    [string]$DisplayName,

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

########################################################
#region     RJ Log Part
########################################################
Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "SiteUrl: $SiteUrl" -Verbose
Write-RjRbLog -Message "AppId: $AppId" -Verbose
Write-RjRbLog -Message "Action: $Action" -Verbose
Write-RjRbLog -Message "Permission: $Permission" -Verbose
Write-RjRbLog -Message "DisplayName: $DisplayName" -Verbose
#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################
if ([string]::IsNullOrWhiteSpace($SiteUrl)) {
    Write-Error "No site collection URL was supplied. Provide the full URL of the site collection, for example 'https://contoso.sharepoint.com/sites/project'." -ErrorAction Continue
    throw "SiteUrl is required"
}

# Users often paste a URL with a trailing slash from the browser address bar
$SiteUrl = $SiteUrl.Trim().TrimEnd('/')

$parsedSiteUri = $null
if (-not [System.Uri]::TryCreate($SiteUrl, [System.UriKind]::Absolute, [ref]$parsedSiteUri) -or $parsedSiteUri.Scheme -ne 'https') {
    Write-Error "The site collection URL '$SiteUrl' is not a valid HTTPS URL. Expected format: 'https://contoso.sharepoint.com/sites/project'." -ErrorAction Continue
    throw "Invalid SiteUrl format"
}

$parsedAppId = [guid]::Empty
if (-not [guid]::TryParse("$AppId".Trim(), [ref]$parsedAppId)) {
    Write-Error "The application ID '$AppId' is not a valid GUID. Use the Application (client) ID from the app registration in Entra ID." -ErrorAction Continue
    throw "Invalid AppId format"
}
$AppId = $parsedAppId.ToString()
#endregion Parameter Validation

########################################################
#region     Functions
########################################################
# Throws a readable error for Graph / PnP failures, with a hint for the most common causes.
function Write-PnPErrorAndThrow {
    param (
        [Parameter(Mandatory = $true)]
        [string]$Activity,

        [Parameter(Mandatory = $true)]
        $ErrorRecord
    )

    $errorMessage = "$ErrorRecord"
    if ($errorMessage -match '401|403|Access denied|Unauthorized|Forbidden|accessDenied') {
        Write-Error "Access denied while trying to $Activity. The Automation account's managed identity needs the Microsoft Graph application permission 'Sites.FullControl.All' with admin consent. Error: $errorMessage" -ErrorAction Continue
        throw "Managed identity lacks permission to $Activity"
    }
    elseif ($errorMessage -match '404|itemNotFound|not found|could not be found') {
        Write-Error "The site collection '$SiteUrl' could not be found while trying to $Activity. Verify the URL points to an existing site collection root (e.g. '/sites/...' or '/teams/...'). Error: $errorMessage" -ErrorAction Continue
        throw "Site collection '$SiteUrl' not found"
    }
    else {
        Write-Error "Failed to $Activity. Error: $errorMessage" -ErrorAction Continue
        throw "Failed to $Activity"
    }
}

# Returns all permissions of the given app on the site, each with its roles.
# Get-PnPEntraIDAppSitePermission only fills Roles when a PermissionId is passed (Graph API
# limitation), so every permission of the app is read once more by its ID.
function Get-AppSitePermission {
    param (
        [Parameter(Mandatory = $true)]
        [string]$ApplicationId
    )

    $allPermissions = @(Get-PnPEntraIDAppSitePermission -Site $SiteUrl -ErrorAction Stop)
    $appPermissions = @($allPermissions | Where-Object { @($_.Apps | Where-Object { "$($_.Id)" -eq $ApplicationId }).Count -gt 0 })

    foreach ($appPermission in $appPermissions) {
        $detail = Get-PnPEntraIDAppSitePermission -Site $SiteUrl -PermissionId $appPermission.Id -ErrorAction Stop
        $app = @($detail.Apps | Where-Object { "$($_.Id)" -eq $ApplicationId }) | Select-Object -First 1
        [PSCustomObject]@{
            PermissionId = "$($detail.Id)"
            AppId        = $ApplicationId
            DisplayName  = "$($app.DisplayName)"
            Roles        = (@($detail.Roles) -join ", ")
        }
    }
}

function Write-AppSitePermission {
    param (
        [AllowEmptyCollection()]
        [object[]]$Permissions
    )

    if (@($Permissions).Count -eq 0) {
        Write-Output "The app has no permission on this site collection."
    }
    else {
        foreach ($entry in $Permissions) {
            Write-Output "- $($entry.DisplayName) - Permission: $($entry.Roles) (Permission ID: $($entry.PermissionId))"
        }
    }
}
#endregion Functions

########################################################
#region     Connect Part
########################################################
Write-Output ""
Write-Output "Connect to SharePoint Online"
Write-Output "---------------------"

$pnpConnected = $false
try {
    $VerbosePreference = "SilentlyContinue"
    Connect-PnPOnline -Url $SiteUrl -ManagedIdentity -ErrorAction Stop
    $VerbosePreference = "Continue"
    $pnpConnected = $true
    Write-Output "Connected with the managed identity."
}
catch {
    $VerbosePreference = "Continue"
    $connectErrorMessage = "$_"
    if ($connectErrorMessage -match 'managed identity|no token|Identity not found') {
        Write-Error "Could not get a token via the system-assigned managed identity. Verify that the managed identity is enabled on this Azure Automation account. Error: $connectErrorMessage" -ErrorAction Continue
        throw "Managed identity token acquisition failed"
    }
    Write-Error "Could not connect to SharePoint Online site '$SiteUrl'. Error: $connectErrorMessage" -ErrorAction Continue
    throw
}
#endregion Connect Part

########################################################
#region     StatusQuo & Preflight-Check Part
########################################################
Write-Output ""
Write-Output "Current permissions of the app on the site"
Write-Output "---------------------"

try {
    $currentPermissions = @(Get-AppSitePermission -ApplicationId $AppId)
}
catch {
    Write-PnPErrorAndThrow -Activity "read the app permissions of '$SiteUrl'" -ErrorRecord $_
}

Write-Output "Site collection: $SiteUrl"
Write-Output "App ID: $AppId"
Write-AppSitePermission -Permissions $currentPermissions

# Resolve a display name for a new permission. The app's name is read from Entra ID; if that is
# not possible, the App ID is used so the permission can still be recognized.
if ($Action -eq "Add" -and $currentPermissions.Count -eq 0 -and [string]::IsNullOrWhiteSpace($DisplayName)) {
    try {
        $servicePrincipal = Invoke-PnPGraphMethod -Url "v1.0/servicePrincipals(appId='$AppId')?`$select=displayName" -Method Get -ErrorAction Stop
        $DisplayName = "$($servicePrincipal.displayName)"
    }
    catch {
        Write-RjRbLog -Message "Could not read the app name from Entra ID, the App ID is used as display name: $_" -Verbose
    }
    if ([string]::IsNullOrWhiteSpace($DisplayName)) {
        $DisplayName = $AppId
    }
}
#endregion StatusQuo & Preflight-Check Part

########################################################
#region     Main Part
########################################################
Write-Output ""
Write-Output "$Action permission"
Write-Output "---------------------"

$changed = $false

if ($Action -eq "Add") {
    if ($currentPermissions.Count -eq 0) {
        try {
            Grant-PnPEntraIDAppSitePermission -AppId $AppId -DisplayName $DisplayName -Site $SiteUrl -Permissions $Permission -ErrorAction Stop | Out-Null
            Write-Output "Granted '$Permission' to '$DisplayName' ($AppId)."
            $changed = $true
        }
        catch {
            $grantError = $_
            # The Graph create call documents only read and write for new permissions. If the
            # direct grant of Manage or FullControl is rejected as a bad request, grant Write
            # first and raise it to the requested level with an update, which accepts all levels.
            if ($Permission -in @("Manage", "FullControl") -and "$grantError" -match '400|BadRequest|invalidRequest|Invalid') {
                Write-RjRbLog -Message "Direct grant of '$Permission' was rejected, granting 'Write' and updating it to '$Permission': $grantError" -Verbose
                try {
                    $newPermission = Grant-PnPEntraIDAppSitePermission -AppId $AppId -DisplayName $DisplayName -Site $SiteUrl -Permissions Write -ErrorAction Stop
                    $newPermissionId = "$($newPermission.Id)"
                    if ([string]::IsNullOrWhiteSpace($newPermissionId)) {
                        $newPermissionId = (@(Get-AppSitePermission -ApplicationId $AppId) | Select-Object -First 1).PermissionId
                    }
                    Set-PnPEntraIDAppSitePermission -PermissionId $newPermissionId -Site $SiteUrl -Permissions $Permission -ErrorAction Stop | Out-Null
                    Write-Output "Granted '$Permission' to '$DisplayName' ($AppId)."
                    $changed = $true
                }
                catch {
                    Write-PnPErrorAndThrow -Activity "grant '$Permission' to app '$AppId' on '$SiteUrl'" -ErrorRecord $_
                }
            }
            else {
                Write-PnPErrorAndThrow -Activity "grant '$Permission' to app '$AppId' on '$SiteUrl'" -ErrorRecord $grantError
            }
        }
    }
    else {
        if ($currentPermissions.Count -gt 1) {
            Write-Output "The app has $($currentPermissions.Count) permissions on this site. All of them are set to '$Permission'."
        }
        foreach ($entry in $currentPermissions) {
            $currentRoles = @("$($entry.Roles)" -split ',\s*' | Where-Object { $_ })
            if ($currentRoles.Count -eq 1 -and $currentRoles[0] -eq $Permission) {
                Write-Output "The app already has '$Permission' (Permission ID: $($entry.PermissionId)). Nothing to change."
                continue
            }
            try {
                Set-PnPEntraIDAppSitePermission -PermissionId $entry.PermissionId -Site $SiteUrl -Permissions $Permission -ErrorAction Stop | Out-Null
                Write-Output "Changed the permission from '$($entry.Roles)' to '$Permission' (Permission ID: $($entry.PermissionId))."
                $changed = $true
            }
            catch {
                Write-PnPErrorAndThrow -Activity "change permission '$($entry.PermissionId)' of app '$AppId' to '$Permission' on '$SiteUrl'" -ErrorRecord $_
            }
        }
    }
}
else {
    if ($currentPermissions.Count -eq 0) {
        Write-Output "The app has no permission on this site collection. Nothing to remove."
    }
    foreach ($entry in $currentPermissions) {
        try {
            Revoke-PnPEntraIDAppSitePermission -PermissionId $entry.PermissionId -Site $SiteUrl -ErrorAction Stop | Out-Null
            Write-Output "Removed '$($entry.Roles)' of '$($entry.DisplayName)' (Permission ID: $($entry.PermissionId))."
            $changed = $true
        }
        catch {
            Write-PnPErrorAndThrow -Activity "remove permission '$($entry.PermissionId)' of app '$AppId' from '$SiteUrl'" -ErrorRecord $_
        }
    }
}

if ($changed) {
    Write-Output ""
    Write-Output "Permissions of the app after the change"
    Write-Output "---------------------"
    try {
        Write-AppSitePermission -Permissions @(Get-AppSitePermission -ApplicationId $AppId)
    }
    catch {
        Write-RjRbLog -Message "The change was made, but the permissions could not be read again: $_" -Verbose
        Write-Output "The change was made, but the permissions could not be read again."
    }
}
#endregion Main Part

########################################################
#region     Cleanup
########################################################
if ($pnpConnected) {
    try {
        Disconnect-PnPOnline -ErrorAction Stop
    }
    catch {
        Write-RjRbLog -Message "Failed to disconnect from SharePoint Online cleanly: $($_.Exception.Message)" -Verbose
    }
}

Write-Output ""
Write-Output "Done!"
#endregion Cleanup
