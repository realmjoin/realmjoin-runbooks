# Report SharePoint Retention Storage (Scheduled)

Report how much storage retention uses in SharePoint sites and OneDrives

## Detailed description
Measures the hidden Preservation Hold library of SharePoint site collections and OneDrives. When a retention policy, retention label or hold applies to a site, SharePoint keeps deleted content and the original version of edited content in this library, so it grows over time. For every site the size of the library is compared with the total storage the site uses. The run output lists the total retention storage of all scanned sites, a breakdown by site type and the sites with the most retention storage; the complete data set is offered as a CSV download link and can also be sent by email. Give a site URL for an ad hoc analysis of one site collection, or leave it empty and choose all sites, SharePoint sites only or OneDrives only for a scheduled analysis of the whole tenant. Nothing is changed.

## Where to find
Org \ Collab \ Report SharePoint Retention Storage_Scheduled

## Why this runbook exists

When a Microsoft Purview retention policy, a retention label or an eDiscovery hold applies to a SharePoint site or OneDrive, SharePoint creates the hidden **Preservation Hold library** in that site. Every deleted file and the original version of every edited file is kept there until the retention period ends. The library counts towards the storage of the site and of the tenant, and in sites with a lot of activity it can grow to a considerable share of the total storage without anyone noticing. This runbook makes that storage visible.

## Common use cases

- Scheduled weekly or monthly analysis of how much tenant storage is used by retention.
- Ad hoc analysis of a single site collection or OneDrive, for example when a site runs out of quota.
- Finding the sites where retention uses the most storage before reviewing the retention policies that apply to them.

## Ad hoc and scheduled analysis

- **Ad hoc:** enter the URL of one site collection or OneDrive in `SiteUrl`. Only that site is analyzed; `Scope` is ignored.
- **Scheduled:** leave `SiteUrl` empty and choose the `Scope`: all sites, SharePoint sites only or OneDrives only. In large tenants where a full scan exceeds the runtime limit, schedule one run for SharePoint sites and one for OneDrives.

## Output

- **Retention storage** – the totals of all sites in scope: retention storage, total site storage, the share of retention in percent, the number of retained files and how many sites have a Preservation Hold library. With `Scope` set to all sites this is the retention storage of the whole tenant.
- **Retention storage by site type** – the same totals for SharePoint sites and OneDrives.
- **Top sites by retention storage** – the sites with the most retention storage (10 by default, see `TopSiteCount`), each compared with the total storage of the site.
- **Sites that could not be read** and **Skipped sites** – listed whenever they occur; their retention storage is missing from the totals.
- **Download link** – the complete data set with one row per site in scope as CSV (enabled by default). The link expires after the number of days configured in `RJReport.StorageAccount.LinkExpiryDays`.
- **Email** – optional; sent with the CSV attached when `EmailTo` is set.

## How the values are measured

- The retention storage of a site is the size of its Preservation Hold library as shown on the *Storage Metrics* page of the site, including all versions of the retained files.
- The total storage of a site is the storage usage reported by the SharePoint admin center. This value is updated by SharePoint with a delay of up to a day, while the size of the Preservation Hold library is current. Right after large deletions the share can therefore briefly look too high.
- Sites without a Preservation Hold library have never been under retention and report 0.
- Only the Preservation Hold library of the root site of each site collection is measured.

## Resource usage

- In scheduled mode, sites that use no storage are not contacted at all, because they cannot hold retained content. This keeps runs over many unused OneDrives short.
- Every other site is contacted once. In large tenants a run can take several hours. Azure Automation cloud jobs are limited to three hours; split the run by `Scope` or use a Hybrid Runbook Worker for tenants with many thousand sites.
- A weekly or monthly schedule is usually sufficient, because retention storage changes slowly.

## Skipped sites

- Archived sites, sites locked with *NoAccess*, redirect sites and sites that are not active cannot be read and are listed as skipped.
- Sites locked as *ReadOnly* are still measured.

## Setup regarding the download link and email

- The download link needs the `RJReport.StorageAccount.*` tenant settings and the *Reader and Data Access* role for the managed identity on the storage account. Start the runbook without a download link if no storage account is configured.
- Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings, including the optional email branding.


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - Sites.Read.All
  - Organization.Read.All
  - Mail.Send *(optional: Email report)*
- **Type**: Office 365 SharePoint Online
  - Sites.FullControl.All

### Permission notes
SharePoint Online: grant 'Sites.FullControl.All' application permission on the Office 365 SharePoint Online API (AppId 00000003-0000-0ff1-ce00-000000000000) to the Automation account's system-assigned managed identity. This SharePoint app-only grant cannot be made through the standard Entra app-role-assignment automation used for Microsoft Graph and must be assigned manually per tenant.
Azure Storage Account: 'Reader and Data Access' role for the Automation Account's managed identity on the target storage account - the upload retrieves the account keys via listKeys (only required when CreateDownloadLink is used)


## Parameters
### SiteUrl
URL of one site collection or OneDrive to analyze ad hoc. Leave empty to analyze all sites of the selected scope.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### Scope
Which sites are analyzed when no site URL is given: all site collections and OneDrives, only SharePoint site collections or only OneDrives.

| Property | Value |
|----------|-------|
| Default Value | All |
| Required | false |
| Type | String |

### TopSiteCount
How many sites with the most retention storage are listed.

| Property | Value |
|----------|-------|
| Default Value | 10 |
| Required | false |
| Type | Int32 |

### CreateDownloadLink
Upload the complete data set as a CSV file and return a download link that expires after a few days.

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

### ContainerName
Storage container the report files are uploaded to. Set per runbook.

| Property | Value |
|----------|-------|
| Default Value | report-sharepoint-retention-storage |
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

