<#
	.SYNOPSIS
	List the settings of a SharePoint site collection

	.DESCRIPTION
	Lists all settings of a SharePoint site collection or OneDrive, given by its URL, as returned by Get-PnPTenantSite. The settings are grouped into categories such as general, sharing, access and security, storage and versioning. Nothing is changed.

	.PARAMETER SiteUrl
	Full URL of the site collection or OneDrive, e.g. https://contoso.sharepoint.com/sites/project.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"SiteUrl": {
				"DisplayName": "Site URL"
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

$SiteUrl = $SiteUrl.Trim().TrimEnd('/')
if ($SiteUrl -notmatch '^https://[a-zA-Z0-9-]+(-my)?\.sharepoint\.com(/.*)?$') {
    Write-Error "'$SiteUrl' is not a valid SharePoint URL. Expected the full URL of a site collection, e.g. https://contoso.sharepoint.com/sites/project." -ErrorAction Continue
    throw "Invalid SiteUrl"
}
if ($SiteUrl -match '-admin\.sharepoint\.com') {
    Write-Error "'$SiteUrl' is the SharePoint admin center. Provide the URL of the site collection that should be listed." -ErrorAction Continue
    throw "Invalid SiteUrl"
}

#endregion Parameter Validation

########################################################
#region     Function Definitions
########################################################

# Turns a property value into readable text: enums by name, lists comma-separated, dates in ISO format.
function Format-SiteSettingValue {
    param(
        $Value
    )
    if ($null -eq $Value) { return "(empty)" }
    if ($Value -is [datetime]) { return $Value.ToString("yyyy-MM-dd HH:mm:ss") }
    if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string]) {
        $items = @($Value | ForEach-Object { [string]$_ } | Where-Object { $_ -ne "" })
        if ($items.Count -eq 0) { return "(empty)" }
        return ($items -join ", ")
    }
    $text = [string]$Value
    if ($text -eq "") { return "(empty)" }
    return $text
}

#endregion Function Definitions

########################################################
#region     Connect Part
########################################################

Write-Output ""
Write-Output "Connect to SharePoint Online"
Write-Output "---------------------"

# The admin center URL is derived from the site URL itself, so no Graph call is needed.
$tenantHost = ([uri]$SiteUrl).Host -replace '-my\.sharepoint\.com$', '.sharepoint.com'
$sharePointAdminUrl = "https://" + $tenantHost.Replace(".sharepoint.com", "-admin.sharepoint.com")
Write-RjRbLog -Message "SharePointAdminUrl: $sharePointAdminUrl" -Verbose

try {
    $VerbosePreference = "SilentlyContinue"
    Connect-PnPOnline -Url $sharePointAdminUrl -ManagedIdentity -ErrorAction Stop
    $VerbosePreference = "Continue"
    Write-Output "Connected to $sharePointAdminUrl"
}
catch {
    $VerbosePreference = "Continue"
    Write-Error "Failed to connect to the SharePoint admin center '$sharePointAdminUrl'. The managed identity needs the 'Sites.FullControl.All' application permission on the Office 365 SharePoint Online API (AppId 00000003-0000-0ff1-ce00-000000000000). Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "Could not connect to SharePoint Online"
}

#endregion Connect Part

########################################################
#region     Data Collection
########################################################

Write-Output ""
Write-Output "Read site collection settings"
Write-Output "---------------------"

try {
    $site = Get-PnPTenantSite -Identity $SiteUrl -Detailed -ErrorAction Stop
}
catch {
    Write-Error "Site collection '$SiteUrl' was not found or cannot be read. Check the URL - it must point to the root of a site collection or OneDrive, not to a subsite or library. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "Site collection not found"
}

if (-not $site) {
    Write-Error "Site collection '$SiteUrl' was not found." -ErrorAction Continue
    throw "Site collection not found"
}

# Category of each known property. Properties that are not listed here (e.g. added by a newer
# PnP.PowerShell version) are shown under "Other", so no setting is ever left out.
$categoryMap = [ordered]@{
    "General"                = @(
        "Title", "Url", "Description", "Template", "Status", "LockState", "LockIssue", "LockReason", "ArchiveStatus",
        "SiteId", "GroupId", "RelatedGroupId", "HubSiteId", "IsHubSite", "IsTeamsConnected", "IsTeamsChannelConnected",
        "TeamsChannelType", "Owner", "OwnerName", "OwnerEmail", "OwnerLoginName", "IsGroupOwnerSiteAdmin",
        "SetOwnerWithoutUpdatingSecondaryAdmin", "LocaleId", "CompatibilityLevel", "WebsCount", "LastContentModifiedDate",
        "RestrictedToGeo", "RestrictedToRegion"
    )
    "Sharing"                = @(
        "SharingCapability", "SiteDefinedSharingCapability", "OverrideSharingCapability", "SharingDomainRestrictionMode",
        "SharingAllowedDomainList", "SharingBlockedDomainList", "DefaultSharingLinkType", "DefaultLinkPermission",
        "DefaultLinkToExistingAccess", "DefaultShareLinkScope", "DefaultShareLinkRole", "DefaultMainLinkScope",
        "LoopDefaultSharingLinkScope", "LoopDefaultSharingLinkRole", "DisableCompanyWideSharingLinks",
        "DisableSharingForNonOwnersStatus", "AnonymousLinkExpirationInDays", "OverrideTenantAnonymousLinkExpirationPolicy",
        "ExternalUserExpirationInDays", "OverrideTenantExternalUserExpirationPolicy",
        "OrganizationSharingLinkRecommendedExpirationInDays", "OrganizationSharingLinkMaxExpirationInDays",
        "OverrideTenantOrganizationSharingLinkExpirationPolicy", "ShowPeoplePickerSuggestionsForGuestUsers",
        "RequestFilesLinkEnabled", "RequestFilesLinkExpirationInDays", "OverrideBlockUserInfoVisibility"
    )
    "Access and security"    = @(
        "ConditionalAccessPolicy", "AuthenticationContextName", "AllowDownloadingNonWebViewableFiles", "AllowEditing",
        "LimitedAccessFileType", "ReadOnlyForUnmanagedDevices", "BlockDownloadLinksFileType", "SensitivityLabel",
        "InformationBarrierMode", "InformationBarrierSegments", "InformationSegment", "RestrictedAccessControl",
        "RestrictedAccessControlGroups", "RestrictContentOrgWideSearch", "RestrictedContentDiscoveryForCopilotAndAgents",
        "RestrictedContentDiscoveryforCopilotAndAgents", "IsAuthoritative", "HasHolds", "ProtectionLevelName",
        "DenyAddAndCustomizePages", "AllowWebPropertyBagUpdateWhenDenyAddAndCustomizePagesIsEnabled",
        "SandboxedCodeActivationCapability", "DisableAppViews", "DisableFlows", "PWAEnabled", "AllowSelfServiceUpgrade",
        "MediaTranscription"
    )
    "Storage and versioning" = @(
        "StorageQuota", "StorageQuotaWarningLevel", "StorageQuotaType", "StorageUsageCurrent", "ResourceQuota",
        "ResourceQuotaWarningLevel", "ResourceUsageAverage", "ResourceUsageCurrent", "AllowFileArchive",
        "ArchivedFileDiskUsed", "InheritVersionPolicyFromTenant", "EnableAutoExpirationVersionTrim",
        "ExpireVersionsAfterDays", "MajorVersionLimit", "MajorWithMinorVersionsLimit", "VersionPolicyFileTypeOverride"
    )
    "Pages and display"      = @(
        "CommentsOnSitePagesDisabled", "SocialBarOnSitePagesDisabled", "HidePeoplePreviewingFiles",
        "HidePeopleWhoHaveListsOpen", "ListsShowHeaderAndNavigation"
    )
}

$categoryByProperty = @{}
foreach ($categoryName in $categoryMap.Keys) {
    foreach ($propertyName in $categoryMap[$categoryName]) { $categoryByProperty[$propertyName] = $categoryName }
}
$categoryOrder = @($categoryMap.Keys) + "Other"

# Properties ending in ToAdd/ToRemove only exist to change a list with Set-PnPTenantSite and are always empty when read.
$rows = foreach ($property in $site.PSObject.Properties) {
    if ($property.Name -match '(ToAdd|ToRemove)$') { continue }
    $propertyCategory = if ($categoryByProperty.ContainsKey($property.Name)) { $categoryByProperty[$property.Name] } else { "Other" }
    [PSCustomObject]@{
        Category = $propertyCategory
        Setting  = $property.Name
        Value    = Format-SiteSettingValue -Value $property.Value
    }
}

$rows = @($rows | Sort-Object -Property @{ Expression = { $categoryOrder.IndexOf($_.Category) } }, Setting)

Write-Output "Site: $($site.Url)"
Write-Output "Title: $($site.Title)"
Write-Output "Template: $($site.Template)"
Write-Output "Lock state: $($site.LockState)"
Write-Output "Storage used: $([math]::Round([double]$site.StorageUsageCurrent / 1024, 2)) GB of $([math]::Round([double]$site.StorageQuota / 1024, 2)) GB"
Write-Output "Settings listed: $($rows.Count)"

foreach ($categoryName in $categoryOrder) {
    $categoryRows = @($rows | Where-Object { $_.Category -eq $categoryName })
    if ($categoryRows.Count -eq 0) { continue }
    Write-Output ""
    Write-Output $categoryName
    Write-Output "---------------------"
    $categoryRows | Select-Object -Property Setting, Value | Format-Table -AutoSize -Wrap | Out-String -Width 4096 | Write-Output
}

Write-Output "Storage values are in MB. Setting names match the parameters of Get-PnPTenantSite and Set-PnPTenantSite."

#endregion Data Collection

########################################################
#region     Structured Output (Output Data)
########################################################

# Emitted last so the table is not interleaved with the progress output.
Write-Output ""
Write-Output ([PSCustomObject]@{ RjTableTitle = "Site collection settings" })
Write-Output $rows

#endregion Structured Output (Output Data)

########################################################
#region     Cleanup
########################################################

try {
    Disconnect-PnPOnline -ErrorAction SilentlyContinue
}
catch {
    Write-RjRbLog -Message "Disconnect-PnPOnline failed: $($_.Exception.Message)" -Verbose
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
