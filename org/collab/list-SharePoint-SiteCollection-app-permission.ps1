<#
	.SYNOPSIS
	List the apps with Sites.Selected access to a site collection

	.DESCRIPTION
	Lists every Entra ID app that was granted access to one SharePoint site collection, as used by apps with the Sites.Selected permission. Each entry shows the display name stored with the permission, the App ID, the permission level and the permission ID. Nothing is changed.

	.PARAMETER SiteUrl
	Full URL of the site collection, e.g. https://contoso.sharepoint.com/sites/project.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"SiteUrl": {
				"DisplayName": "Site collection URL"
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
#endregion Parameter Validation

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
#region     Data Collection
########################################################
Write-Output ""
Write-Output "App permissions on the site collection"
Write-Output "---------------------"

try {
    $allPermissions = @(Get-PnPEntraIDAppSitePermission -Site $SiteUrl -ErrorAction Stop)
}
catch {
    $errorMessage = "$_"
    if ($errorMessage -match '401|403|Access denied|Unauthorized|Forbidden|accessDenied') {
        Write-Error "Access denied while reading the app permissions of '$SiteUrl'. The Automation account's managed identity needs the Microsoft Graph application permission 'Sites.FullControl.All' with admin consent. Error: $errorMessage" -ErrorAction Continue
        throw "Managed identity lacks permission to read app permissions of '$SiteUrl'"
    }
    elseif ($errorMessage -match '404|itemNotFound|not found|could not be found') {
        Write-Error "The site collection '$SiteUrl' could not be found. Verify the URL points to an existing site collection root (e.g. '/sites/...' or '/teams/...'). Error: $errorMessage" -ErrorAction Continue
        throw "Site collection '$SiteUrl' not found"
    }
    Write-Error "Failed to read the app permissions of '$SiteUrl'. Error: $errorMessage" -ErrorAction Continue
    throw "Failed to read app permissions"
}

# Get-PnPEntraIDAppSitePermission only fills Roles when a PermissionId is passed (Graph API
# limitation), so every permission is read once more by its ID.
$permissionRows = @()
foreach ($permissionEntry in $allPermissions) {
    $roles = "(could not be read)"
    try {
        $detail = Get-PnPEntraIDAppSitePermission -Site $SiteUrl -PermissionId $permissionEntry.Id -ErrorAction Stop
        $roles = @($detail.Roles) -join ", "
    }
    catch {
        Write-RjRbLog -Message "WARNING: Could not read the roles of permission '$($permissionEntry.Id)': $_" -Verbose
    }

    $apps = @($permissionEntry.Apps)
    if ($apps.Count -eq 0) {
        $apps = @([PSCustomObject]@{ DisplayName = "(unknown)"; Id = "" })
    }
    foreach ($app in $apps) {
        $permissionRows += [PSCustomObject]@{
            DisplayName  = "$($app.DisplayName)"
            AppId        = "$($app.Id)"
            Permission   = $roles
            PermissionId = "$($permissionEntry.Id)"
        }
    }
}
#endregion Data Collection

########################################################
#region     Data Processing
########################################################
$permissionRows = @($permissionRows | Sort-Object DisplayName)
if ($permissionRows.Count -eq 0) {
    Write-Output "No app has a permission on this site collection."
}
else {
    foreach ($row in $permissionRows) {
        Write-Output "$($row.DisplayName) ($($row.AppId)): $($row.Permission)"
    }
}

Write-Output ""
Write-Output "Summary"
Write-Output "---------------------"
Write-Output "Site collection: $SiteUrl"
Write-Output "App permissions: $($permissionRows.Count)"
#endregion Data Processing

########################################################
#region     Structured Output (Output Data)
########################################################
# Emitted last so the table is not interleaved with the console output; a marker is only written when rows follow it.
if ($permissionRows.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = "App permissions" })
    Write-Output $permissionRows
}
#endregion Structured Output (Output Data)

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
