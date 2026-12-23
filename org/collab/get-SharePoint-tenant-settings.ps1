<#
    .SYNOPSIS
    List the SharePoint and OneDrive tenant settings

    .DESCRIPTION
    Lists all SharePoint Online and OneDrive tenant settings as returned by Get-PnPTenant. The settings are grouped into categories such as general, sharing, access and security, information protection, storage and versioning, OneDrive and sync, Copilot and AI, and features and display. Nothing is changed.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "CallerName": {
                "Hide": true
            }
        }
    }
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }
#Requires -Modules @{ModuleName = "PnP.PowerShell"; ModuleVersion = "3.4.1" }

param(
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

########################################################
#region     Function Definitions
########################################################

# Turns a property value into readable text: enums by name, lists comma-separated, dates in ISO format,
# nested objects (e.g. DefaultContentCenterSite) as compact JSON.
function Format-TenantSettingValue {
    param(
        $Value
    )
    if ($null -eq $Value) { return "(empty)" }
    if ($Value -is [datetime]) { return $Value.ToString("yyyy-MM-dd HH:mm:ss") }
    if ($Value -is [string]) {
        if ($Value -eq "") { return "(empty)" }
        return $Value
    }
    if ($Value -is [enum] -or $Value -is [bool] -or $Value -is [guid] -or $Value.GetType().IsPrimitive -or $Value -is [decimal]) {
        return [string]$Value
    }
    if ($Value -is [System.Collections.IDictionary]) {
        if ($Value.Count -eq 0) { return "(empty)" }
        return ($Value | ConvertTo-Json -Compress -Depth 3)
    }
    if ($Value -is [System.Collections.IEnumerable]) {
        $items = @($Value | ForEach-Object { Format-TenantSettingValue -Value $_ } | Where-Object { $_ -ne "(empty)" })
        if ($items.Count -eq 0) { return "(empty)" }
        return ($items -join ", ")
    }
    try {
        return ($Value | ConvertTo-Json -Compress -Depth 3 -ErrorAction Stop)
    }
    catch {
        return [string]$Value
    }
}

#endregion

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

#endregion

########################################################
#region     Connect Part
########################################################

Write-Output ""
Write-Output "Connect to SharePoint Online"
Write-Output "---------------------"

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph using the managed identity. Ensure the managed identity of the Automation account is enabled and has the required Graph permissions (see .permissions.json). Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "Could not connect to Microsoft Graph"
}

# The SharePoint admin center URL is derived from the URL of the tenant root site
$sharePointAdminUrl = $null
try {
    $rootSite = Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/sites/root?`$select=webUrl" -ErrorAction Stop
    $sharePointAdminUrl = $rootSite["webUrl"]
}
catch {
    Write-Error "Failed to read the tenant root site from Microsoft Graph (/sites/root) to find the SharePoint admin center URL. The managed identity needs the 'Sites.Read.All' Microsoft Graph application permission. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "Could not find the SharePoint admin center URL"
}

if ([string]::IsNullOrWhiteSpace($sharePointAdminUrl)) {
    Write-Error "The SharePoint admin center URL could not be found from the tenant root site (Microsoft Graph /sites/root)." -ErrorAction Continue
    throw "Could not find the SharePoint admin center URL"
}
$sharePointAdminUrl = "https://" + ([uri]$sharePointAdminUrl).Host.Replace(".sharepoint.com", "-admin.sharepoint.com")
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

#endregion

########################################################
#region     Main Part
########################################################

Write-Output ""
Write-Output "Read tenant settings"
Write-Output "---------------------"

try {
    $tenant = Get-PnPTenant -ErrorAction Stop
}
catch {
    Write-Error "The tenant settings could not be read with Get-PnPTenant. The managed identity needs the 'Sites.FullControl.All' application permission on the Office 365 SharePoint Online API. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "Tenant settings could not be read"
}

if (-not $tenant) {
    Write-Error "Get-PnPTenant returned no settings." -ErrorAction Continue
    throw "Tenant settings could not be read"
}

# Category of each known property. Properties that are not listed here (e.g. added by a newer
# PnP.PowerShell version or internal flight flags) are shown under "Other", so no setting is ever left out.
$categoryMap = [ordered]@{
    "General"                = @(
        "RootSiteUrl", "CompatibilityRange", "IsMultiGeo", "DefaultLanguageForSiteCreation", "SelfServiceSiteCreationDisabled",
        "DisplayStartASiteOption", "StartASiteFormUrl", "NoAccessRedirectUrl", "ArchiveRedirectUrl", "OrgNewsSiteUrl",
        "AllowClassicPublishingSiteCreation", "ExternalServicesEnabled", "AllOrganizationSecurityGroupId",
        "RestrictedSharePointLicense", "EnableDirectToCustomerBilling"
    )
    "Sharing"                = @(
        "SharingCapability", "CoreSharingCapability", "OneDriveSharingCapability", "CoreLoopSharingCapability",
        "OneDriveLoopSharingCapability", "SharingDomainRestrictionMode", "SharingAllowedDomainList", "SharingBlockedDomainList",
        "DefaultSharingLinkType", "DefaultLinkPermission", "CoreDefaultShareLinkScope", "CoreDefaultShareLinkRole",
        "CoreDefaultLinkToExistingAccess", "OneDriveDefaultShareLinkScope", "OneDriveDefaultShareLinkRole",
        "OneDriveDefaultLinkToExistingAccess", "CoreLoopDefaultSharingLinkScope", "CoreLoopDefaultSharingLinkRole",
        "OneDriveLoopDefaultSharingLinkScope", "OneDriveLoopDefaultSharingLinkRole", "FileAnonymousLinkType",
        "FolderAnonymousLinkType", "RequireAnonymousLinksExpireInDays", "CoreAnyoneSharingLinkMaxExpirationInDays",
        "CoreAnyoneSharingLinkRecommendedExpirationInDays", "OneDriveAnyoneSharingLinkMaxExpirationInDays",
        "OneDriveAnyoneSharingLinkRecommendedExpirationInDays", "CoreOrganizationSharingLinkMaxExpirationInDays",
        "CoreOrganizationSharingLinkRecommendedExpirationInDays", "OneDriveOrganizationSharingLinkMaxExpirationInDays",
        "OneDriveOrganizationSharingLinkRecommendedExpirationInDays", "AnyoneLinkTrackUsers", "ExternalUserExpirationRequired",
        "ExternalUserExpireInDays", "PreventExternalUsersFromResharing", "RequireAcceptingAccountMatchInvitedAccount",
        "EmailAttestationEnabled", "EmailAttestationRequired", "EmailAttestationReAuthDays", "EnableAzureADB2BIntegration",
        "AllowGuestUserShareToUsersNotInSiteCollection", "ShowPeoplePickerSuggestionsForGuestUsers",
        "CoreBlockGuestsAsSiteAdmin", "OneDriveBlockGuestsAsSiteAdmin", "GuestSharingGroupAllowListInTenant",
        "GuestSharingGroupAllowListInTenantByPrincipalIdentity", "WhoCanShareAllowListInTenant",
        "WhoCanShareAllowListInTenantByPrincipalIdentity", "WhoCanShareAnonymousAllowList",
        "WhoCanShareAuthenticatedGuestAllowList", "RestrictExternalSharing", "RestrictExternalSharingForAgents",
        "EnableAgentWorkerSharingDisclaimer", "CoreRequestFilesLinkEnabled", "CoreRequestFilesLinkExpirationInDays",
        "OneDriveRequestFilesLinkEnabled", "OneDriveRequestFilesLinkExpirationInDays", "BccExternalSharingInvitations",
        "BccExternalSharingInvitationsList", "NotifyOwnersWhenItemsReshared", "NotifyOwnersWhenInvitationsAccepted",
        "OwnerAnonymousNotification", "AllowCommentsTextOnEmailEnabled", "IncludeAtAGlanceInShareEmails",
        "AddressbarLinkPermission", "CustomizedExternalSharingServiceUrl", "ShowEveryoneClaim", "ShowAllUsersClaim",
        "ShowEveryoneExceptExternalUsersClaim", "AllowEveryoneExceptExternalUsersClaimInPrivateSite",
        "SearchResolveExactEmailOrUPN", "UseFindPeopleInPeoplePicker", "AppOnlyBypassPeoplePickerPolicies",
        "SignInAccelerationDomain", "EnableGuestSignInAcceleration"
    )
    "Access and security"    = @(
        "ConditionalAccessPolicy", "ConditionalAccessPolicyErrorHelpLink", "AllowDownloadingNonWebViewableFiles", "AllowEditing",
        "LimitedAccessFileType", "ApplyAppEnforcedRestrictionsToAdHocRecipients", "BlockAccessOnUnmanagedDevices",
        "AllowLimitedAccessOnUnmanagedDevices", "AllowAppsBypassOfUnmanagedDevicePolicy",
        "BlockDownloadOfAllFilesForGuests", "BlockDownloadOfAllFilesOnUnmanagedDevices",
        "BlockDownloadOfViewableFilesForGuests", "BlockDownloadOfViewableFilesOnUnmanagedDevices",
        "BlockDownloadLinksFileType", "BlockDownloadFileTypePolicy", "BlockDownloadFileTypeIds",
        "ExcludedBlockDownloadGroupIds", "BlockAppAccessWithAuthenticationContext", "AuthContextResilienceMode",
        "IPAddressEnforcement", "IPAddressAllowList", "IPAddressWACTokenLifetime", "LegacyAuthProtocolsEnabled",
        "LegacyBrowserAuthProtocolsEnabled", "AllowLegacyAuthProtocolsEnabledSetting",
        "AllowLegacyBrowserAuthProtocolsEnabledSetting", "OfficeClientADALDisabled", "DisableCustomAppAuthentication",
        "SiteOwnerManageLegacyServicePrincipalEnabled", "IsEnableAppAuthPopUpEnabled", "UsePersistentCookiesForExplorerView",
        "EnforceRequestDigest", "ReduceTempTokenLifetimeEnabled", "ReduceTempTokenLifetimeValue", "TlsTokenBindingPolicyValue",
        "RestrictResourceAccountAccess", "EnableTenantRestrictionsInsights", "EnableMinimumVersionRequirement",
        "DisallowInfectedFileDownload", "PermissiveBrowserFileHandlingOverride", "ContentSecurityPolicyEnforcement",
        "ContentSecurityPolicyConfigSynced", "ResyncContentSecurityPolicyConfigurationEntries",
        "DelayContentSecurityPolicyEnforcement", "CustomScriptsRestrictMode", "DelayDenyAddAndCustomizePagesEnforcement",
        "DelayDenyAddAndCustomizePagesEnforcementOnClassicPublishingSites",
        "AllowWebPropertyBagUpdateWhenDenyAddAndCustomizePagesIsEnabled", "ClassicPagesRestrictMode",
        "EnableRestrictedAccessControl", "RestrictedAccessControl", "RestrictedAccessControlforSitesErrorHelpLink",
        "RestrictedAccessControlForOneDriveErrorHelpLink", "AllowSharingOutsideRestrictedAccessControlGroups",
        "DelegateRestrictedAccessControlConfiguration", "DelegateRestrictedContentDiscoveryConfiguration",
        "ExemptNativeUsersFromTenantLevelRestrictedAccessControl", "AllowSelectSecurityGroupsInSPSitesList",
        "DenySelectSecurityGroupsInSPSitesList", "AllowSelectSGsInODBListInTenant", "DenySelectSGsInODBListInTenant"
    )
    "Information protection" = @(
        "EnableAIPIntegration", "EnableMipSiteLabel", "EnableSensitivityLabelForPDF", "EnableSensitivityLabelForOneNote",
        "EnableSensitivityLabelForVideoFiles", "MarkNewFilesSensitiveByDefault", "MarkAllFilesAsSensitiveByDefault",
        "DisableDocumentLibraryDefaultLabeling", "AllowSensitivityLabelOnRecords", "ExtendPermissionsToUnprotectedFiles",
        "BlockSendLabelMismatchEmail", "LabelMismatchEmailHelpLink", "AllowFilesWithKeepLabelToBeDeletedSPO",
        "AllowFilesWithKeepLabelToBeDeletedODB", "InformationBarriersSuspension", "IBImplicitGroupBased",
        "AppBypassInformationBarriers", "AppAccessInformationBarriersAllowList", "DefaultOneDriveInformationBarrierMode",
        "ShowPeoplePickerGroupSuggestionsForIB", "MassDeleteNotificationDisabled", "MassDeleteNotificationDisabledForSPO",
        "MassDeleteNotificationDisabledForODB", "SiteOwnersCanAccessMissingContent"
    )
    "Storage and versioning" = @(
        "StorageQuota", "StorageQuotaAllocated", "ResourceQuota", "ResourceQuotaAllocated", "OneDriveStorageQuota",
        "BonusStorageQuotaMB", "M365SharePointStorageEnabled", "M365AdditionalStorageSPOEnabled", "RecycleBinRetentionPeriod",
        "MajorVersionLimit", "ExpireVersionsAfterDays", "EnableAutoExpirationVersionTrim", "VersionPolicyFileTypeOverride",
        "DisableOutlookPSTVersionTrimming", "EnableSiteArchive", "AllowFileArchive", "AllowFileArchiveOnNewSitesByDefault",
        "ArchivedFileStorageUsageMB"
    )
    "OneDrive and sync"      = @(
        "ODBMembersCanShare", "ODBAccessRequests", "OneDriveForGuestsEnabled", "OrphanedPersonalSitesRetentionPeriod",
        "UnlicensedOneDriveAccountsActiveStoragePeriod", "RestrictedOneDriveLicense", "ProvisionSharedWithEveryoneFolder",
        "NotificationsInOneDriveForBusinessEnabled", "DisableAddToOneDrive", "BlockUserInfoVisibility",
        "BlockUserInfoVisibilityInOneDrive", "BlockUserInfoVisibilityInSharePoint", "AllowOverrideForBlockUserInfoVisibility",
        "HideSyncButtonOnODB", "HideSyncButtonOnDocLib", "BlockMacSync", "IsUnmanagedSyncClientForTenantRestricted",
        "ShowOpenInDesktopOptionForSyncedFiles", "ViewInFileExplorerEnabled", "SyncPrivacyProfileProperties"
    )
    "Copilot and AI"         = @(
        "CopilotSearchOptIn", "KnowledgeAgentEnabled", "KnowledgeAgentScopeMode", "KnowledgeAgentSelectedSitesList",
        "AIBuilderEnabled", "AIBuilderDefaultPowerAppsEnvironment", "DocumentUnderstandingEnabled",
        "DocumentUnderstandingEnabledInContentCenter", "PrebuiltEnabled", "PrebuiltEnabledInContentCenter",
        "AutofillColumnsEnabled", "AutofillColumnsCustomModelEnabled", "ImageTaggingOption", "TaxonomyTaggingEnabled",
        "TranslationEnabled", "MachineLearningCaptureEnabled", "HasIntelligentContentServicesCapability",
        "HasTopicExperiencesCapability", "DataverseUsageConsentEnabled", "ESignatureEnabled", "DefaultContentCenterSite",
        "MediaTranscription", "MediaTranscriptionAutomaticFeatures", "IsDataAccessInCardDesignerEnabled"
    )
    "Features and display"   = @(
        "CommentsOnSitePagesDisabled", "SocialBarOnSitePagesDisabled", "CommentsOnFilesDisabled", "CommentsOnListItemsDisabled",
        "ViewersCanCommentOnMediaDisabled", "EnableMediaReactions", "DisplayNamesOfFileViewers", "DisplayNamesOfFileViewersInSpo",
        "NotificationsInSharePointEnabled", "EnableNotificationsSubscriptions", "StopAlerts", "EnableAutoNewsDigest",
        "IsFluidEnabled", "IsLoopEnabled", "IsCollabMeetingNotesFluidEnabled", "IsWBFluidEnabled",
        "AllowAnonymousMeetingParticipantsToAccessWhiteboards", "DisablePersonalListCreation", "DisabledModernListTemplateIds",
        "DisabledWebPartIds", "DisabledAdaptiveCardExtensionIds", "DisableSpfxTopBottomPlaceholdersInElevatedContent",
        "DisableSpacesActivation", "DisableBackToClassic", "DisableReportProblemDialog", "DisableSharePointStoreAccess",
        "SharePointAddInsDisabled", "SharePointAddInsBlocked", "Workflow2010Disabled", "Workflows2013State",
        "StopNew2010Workflows", "StopNew2013Workflows", "BusinessConnectivityServiceDisabled", "PublicCdnEnabled",
        "PublicCdnAllowedFileTypes", "PublicCdnOrigins", "PublicCdnOriginParsed", "SpecialCharactersStateInFileFolderNames",
        "FilePickerExternalImageSearchEnabled", "MobileFriendlyUrlEnabledInTenant", "EnablePromotedFileHandlers",
        "FilePreviewAllowedDomainList", "IsFilePreviewDomainRestrictionEnabled", "StreamLaunchConfig",
        "EnableDiscoverableByOrganizationForVideos", "DisableTeamsMeetingRecordingDeletedNotification",
        "DisableVivaConnectionsAnalytics", "IsAppBarTemporarilyDisabled", "HideDefaultThemes", "AmplifyAdminSettings",
        "ContentTypeSyncSiteTemplatesList"
    )
}

$categoryByProperty = @{}
foreach ($categoryName in $categoryMap.Keys) {
    foreach ($propertyName in $categoryMap[$categoryName]) { $categoryByProperty[$propertyName] = $categoryName }
}
$categoryOrder = @($categoryMap.Keys) + "Other"

$rows = foreach ($property in $tenant.PSObject.Properties) {
    $propertyCategory = if ($categoryByProperty.ContainsKey($property.Name)) { $categoryByProperty[$property.Name] } else { "Other" }
    [PSCustomObject]@{
        Category = $propertyCategory
        Setting  = $property.Name
        Value    = Format-TenantSettingValue -Value $property.Value
    }
}

$rows = @($rows | Sort-Object -Property @{ Expression = { $categoryOrder.IndexOf($_.Category) } }, Setting)

Write-Output "Root site: $($tenant.RootSiteUrl)"
Write-Output "Sharing (SharePoint / OneDrive): $($tenant.SharingCapability) / $($tenant.OneDriveSharingCapability)"
Write-Output "Tenant storage quota: $([math]::Round([double]$tenant.StorageQuota / 1024, 2)) GB"
Write-Output "Default OneDrive storage quota: $([math]::Round([double]$tenant.OneDriveStorageQuota / 1024, 2)) GB"
Write-Output "Settings listed: $($rows.Count)"

foreach ($categoryName in $categoryOrder) {
    $categoryRows = @($rows | Where-Object { $_.Category -eq $categoryName })
    if ($categoryRows.Count -eq 0) { continue }
    Write-Output ""
    Write-Output $categoryName
    Write-Output "---------------------"
    $categoryRows | Select-Object -Property Setting, Value | Format-Table -AutoSize -Wrap | Out-String -Width 4096 | Write-Output
}

Write-Output "Storage quota values are in MB. Setting names match the properties of Get-PnPTenant and the parameters of Set-PnPTenant."

#endregion

########################################################
#region     Structured Output (Output Data)
########################################################

# Emitted last so the table is not interleaved with the progress output.
Write-Output ""
Write-Output ([PSCustomObject]@{ RjTableTitle = "Tenant settings" })
Write-Output $rows

#endregion

########################################################
#region     Cleanup
########################################################

try {
    Disconnect-PnPOnline -ErrorAction SilentlyContinue
}
catch {
    Write-RjRbLog -Message "Disconnect-PnPOnline failed: $($_.Exception.Message)" -Verbose
}

try {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
}
catch {
    Write-RjRbLog -Message "Disconnect-MgGraph failed: $($_.Exception.Message)" -Verbose
}

Write-Output ""
Write-Output "Done."

#endregion
