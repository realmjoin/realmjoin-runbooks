# Get SharePoint Tenant Settings

List the SharePoint and OneDrive tenant settings

## Detailed description
Lists all SharePoint Online and OneDrive tenant settings as returned by Get-PnPTenant. The settings are grouped into categories such as general, sharing, access and security, information protection, storage and versioning, OneDrive and sync, Copilot and AI, and features and display. Nothing is changed.

## Where to find
Org \ Collab \ Get SharePoint Tenant Settings

## Common use cases

- Check the current SharePoint and OneDrive tenant settings, e.g. during an assessment or before changing them in the SharePoint admin center.
- Find out why sharing, downloads, versioning or Copilot behave a certain way across all sites (tenant sharing level, link defaults, unmanaged device policy, version limits, Copilot search settings).
- Document the tenant configuration by exporting the Output Data table.

## Parameter behaviour

- The runbook has no parameters. All settings are always listed.
- Nothing is changed. The runbook only reads the tenant settings with Get-PnPTenant.

## Output

The settings are listed grouped by category: General, Sharing, Access and security, Information protection, Storage and versioning, OneDrive and sync, Copilot and AI, and Features and display. Settings that are not assigned to a category (e.g. new properties of a newer PnP.PowerShell version or internal flight flags) are listed under *Other*, so no setting is left out.

- Setting names are the property names of Get-PnPTenant and match the parameters of Set-PnPTenant.
- Enum values are shown by name (e.g. `SharingCapability` = `ExternalUserAndGuestSharing`), lists are comma-separated, nested objects (e.g. `DefaultContentCenterSite`) are shown as compact JSON and empty values are shown as *(empty)*.
- Storage quota values (`StorageQuota`, `OneDriveStorageQuota`, `BonusStorageQuotaMB`, `ArchivedFileStorageUsageMB`) are in MB.

The Output Data tab contains all listed settings as one table with the columns Category, Setting and Value.


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - Sites.Read.All
- **Type**: Office 365 SharePoint Online
  - Sites.FullControl.All

### Permission notes
SharePoint Online: grant the 'Sites.FullControl.All' application permission on the Office 365 SharePoint Online API (AppId 00000003-0000-0ff1-ce00-000000000000) to the Automation account's system-assigned managed identity. This SharePoint app-only grant cannot be made through the standard Entra app-role-assignment automation used for Microsoft Graph and must be assigned manually per tenant.


## Parameters

[Back to Table of Content](../../../README.md)

