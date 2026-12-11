# Set SharePoint SiteCollection Settings

Change settings of a SharePoint site collection

## Detailed description
Changes one or more settings of a SharePoint site collection or OneDrive, given by its URL, with Set-PnPTenantSite. Only the settings that are filled in are changed; all other settings keep their current value. The current and the new value of every changed setting are shown in the output.

## Where to find
Org \ Collab \ Set SharePoint SiteCollection Settings

## Common use cases

- Lock a site collection (read-only or no access) or unlock it again.
- Change the external sharing level, the storage quota or the title of a single site.
- Replace the primary site collection administrator or add further administrators.
- Set or remove the sensitivity label of a site.
- Exclude a site from organization-wide search and Copilot.
- Remove the Microsoft 365 group ID of a site whose group was permanently deleted.

## Parameter behaviour

- Only the settings that are filled in are changed. A single setting or any combination of settings can be changed in one run; all other settings keep their current value.
- Settings with a selection keep the current value on *Keep current value*. Number settings keep the current value at `-1`. Text settings keep the current value when left empty.
- `AnonymousLinkExpirationInDays` and `ExternalUserExpirationInDays` only apply when the tenant policy is overridden on the site. The runbook therefore also sets `OverrideTenantAnonymousLinkExpirationPolicy` or `OverrideTenantExternalUserExpirationPolicy` to true.
- `Owners` adds site collection administrators; existing administrators stay. `PrimarySiteCollectionAdmin` replaces the primary administrator.
- `SensitivityLabel` expects the ID (GUID) of the label.
- The following combinations are rejected before anything is changed: `SensitivityLabel` with `RemoveLabel`, `StorageQuotaReset` with `StorageQuota` or `StorageQuotaWarningLevel`, and a `StorageQuotaWarningLevel` above `StorageQuota`.

## Lock state

`LockState` is set with a separate call, because Set-PnPTenantSite does not accept it together with other settings. When the site is unlocked, the lock is removed first and the other settings are changed afterwards. When the site is locked, the other settings are changed first and the lock is set last.

## Output

For every changed setting the requested value and the value before and after the change are shown. Some settings (e.g. `MediaTranscription`, `IsAuthoritative`) are not returned by Get-PnPTenantSite and are shown as *(not readable)*.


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

### AllowFileArchive
Enables or disables file-level archiving for the site. This setting only takes effect if the tenant-level setting AllowFileArchive is enabled. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### AnonymousLinkExpirationInDays
Specifies all anonymous/anyone links that have been created (or will be created) will expire after the set number of days. Only applies if OverrideTenantAnonymousLinkExpirationPolicy is set to true, which the runbook does automatically. To remove the expiration requirement, set the value to zero (0). Leave at -1 to not change it.

| Property | Value |
|----------|-------|
| Default Value | -1 |
| Required | false |
| Type | Int32 |

### ClearGroupId
This parameter allows you to remove the assigned Microsoft 365 group ID on a site, when the group is permanently deleted.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### DisableCompanyWideSharingLinks
Determines whether company-wide sharing links are disabled in collection. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### DisableFlows
Determines whether flows are disabled in the site collection. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### ExternalUserExpirationInDays
Specifies number of days the external users remain active on the site. Only applies if OverrideTenantExternalUserExpirationPolicy is set to true, which the runbook does automatically. Leave at -1 to not change it.

| Property | Value |
|----------|-------|
| Default Value | -1 |
| Required | false |
| Type | Int32 |

### IsAuthoritative
Marks the site collection as authoritative or not authoritative. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### LockState
Sets the lockState of a site. Possible values: Unlock, NoAccess, ReadOnly. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### MediaTranscription
When the feature is enabled, videos can have transcripts generated on demand or generated automatically in certain scenarios. This is the default because the policy is default on. If a video owner decides they don't want the transcript, they can always hide or delete it from that video. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### Owners
Specifies owner(s) to add as site collection administrators. They will be added as additional site collection administrators. Existing administrators will stay. Can be both users and groups. Separate multiple owners by commas. Leave empty to not add owners.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### PrimarySiteCollectionAdmin
Specifies the user to set as the primary site collection administrator. This will replace the current primary site collection administrator. To add additional site collection administrators, use the Owners parameter. Leave empty to not change it.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### RemoveLabel
Remove the assigned sensitivity label of a site. Cannot be combined with SensitivityLabel.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### RequestFilesLinkEnabled
Enables or disables the Request Files link on the site. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### RestrictContentOrgWideSearch
To restrict content from being searchable organization-wide and Copilot. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### RestrictedContentDiscoveryForCopilotAndAgents
Restricts content discovery for Copilot and agents on the site collection. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### SensitivityLabel
Set the sensitivity label. Use the ID (GUID) of the label. Leave empty to not change it. Cannot be combined with RemoveLabel.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### SharingCapability
Specifies what the sharing capabilities are for the site. Possible values: Disabled, ExternalUserSharingOnly, ExternalUserAndGuestSharing, ExistingExternalUserSharingOnly. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### ShowPeoplePickerSuggestionsForGuestUsers
To enable the option to search for existing guest users at Site Collection Level, set this parameter to true. Leave on "Keep current value" to not change it.

| Property | Value |
|----------|-------|
| Default Value | Keep |
| Required | false |
| Type | String |

### StorageQuota
Specifies the storage quota for this site collection in megabytes. This value must not exceed the company's available quota. Leave at -1 to not change it. Cannot be combined with StorageQuotaReset.

| Property | Value |
|----------|-------|
| Default Value | -1 |
| Required | false |
| Type | Int64 |

### StorageQuotaReset
Resets the OneDrive for Business storage quota to the tenant's new default storage space. Cannot be combined with StorageQuota or StorageQuotaWarningLevel.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### StorageQuotaWarningLevel
Specifies the warning level for the storage quota in megabytes. This value must not exceed the values set for the StorageQuota parameter. Leave at -1 to not change it.

| Property | Value |
|----------|-------|
| Default Value | -1 |
| Required | false |
| Type | Int64 |

### Title
Specifies the title of the site. Leave empty to not change it.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |


[Back to Table of Content](../../../README.md)

