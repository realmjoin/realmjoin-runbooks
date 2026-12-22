# Cleanup Inactive Guests (Scheduled)

Disable and delete guest accounts without recent sign-in

## Detailed description
Evaluates every guest account in Entra ID by its last sign-in. Guests without a sign-in for the configured number of days are disabled; guests that are already disabled and have no sign-in for a longer period are deleted. Guests that never signed in are measured from their creation date. Members of the ignore groups are never touched. A dry run lists all actions without changing anything. All actions are written to a CSV report that can be sent by email or provided as a download link.

## Where to find
Org \ Security \ Cleanup Inactive Guests_Scheduled

## Guest lifecycle

This runbook works together with **Remove Inactive Guests From SharePoint** (Org/Collab). With the default values a guest without sign-in goes through these stages:

| Days without sign-in | Runbook | Action |
| --- | --- | --- |
| 14 (`DisableAfterDays`) | Cleanup Inactive Guests | Account is disabled |
| 90 (`RemoveAfterDays`) | Remove Inactive Guests From SharePoint | Guest is removed from all SharePoint sites and OneDrives |
| 180 (`DeleteAfterDays`) | Cleanup Inactive Guests | Disabled account is deleted |

Deleting a guest without the SharePoint cleanup leads to a *site user ID mismatch* when the same person is invited again later. See [Fix site user ID mismatch in SharePoint or OneDrive](https://learn.microsoft.com/en-us/troubleshoot/sharepoint/sharing-and-permissions/fix-site-user-id-mismatch).

The two runbooks do not exchange any state; the order follows only from the configured days. Keep `RemoveAfterDays` of Remove Inactive Guests From SharePoint well below `DeleteAfterDays`, so the SharePoint cleanup has run at least once before the account is deleted.

Recommended schedule: this runbook daily, Remove Inactive Guests From SharePoint weekly. Use the same `IgnoreGroupIds` in both runbooks. In large tenants where a full scan of all sites exceeds the runtime limit, schedule Remove Inactive Guests From SharePoint twice, once with `Scope` = `SharePoint` and once with `Scope` = `OneDrive`.

## How the last sign-in is determined

- The most recent of the interactive, non-interactive and last successful sign-in (`signInActivity`) is used.
- Guests that never signed in (for example invitations that were never redeemed) are measured from their creation date, so a newly invited guest is not disabled right away.
- Reading `signInActivity` requires an Entra ID P1 license in the tenant.

## Behavior

- Only accounts with `userType` *Guest* are evaluated.
- A guest is only deleted when it is already disabled. An enabled guest that exceeds `DeleteAfterDays` is disabled first and deleted in a later run.
- A guest who was re-enabled manually but still has no new sign-in is disabled again in the next run. Add such guests to an ignore group instead.
- If an ignore group cannot be read, the run is aborted so that no protected guest is processed.
- Deleted guests are moved to the Entra ID recycle bin and can be restored for 30 days.
## Recommended first run

1. Run with *Dry run* enabled (default) and a download link or email recipient.
2. Review the CSV report.
3. Disable the dry run only after the list has been reviewed.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting. See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings, including the optional email branding.


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - AuditLog.Read.All
  - GroupMember.Read.All
  - User.ReadWrite.All
  - Mail.Send *(optional: Email report)*
  - Organization.Read.All *(optional: Email report)*

### Permission notes
Azure Storage Account: 'Reader and Data Access' role for the Automation Account's managed identity on the target storage account - the upload retrieves the account keys via listKeys (only required when a download link is created)


## Parameters
### DisableAfterDays
Guests with no sign-in for at least this many days are disabled.

| Property | Value |
|----------|-------|
| Default Value | 14 |
| Required | false |
| Type | Int32 |

### DeleteAfterDays
Disabled guests with no sign-in for at least this many days are deleted. Must be greater than "Disable after (days)".

| Property | Value |
|----------|-------|
| Default Value | 180 |
| Required | false |
| Type | Int32 |

### IgnoreGroupIds
Guests that are members of one of these groups, directly or through nested groups, are never disabled or deleted.

| Property | Value |
|----------|-------|
| Default Value | @() |
| Required | false |
| Type | String Array |

### WhatIfMode
Only reports what would be disabled or deleted without changing anything.

| Property | Value |
|----------|-------|
| Default Value | True |
| Required | false |
| Type | Boolean |

### EmailTo
Send the report to these addresses, separated by commas. Leave empty to send no email.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### EmailFrom
Sender address of the report email. Taken from the tenant setting RJReport.EmailSender.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### BrandingHeaderImageUrl
Header image of the report email (HTTPS URL, PNG/JPEG/GIF, max 200 KB). Taken from the tenant setting RJReport.Branding.HeaderImageUrl; the default RealmJoin header is used when empty.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### BrandingFooterImageUrl
Footer image of the report email (HTTPS URL, PNG/JPEG/GIF, max 200 KB). Taken from the tenant setting RJReport.Branding.FooterImageUrl; the default RealmJoin footer is used when empty.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### BrandingFooterLink
Link behind the footer image of the report email. Taken from the tenant setting RJReport.Branding.FooterLink; realmjoin.com is used when empty.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### BrandingAccentColor
Accent color of the report email as a 6-digit hex value. Taken from the tenant setting RJReport.Branding.AccentColor; the RealmJoin default is used when empty or invalid.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### BrandingTextColor
Text color of the report email as a 6-digit hex value. Taken from the tenant setting RJReport.Branding.TextColor; the RealmJoin default is used when empty or invalid.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### CreateDownloadLink
Also upload the CSV report and return a download link that expires after a few days.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### ContainerName
Storage container the report files are uploaded to. Set per runbook.

| Property | Value |
|----------|-------|
| Default Value | cleanup-inactive-guests |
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

