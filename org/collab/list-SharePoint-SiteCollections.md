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
