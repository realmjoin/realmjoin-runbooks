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
