# Get SharePoint SiteCollection Settings

List the settings of a SharePoint site collection

## Detailed description
Lists all settings of a SharePoint site collection or OneDrive, given by its URL, as returned by Get-PnPTenantSite. The settings are grouped into categories such as general, sharing, access and security, storage and versioning. Nothing is changed.

## Where to find
Org \ Collab \ Get SharePoint SiteCollection Settings

## Common use cases

- Check the current settings of a single site collection or OneDrive, e.g. before changing them with *Set SharePoint SiteCollection Settings*.
- Find out why sharing, downloads or Copilot behave differently on one site (sharing level, link defaults, Conditional Access, search restrictions).
- Check the lock state, sensitivity label, storage quota and version policy of a site.

## Parameter behaviour

- `SiteUrl` must point at the root of a site collection or OneDrive (for example `https://contoso.sharepoint.com/sites/marketing`), not at a sub-site or library.
- Nothing is changed. The runbook only reads the site with Get-PnPTenantSite.

## Output

The settings are listed grouped by category: General, Sharing, Access and security, Storage and versioning, Pages and display. Settings that are not assigned to a category (e.g. new properties of a newer PnP.PowerShell version) are listed under *Other*, so no setting is left out.

- Setting names are the property names of Get-PnPTenantSite and match the parameters of Set-PnPTenantSite.
- Enum values are shown by name (e.g. `SharingCapability` = `Disabled`), lists are comma-separated and empty values are shown as *(empty)*.
- Storage values (`StorageQuota`, `StorageQuotaWarningLevel`, `StorageUsageCurrent`) are in MB.
- Properties that only exist to add or remove list entries with Set-PnPTenantSite (`...ToAdd`, `...ToRemove`) are not listed, as they are always empty.

The Output Data tab contains all listed settings as one table with the columns Category, Setting and Value.


## Permissions
### Application permissions
- **Type**: Office 365 SharePoint Online
  - Sites.FullControl.All

### Permission notes
SharePoint Online: grant the 'Sites.FullControl.All' application permission on the Office 365 SharePoint Online API (AppId 00000003-0000-0ff1-ce00-000000000000) to the Automation account's system-assigned managed identity. This SharePoint app-only grant cannot be made through the standard Entra app-role-assignment automation used for Microsoft Graph and must be assigned manually per tenant.


## Parameters
### SiteUrl
Full URL of the site collection or OneDrive, e.g. https://contoso.sharepoint.com/sites/project.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String |


[Back to Table of Content](../../../README.md)

