## Common use cases

- Lock a site collection (read-only or no access) or unlock it again.
- Change the external sharing level, the storage quota or the title of a single site.
- Replace the primary site collection administrator or add further administrators.
- Set or remove the sensitivity label of a site.
- Exclude a site from organization-wide search and Copilot.
- Allow custom script on a site for up to 24 hours, e.g. for a migration or a customization, or block it again.
- Remove the Microsoft 365 group ID of a site whose group was permanently deleted.

## Parameter behaviour

- Only the settings that are filled in are changed. A single setting or any combination of settings can be changed in one run; all other settings keep their current value.
- Settings with a selection keep the current value on *Keep current value*. Number settings keep the current value at `-1`. Text settings keep the current value when left empty.
- `AnonymousLinkExpirationInDays` and `ExternalUserExpirationInDays` only apply when the tenant policy is overridden on the site. The runbook therefore also sets `OverrideTenantAnonymousLinkExpirationPolicy` or `OverrideTenantExternalUserExpirationPolicy` to true.
- `Owners` adds site collection administrators; existing administrators stay. `PrimarySiteCollectionAdmin` replaces the primary administrator.
- `SensitivityLabel` expects the ID (GUID) of the label.
- The following combinations are rejected before anything is changed: `SensitivityLabel` with `RemoveLabel`, `StorageQuotaReset` with `StorageQuota` or `StorageQuotaWarningLevel`, and a `StorageQuotaWarningLevel` above `StorageQuota`.

## Custom script (NoScript)

`DenyAddAndCustomizePages` controls whether custom script is blocked on the site:

- *Allow custom script* sets the value to false. SharePoint resets the site to blocked within 24 hours. This is enforced by Microsoft and cannot be turned off; run the runbook again if custom script is needed for longer.
- *Block custom script* sets the value to true, e.g. to end the exception before the 24 hours are over.
- Custom script cannot be allowed on a user's OneDrive. The runbook rejects this before anything is changed.
- SharePoint also blocks custom script again when a locked site is unlocked. If both are selected in one run, the runbook unlocks the site first and allows custom script afterwards.

In the output, *Enabled* means custom script is blocked and *Disabled* means it is allowed.

## Lock state

`LockState` is set with a separate call, because Set-PnPTenantSite does not accept it together with other settings. When the site is unlocked, the lock is removed first and the other settings are changed afterwards. When the site is locked, the other settings are changed first and the lock is set last.

## Output

For every changed setting the requested value and the value before and after the change are shown. Some settings (e.g. `MediaTranscription`, `IsAuthoritative`) are not returned by Get-PnPTenantSite and are shown as *(not readable)*.
