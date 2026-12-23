# Remove Inactive Guests From SharePoint (Scheduled)

Remove disabled inactive guests from SharePoint sites and OneDrives

## Detailed description
Removes disabled guests without a sign-in for the chosen number of days from the user information list of every SharePoint site collection and OneDrive. This prevents the site user ID mismatch when such a guest is invited again later. Members of the ignore groups and the guest accounts themselves are not changed, and locked, archived and redirect sites are skipped. A dry run lists the removals without changing anything. The report can be sent by email or provided as a download link.

## Where to find
Org \ Collab \ Remove Inactive Guests From SharePoint_Scheduled

## Why this runbook exists

SharePoint keeps an entry for every user in the user information list of each site collection and OneDrive. When a guest account is deleted in Entra ID and the same person is invited again later, the new account no longer matches the stored entry and access fails with a *site user ID mismatch*. Removing the guest from all sites before the account is deleted prevents this. See [Fix site user ID mismatch in SharePoint or OneDrive](https://learn.microsoft.com/en-us/troubleshoot/sharepoint/sharing-and-permissions/fix-site-user-id-mismatch).

The removal is equivalent to `Remove-SPOUser -Site <url> -LoginName <upn>` and is done with PnP PowerShell (`Remove-PnPUser`) for every site collection including OneDrives.

## Interaction with Cleanup Inactive Guests

- **Cleanup Inactive Guests** (Org/Security) disables inactive guests and later deletes them.
- This runbook processes guests that are **disabled** and have no sign-in for `RemoveAfterDays` days.
- The two runbooks do not exchange any state and nothing is written to the guest account. The order follows only from the configured days: keep `RemoveAfterDays` well below `DeleteAfterDays` of Cleanup Inactive Guests, so the guest is removed from SharePoint before the account is deleted.
- A disabled guest is processed in every run until Cleanup Inactive Guests deletes it. Sites from which it was already removed simply no longer list it.
- Use the same `IgnoreGroupIds` in both runbooks.

## Resource usage

- All guests are determined first via Microsoft Graph. When no guest needs to be removed, SharePoint is not contacted at all.
- Otherwise every site collection and OneDrive is visited exactly once. The user information list of each site is read once and matched against all guests together, so the run time depends on the number of sites, not on the number of guests.
- In large tenants a run can take several hours. Azure Automation cloud jobs are limited to three hours; use a Hybrid Runbook Worker for tenants with many thousand sites.
- A weekly schedule is usually sufficient.

## Skipped sites

- Sites with lock state *ReadOnly* or *NoAccess*, archived sites and redirect sites are skipped, because they are not writable. They are listed in the *Skipped sites* table and CSV.
- Sites whose users cannot be read for other reasons are reported as *ReadFailed* and should be checked manually.
- If the removal from a site fails, the next run tries again.

## Recommended first run

1. Run with *Dry run* enabled (default) and a download link or email recipient.
2. Review the CSV reports (guests, site removals, skipped sites).
3. Disable the dry run only after the list has been reviewed.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting. See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings, including the optional email branding.


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - AuditLog.Read.All
  - GroupMember.Read.All
  - Sites.Read.All
  - User.Read.All
  - Mail.Send *(optional: Email report)*
  - Organization.Read.All *(optional: Email report)*
- **Type**: Office 365 SharePoint Online
  - Sites.FullControl.All

### Permission notes
SharePoint Online: grant 'Sites.FullControl.All' application permission on the Office 365 SharePoint Online API (AppId 00000003-0000-0ff1-ce00-000000000000) to the Automation account's system-assigned managed identity. This SharePoint app-only grant cannot be made through the standard Entra app-role-assignment automation used for Microsoft Graph and must be assigned manually per tenant.
Azure Storage Account: 'Reader and Data Access' role for the Automation Account's managed identity on the target storage account - the upload retrieves the account keys via listKeys (only required when a download link is created)


## Parameters
### RemoveAfterDays
Disabled guests with no sign-in for at least this many days are removed from SharePoint.

| Property | Value |
|----------|-------|
| Default Value | 90 |
| Required | false |
| Type | Int32 |

### IgnoreGroupIds
Guests that are members of one of these groups, directly or through nested groups, are never processed. Use the same groups as in Cleanup Inactive Guests.

| Property | Value |
|----------|-------|
| Default Value | @() |
| Required | false |
| Type | String Array |

### Scope
Which sites are scanned: all site collections and OneDrives, only SharePoint site collections or only OneDrives. In large tenants where a full scan exceeds the runtime limit, schedule one run for SharePoint sites and one for OneDrives.

| Property | Value |
|----------|-------|
| Default Value | All |
| Required | false |
| Type | String |

### WhatIfMode
Only reports from which sites the guests would be removed without changing anything.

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
Also upload the CSV reports and return download links that expire after a few days.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### ContainerName
Storage container the report files are uploaded to. Set per runbook.

| Property | Value |
|----------|-------|
| Default Value | remove-inactive-guests-from-sharepoint |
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

