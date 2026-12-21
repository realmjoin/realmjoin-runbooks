# Fix SharePoint User Id Mismatch

Find and remove SharePoint site user ID mismatches for selected users

## Detailed description
A site user ID mismatch occurs when a user account is deleted and recreated with the same user principal name. The new account gets a new ID (PUID), but the user information list of every site the old account visited still holds the old ID, which blocks access for the new account. For each selected user the current ID is read from the SharePoint user profile, and every site collection and/or OneDrive in scope is checked for an entry with the same login name but a different ID. Without dry run the stale entries are removed (including the site collection administrator role), so SharePoint adds the user again with the correct ID on the next access. Permissions and SharePoint group memberships are not restored; the groups are listed in the report so they can be granted again. A stale entry on the old OneDrive owned by the user is only reported. Archived, redirect and inaccessible sites are skipped.

## Where to find
Org \ Collab \ Fix SharePoint User Id Mismatch

## Why this runbook exists

SharePoint keeps an entry for every user in the user information list of each site collection and OneDrive the user has accessed. The entry stores the account's ID (PUID). When a user account is deleted and recreated with the same user principal name, the new account gets a new PUID, but the sites still hold the old one and access fails with a *site user ID mismatch*. See [Fix site user ID mismatch in SharePoint or OneDrive](https://learn.microsoft.com/en-us/troubleshoot/sharepoint/sharing-and-permissions/fix-site-user-id-mismatch).

For guests this can be prevented in advance with **Remove Inactive Guests From SharePoint**. This runbook fixes the mismatch after it has occurred, for members and guests.

## How it works

1. The current PUID of each selected user is read from the SharePoint user profile (property `SID`). Users without a profile are skipped and listed in the *Users* table.
2. Every site in scope is checked for an entry with the same login name but a different PUID.
3. Without dry run the stale entry is removed with `Remove-PnPUser`. If the entry is a site collection administrator, that role is removed first. SharePoint adds the user again with the correct PUID on the next access.

## What is not restored

- Permissions and SharePoint group memberships of a removed entry are **not** restored. The groups are listed in the *SharePointGroups* column of the report so they can be granted again. Permissions granted directly to the user (outside of a group) are not listed.
- Site collection administrator roles are not restored; the *IsSiteAdmin* column shows where the user was an administrator.

## Entries that are not removed

- The old OneDrive of the deleted account is owned by the same user principal name. The primary owner cannot be removed, so the entry is reported as *Skipped*. The recreated account gets a new OneDrive.
- On read-only sites the mismatch is reported but not removed.
- Sites with lock state *NoAccess*, archived sites and redirect sites are not scanned and are listed in the *Skipped sites* table. Sites whose users cannot be read for other reasons are reported as *ReadFailed*.

## Resource usage

- Every site in scope is visited once. Up to `BulkLoadThreshold` users (default 10) are looked up individually per site; above that, all users of a site are loaded once and matched against all selected users.
- In large tenants a run can take several hours. Azure Automation cloud jobs are limited to three hours; limit the scope (e.g. *OneDrives only*) or use a Hybrid Runbook Worker for tenants with many thousand sites.

## Recommended first run

1. Run with *Dry run* enabled (default) and a download link or email recipient.
2. Review the mismatches and note the SharePoint groups that have to be granted again.
3. Disable the dry run only after the list has been reviewed.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting. See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings, including the optional email branding.


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - Sites.Read.All
  - Organization.Read.All
  - Mail.Send *(optional: Email report)*
- **Type**: Office 365 SharePoint Online
  - Sites.FullControl.All
  - User.Read.All

### Permission notes
SharePoint Online: grant the 'Sites.FullControl.All' and 'User.Read.All' application permissions on the Office 365 SharePoint Online API (AppId 00000003-0000-0ff1-ce00-000000000000) to the Automation account's system-assigned managed identity. These SharePoint app-only grants cannot be made through the standard Entra app-role-assignment automation used for Microsoft Graph and must be assigned manually per tenant.
Azure Storage Account: 'Storage Account Contributor' role for the Automation Account's managed identity on the target storage account - the upload retrieves the account keys via listKeys (only required when CreateDownloadLink is used)


## Parameters
### UserPrincipalName
Users to check. Each user must have a SharePoint user profile, which is created on the first access to SharePoint.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String Array |

### Scope
Which sites are scanned: all site collections and OneDrives, only SharePoint site collections or only OneDrives.

| Property | Value |
|----------|-------|
| Default Value | All |
| Required | false |
| Type | String |

### WhatIfMode
Only reports the mismatches without changing anything.

| Property | Value |
|----------|-------|
| Default Value | True |
| Required | false |
| Type | Boolean |

### BulkLoadThreshold
Up to this number of users each user is looked up individually per site. Above it all users of a site are loaded once, which is expensive on large sites.

| Property | Value |
|----------|-------|
| Default Value | 10 |
| Required | false |
| Type | Int32 |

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
| Default Value | fix-sharepoint-user-id-mismatch |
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

### LinkExpiryDays
Number of days a download link stays valid. Taken from the tenant setting RJReport.StorageAccount.LinkExpiryDays.

| Property | Value |
|----------|-------|
| Default Value | 6 |
| Required | false |
| Type | Int32 |


[Back to Table of Content](../../../README.md)

