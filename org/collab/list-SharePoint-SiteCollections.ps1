<#
    .SYNOPSIS
    List all SharePoint site collections of the tenant

    .DESCRIPTION
    Lists all SharePoint site collections of the tenant, as returned by Get-PnPTenantSite. Choose all sites, SharePoint sites only or OneDrives only. The run output shows the most important properties of every site, grouped into general, sharing, access and security, and storage. All properties of every site are offered as a CSV download link. Storage values are converted to GB. Owner email, sensitivity label and subsite count are only read when every site is read individually, which is optional because it takes much longer. Nothing is changed.

    .PARAMETER Scope
    Which sites are listed: all site collections and OneDrives, only SharePoint site collections or only OneDrives.

    .PARAMETER IncludeSiteDetails
    Read every site individually by its URL. Only then are OwnerEmail, OwnerName, OwnerLoginName, SensitivityLabel and WebsCount filled, because Get-PnPTenantSite does not return them when it lists all sites. This needs one call per site and takes much longer in large tenants.

    .PARAMETER CreateDownloadLink
    Upload all properties of all site collections as a CSV file and return a download link that expires after a few days.

    .PARAMETER ContainerName
    Storage container the report files are uploaded to. Set per runbook.

    .PARAMETER ResourceGroupName
    Resource group of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.ResourceGroup.

    .PARAMETER StorageAccountName
    Storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.StorageAccountName.

    .PARAMETER SubscriptionId
    Subscription ID of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.SubscriptionId; the subscription the managed identity signs in to is used when empty.

    .PARAMETER LinkExpiryDays
    Number of days a download link stays valid. Taken from the tenant setting RJReport.StorageAccount.LinkExpiryDays.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "Scope": {
                "DisplayName": "Sites to list",
                "SelectSimple": {
                    "SharePoint sites and OneDrives": "All",
                    "SharePoint sites only": "SharePoint",
                    "OneDrives only": "OneDrive"
                }
            },
            "IncludeSiteDetails": {
                "DisplayName": "Read owner email, sensitivity label and subsite count?",
                "SelectSimple": {
                    "No - list all sites in one call (fast)": false,
                    "Yes - read every site individually (slow in large tenants)": true
                }
            },
            "CreateDownloadLink": {
                "DisplayName": "Create a download link?",
                "SelectSimple": {
                    "Yes - upload all properties as CSV and return a download link": true,
                    "No - do not create a download link": false
                }
            },
            "ContainerName": {
                "Hide": true
            },
            "ResourceGroupName": {
                "Hide": true
            },
            "StorageAccountName": {
                "Hide": true
            },
            "SubscriptionId": {
                "Hide": true
            },
            "LinkExpiryDays": {
                "Hide": true
            },
            "CallerName": {
                "Hide": true
            }
        }
    }
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }
#Requires -Modules @{ModuleName = "PnP.PowerShell"; ModuleVersion = "3.4.1" }
#Requires -Modules @{ModuleName = "Az.Accounts"; ModuleVersion = "5.5.2" }

param(
    [ValidateSet("All", "SharePoint", "OneDrive")]
    [string]$Scope = "All",

    [bool]$IncludeSiteDetails = $false,

    [bool]$CreateDownloadLink = $true,

    [string]$ContainerName = "list-sharepoint-sitecollections",

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.ResourceGroup" } )]
    [string]$ResourceGroupName,

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.StorageAccountName" } )]
    [string]$StorageAccountName,

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.SubscriptionId" } )]
    [string]$SubscriptionId,

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.LinkExpiryDays" } )]
    [ValidateRange(1, 3650)]
    [int]$LinkExpiryDays = 6,

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

########################################################
#region     Function Definitions
########################################################

# Turns a property value into CSV text: enums by name, lists separated by "; ", dates in ISO format.
function Format-SitePropertyValue {
    param(
        $Value
    )
    if ($null -eq $Value) { return "" }
    if ($Value -is [datetime]) { return $Value.ToString("yyyy-MM-dd HH:mm:ss") }
    if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string]) {
        return (@($Value | ForEach-Object { [string]$_ } | Where-Object { $_ -ne "" }) -join "; ")
    }
    return [string]$Value
}

function ConvertFrom-MBToGB {
    param($Value)
    if ($null -eq $Value -or [string]$Value -eq "") { return $null }
    return [Math]::Round([double]$Value / 1024, 3)
}

function ConvertFrom-BytesToGB {
    param($Value)
    if ($null -eq $Value -or [string]$Value -eq "") { return $null }
    return [Math]::Round([double]$Value / 1GB, 3)
}

#endregion Function Definitions

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "Scope: $Scope" -Verbose
Write-RjRbLog -Message "IncludeSiteDetails: $IncludeSiteDetails" -Verbose
Write-RjRbLog -Message "CreateDownloadLink: $CreateDownloadLink" -Verbose
if ($CreateDownloadLink) {
    Write-RjRbLog -Message "ContainerName: $ContainerName" -Verbose
    Write-RjRbLog -Message "ResourceGroupName: $ResourceGroupName" -Verbose
    Write-RjRbLog -Message "StorageAccountName: $StorageAccountName" -Verbose
    Write-RjRbLog -Message "SubscriptionId: $SubscriptionId" -Verbose
    Write-RjRbLog -Message "LinkExpiryDays: $LinkExpiryDays" -Verbose
}

#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################

if ($CreateDownloadLink -and ((-not $ResourceGroupName) -or (-not $StorageAccountName))) {
    Write-Error "A target storage account is required to create a download link. Configure the RJReport.StorageAccount.* tenant settings in the runbook customization (https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) or start the runbook without a download link." -ErrorAction Continue
    throw "Missing storage account configuration (RJReport.StorageAccount.ResourceGroup / RJReport.StorageAccount.StorageAccountName)"
}

#endregion Parameter Validation

########################################################
#region     Connect Part
########################################################

Write-Output ""
Write-Output "Connect to SharePoint Online"
Write-Output "---------------------"

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
    Write-RjRbLog -Message "Connected to Microsoft Graph via managed identity." -Verbose
}
catch {
    Write-Error "Failed to connect to Microsoft Graph using the managed identity. Ensure the system-assigned managed identity of the Automation account is enabled. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw
}

try {
    $rootSite = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/sites/root?`$select=webUrl" -Method GET -ErrorAction Stop
    $rootHost = ([System.Uri]$rootSite.webUrl).Host
    $sharePointAdminUrl = "https://" + $rootHost.Replace(".sharepoint.com", "-admin.sharepoint.com")
}
catch {
    Write-Error "Could not determine the SharePoint admin URL via Microsoft Graph (/sites/root). The managed identity needs the Graph application permission 'Sites.Read.All'. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "SharePoint admin URL not discovered"
}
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
#region     Main Part
########################################################

Write-Output ""
Write-Output "Read site collections"
Write-Output "---------------------"

# -Detailed is not used on purpose: when all sites are listed it returns exactly the same values as without it
# (verified by comparing both outputs). Complete values are only returned when a site is read by its URL,
# which is what IncludeSiteDetails does below.
Write-Output "Retrieving site collections in scope '$Scope' (this can take several minutes in large tenants)..."
try {
    switch ($Scope) {
        "SharePoint" { $allSites = @(Get-PnPTenantSite -ErrorAction Stop) }
        "OneDrive" { $allSites = @(Get-PnPTenantSite -IncludeOneDriveSites -Filter "Url -like '-my.sharepoint.com/personal/'" -ErrorAction Stop) }
        default { $allSites = @(Get-PnPTenantSite -IncludeOneDriveSites -ErrorAction Stop) }
    }
}
catch {
    Write-Error "Failed to list the site collections with Get-PnPTenantSite. If this is an access-denied error, the managed identity lacks the 'Sites.FullControl.All' application permission on the Office 365 SharePoint Online API. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "Could not list site collections"
}

$allSites = @($allSites | Sort-Object -Property Url)
Write-Output "Site collections found: $($allSites.Count)"

# When all sites are listed, Get-PnPTenantSite leaves OwnerEmail, OwnerName, OwnerLoginName and SensitivityLabel
# empty and WebsCount at 0 (also with -Detailed). Only a call per site with -Identity fills them.
$detailFailedRows = @()
if ($IncludeSiteDetails -and $allSites.Count -gt 0) {
    Write-Output "Reading every site individually - this can take a while..."
    $detailedSites = [System.Collections.Generic.List[object]]::new()
    $siteIndex = 0
    foreach ($site in $allSites) {
        $siteIndex++
        try {
            $detailedSite = Get-PnPTenantSite -Identity $site.Url -ErrorAction Stop
            $detailedSites.Add($(if ($detailedSite) { $detailedSite } else { $site }))
        }
        catch {
            # Keep the listed values so the site is not missing from the report
            $detailedSites.Add($site)
            $detailFailedRows += [PSCustomObject]@{ Url = $site.Url; Error = $_.Exception.Message }
        }
        if ($siteIndex % 100 -eq 0) { Write-Output "  $siteIndex of $($allSites.Count) sites read" }
    }
    $allSites = @($detailedSites)
    Write-Output "  $siteIndex of $($allSites.Count) sites read"
    if ($detailFailedRows.Count -gt 0) {
        Write-Error "$($detailFailedRows.Count) site(s) could not be read individually. They are listed with the values of the overview; OwnerEmail and WebsCount stay empty for them. See the 'Sites that could not be read individually' table." -ErrorAction Continue
    }
}

# Category of each known property, in the same grouping as "Get SharePoint SiteCollection Settings".
# Properties that are not listed here (e.g. added by a newer PnP.PowerShell version) are added to the
# CSV file after the known ones, so no property is ever left out.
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

# Storage values are converted to GB; the column gets the suffix "GB" so the unit is obvious.
# Get-PnPTenantSite returns StorageQuota, StorageQuotaWarningLevel and StorageUsageCurrent in MB,
# ArchivedFileDiskUsed in bytes.
$storageInMB = @("StorageQuota", "StorageQuotaWarningLevel", "StorageUsageCurrent")
$storageInBytes = @("ArchivedFileDiskUsed")

# Column order of the CSV file: known properties by category, then all other properties alphabetically.
# Properties ending in ToAdd/ToRemove only exist to change a list with Set-PnPTenantSite and are always empty when read.
$knownProperties = @($categoryMap.Values | ForEach-Object { $_ })
$presentProperties = @($allSites | ForEach-Object { $_.PSObject.Properties.Name } | Where-Object { $_ -notmatch '(ToAdd|ToRemove)$' } | Select-Object -Unique)
$propertyOrder = @($knownProperties | Where-Object { $presentProperties -contains $_ }) + @($presentProperties | Where-Object { $knownProperties -notcontains $_ } | Sort-Object)

$exportRows = foreach ($site in $allSites) {
    $row = [ordered]@{}
    foreach ($propertyName in $propertyOrder) {
        $value = $site.$propertyName
        if ($storageInMB -contains $propertyName) {
            $row["$($propertyName)GB"] = ConvertFrom-MBToGB -Value $value
        }
        elseif ($storageInBytes -contains $propertyName) {
            $row["$($propertyName)GB"] = ConvertFrom-BytesToGB -Value $value
        }
        else {
            $row[$propertyName] = Format-SitePropertyValue -Value $value
        }
    }
    [PSCustomObject]$row
}
$exportRows = @($exportRows)

# Summary
$totalUsedGB = [Math]::Round((($allSites | ForEach-Object { [double]($_.StorageUsageCurrent ?? 0) } | Measure-Object -Sum).Sum ?? 0) / 1024, 2)
$totalArchivedGB = [Math]::Round((($allSites | ForEach-Object { [double]($_.ArchivedFileDiskUsed ?? 0) } | Measure-Object -Sum).Sum ?? 0) / 1GB, 2)
$archivedSites = @($allSites | Where-Object { -not ([string]::IsNullOrWhiteSpace([string]$_.ArchiveStatus) -or [string]$_.ArchiveStatus -eq "NotArchived") })

Write-Output "Scope: $Scope"
Write-Output "Site collections: $($allSites.Count)"
Write-Output "Storage used: $totalUsedGB GB"
Write-Output "Archived site collections: $($archivedSites.Count)"
Write-Output "Archived files (Microsoft 365 Archive): $totalArchivedGB GB"
Write-Output "Properties per site: $($propertyOrder.Count)"

if ($allSites.Count -gt 0) {
    Write-Output ""
    Write-Output "Site collections by template"
    Write-Output "---------------------"
    $allSites | Group-Object -Property Template | Sort-Object -Property Count -Descending |
        Select-Object -Property @{ Name = "Template"; Expression = { $_.Name } }, Count |
        Format-Table -AutoSize | Out-String -Width 4096 | Write-Output
}

#endregion Main Part

########################################################
#region     Report File Export / Download Link
########################################################

$tempDir = $null
if ($CreateDownloadLink) {
    Write-Output ""
    if ($exportRows.Count -gt 0) {
        $tempDir = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "SPOSiteCollections_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
        $csvPath = Join-Path -Path $tempDir -ChildPath "SPOSiteCollections-$Scope-$(Get-Date -Format 'yyyyMMdd-HHmmss').csv"
        $exportRows | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8

        Write-Output "Uploading all properties of all site collections to the storage account..."
        try {
            $uploadResults = Publish-RjRbFilesToStorageContainer `
                -FilePaths @($csvPath) `
                -ContainerName $ContainerName `
                -ResourceGroupName $ResourceGroupName `
                -StorageAccountName $StorageAccountName `
                -SubscriptionId $SubscriptionId `
                -LinkExpiryDays $LinkExpiryDays `
                -AddBlobNamePrefix $true
        }
        catch {
            Write-Error "Failed to upload the report file to storage account '$StorageAccountName': $($_.Exception.Message). The managed identity needs the 'Reader and Data Access' role on the storage account." -ErrorAction Continue
            throw
        }

        foreach ($uploadResult in $uploadResults) {
            Write-Output "Download link ($($uploadResult.BlobName)) - expires $($uploadResult.EndTime):"
            $uploadResult.SASLink | Out-String | Write-Output
        }
    }
    else {
        Write-Output "No site collections found - skipping the upload."
    }
}

#endregion Report File Export / Download Link

########################################################
#region     Structured Output (Output Data)
########################################################

# Only the most important properties are shown, grouped like in "Get SharePoint SiteCollection Settings".
# Every table starts with Title and Url so the rows can be matched across tables. Storage values are in GB.
# Owner holds the UPN for OneDrives and classic sites; for group sites it is empty and GroupId names the owner group.
# OwnerEmail, WebsCount and SensitivityLabel are only filled when every site is read individually, so they are
# only shown then. Without it they stay part of the CSV file.
$generalColumns = @("Title", "Url", "Template", "Status", "ArchiveStatus", "Owner")
if ($IncludeSiteDetails) { $generalColumns += @("OwnerEmail", "WebsCount") }
$accessColumns = @("Title", "Url")
if ($IncludeSiteDetails) { $accessColumns += "SensitivityLabel" }
$accessColumns += @("HasHolds", "RestrictContentOrgWideSearch")
$generalColumns += @(
    "LocaleId", "SiteId", "GroupId", "RelatedGroupId", "HubSiteId", "IsHubSite", "IsTeamsConnected",
    "IsTeamsChannelConnected", "TeamsChannelType"
)
$outputGroups = [ordered]@{
    "General"                = $generalColumns
    "Sharing"                = @("Title", "Url", "SharingCapability", "RequestFilesLinkEnabled")
    "Access and security"    = $accessColumns
    "Storage and versioning" = @(
        "Title", "Url", "StorageUsageCurrentGB", "StorageQuotaGB", "StorageQuotaWarningLevelGB", "AllowFileArchive",
        "ArchivedFileDiskUsedGB"
    )
}

# Emitted last so the tables are not interleaved with the progress output.
if ($exportRows.Count -gt 0) {
    foreach ($groupName in $outputGroups.Keys) {
        $columns = @($outputGroups[$groupName] | Where-Object { $exportRows[0].PSObject.Properties.Name -contains $_ })
        Write-Output ""
        Write-Output ([PSCustomObject]@{ RjTableTitle = "Site collections - $groupName" })
        Write-Output @($exportRows | Select-Object -Property $columns)
    }
}
else {
    Write-Output ""
    Write-Output "No site collections found."
}

if ($detailFailedRows.Count -gt 0) {
    Write-Output ""
    Write-Output ([PSCustomObject]@{ RjTableTitle = "Sites that could not be read individually" })
    Write-Output $detailFailedRows
}

#endregion Structured Output (Output Data)

########################################################
#region     Cleanup
########################################################

if ($tempDir -and (Test-Path -Path $tempDir)) {
    Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}

try {
    Disconnect-PnPOnline -ErrorAction SilentlyContinue
}
catch {
    Write-RjRbLog -Message "Disconnect-PnPOnline failed: $($_.Exception.Message)" -Verbose
}

Write-Output ""
Write-Output "Done."

#endregion Cleanup
