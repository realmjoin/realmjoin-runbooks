# List Sharepoint Sitecollections

List all SharePoint site collections of the tenant

## Detailed description
Lists all SharePoint site collections of the tenant, as returned by Get-PnPTenantSite. Choose all sites, SharePoint sites only or OneDrives only. The run output shows the most important properties of every site, grouped into general, sharing, access and security, and storage. All properties of every site are offered as a CSV download link. Storage values are converted to GB. Owner email, sensitivity label and subsite count are only read when every site is read individually, which is optional because it takes much longer. Nothing is changed.

## Where to find
Org \ Collab \ List Sharepoint Sitecollections

## Common use cases

- Get an inventory of all SharePoint site collections and OneDrives of the tenant, or of only one of them.
- Find sites by template, owner, sharing level, sensitivity label, hub or Teams connection.
- Compare the storage use and quota of all sites, including files archived with Microsoft 365 Archive.

## Parameter behaviour

- `Scope` selects the sites to list: SharePoint sites and OneDrives (default), SharePoint sites only, or OneDrives only.
- When all sites are listed, Get-PnPTenantSite leaves `OwnerEmail`, `OwnerName`, `OwnerLoginName` and `SensitivityLabel` empty and returns `0` for `WebsCount`, also with `-Detailed`. Choose *Read every site individually* to fill them. This calls Get-PnPTenantSite once per site and takes much longer in large tenants. Sites that cannot be read individually keep the values of the overview and are listed in a separate table.
- Nothing is changed. The runbook only reads the sites with Get-PnPTenantSite.
- A download link requires the `RJReport.StorageAccount.*` tenant settings.

## Output

The run output shows the number of sites, the total storage used and the number of sites per template.

The Output Data tab shows the most important properties of every site in four tables, grouped like in *Get SharePoint SiteCollection Settings*: General, Sharing, Access and security, and Storage and versioning. Every table starts with Title and Url.

- `Owner` holds the user principal name for OneDrives and classic sites. For group-connected sites it is empty; `GroupId` names the Microsoft 365 group that owns the site.
- `OwnerEmail`, `WebsCount` and `SensitivityLabel` are only shown when every site is read individually. Otherwise they are empty and only part of the CSV file.

The download link points to a CSV file with all properties returned by Get-PnPTenantSite for every site. The columns are ordered by the same categories; properties without a category follow at the end, so no property is left out.

- All storage values are in GB: `StorageQuotaGB`, `StorageQuotaWarningLevelGB`, `StorageUsageCurrentGB` (converted from MB) and `ArchivedFileDiskUsedGB` (converted from bytes).
- Enum values are shown by name (e.g. `SharingCapability` = `Disabled`), lists are separated by semicolons.
- Properties that only exist to add or remove list entries with Set-PnPTenantSite (`...ToAdd`, `...ToRemove`) are not included, as they are always empty.


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - Sites.Read.All
- **Type**: Office 365 SharePoint Online
  - Sites.FullControl.All

### Permission notes
SharePoint Online: grant the 'Sites.FullControl.All' application permission on the Office 365 SharePoint Online API (AppId 00000003-0000-0ff1-ce00-000000000000) to the Automation account's system-assigned managed identity. This SharePoint app-only grant cannot be made through the standard Entra app-role-assignment automation used for Microsoft Graph and must be assigned manually per tenant.
Azure Storage Account: 'Reader and Data Access' role for the Automation Account's managed identity on the target storage account - the upload retrieves the account keys via listKeys (only required when CreateDownloadLink is used)


## Parameters
### Scope
Which sites are listed: all site collections and OneDrives, only SharePoint site collections or only OneDrives.

| Property | Value |
|----------|-------|
| Default Value | All |
| Required | false |
| Type | String |

### IncludeSiteDetails
Read every site individually by its URL. Only then are OwnerEmail, OwnerName, OwnerLoginName, SensitivityLabel and WebsCount filled, because Get-PnPTenantSite does not return them when it lists all sites. This needs one call per site and takes much longer in large tenants.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### CreateDownloadLink
Upload all properties of all site collections as a CSV file and return a download link that expires after a few days.

| Property | Value |
|----------|-------|
| Default Value | True |
| Required | false |
| Type | Boolean |

### ContainerName
Storage container the report files are uploaded to. Set per runbook.

| Property | Value |
|----------|-------|
| Default Value | list-sharepoint-sitecollections |
| Required | false |
| Type | String |

### ResourceGroupName
Resource group of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.ResourceGroup.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### StorageAccountName
Storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.StorageAccountName.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### SubscriptionId
Subscription ID of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.SubscriptionId; the subscription the managed identity signs in to is used when empty.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### LinkExpiryDays
Number of days a download link stays valid. Taken from the tenant setting RJReport.StorageAccount.LinkExpiryDays.

| Property | Value |
|----------|-------|
| Default Value | 6 |
| Required | false |
| Type | Int32 |


[Back to Table of Content](../../../README.md)

