# List Inactive Applications (Scheduled)

List unused or ownerless applications, optionally critical ones only

## Detailed description
Lists applications that nobody has signed in to for a given number of days, or that have no enabled user as owner. The check can be limited to own, third-party or Microsoft apps and to apps holding critical API permissions or Entra ID roles. Nothing is changed. Usage data needs a Microsoft Entra ID P1 or P2 license. The report can be sent by email or provided as a download link.

## Where to find
Org \ Applications \ List Inactive Applications_Scheduled

## How it works

The runbook evaluates the service principals (enterprise applications) of the tenant, because they hold the granted permissions and the sign-in activity of an application. Managed identities are not included. An app registration of this tenant that has no service principal here cannot sign in or hold granted permissions in this tenant and is not listed.

Every application gets an origin:

- **Own** - registered in this tenant
- **Microsoft** - registered in one of Microsoft's own tenants, or `P2P Server`, which Entra ID creates in every tenant for the device registration and manages itself
- **Third-party** - registered in any other organization

The filters are applied in the order of the dialog and combined, so an application is only listed when it passes all of them:

1. **Applications to check** - own apps only, own and third-party apps, or all apps including Microsoft
2. **Permissions and roles** - optionally only applications that hold at least one critical API permission or Entra ID role
3. **Owner filter** - *Ignore owner* lists inactive applications, *Only apps without owner* lists own applications without an owner whatever their usage, *Inactive or without owner* lists inactive applications and own applications without an owner
4. **Days without sign-in** - applications without a sign-in for at least this many days, including applications that were never used; `0` turns the usage check off. The field is hidden with *Only apps without owner*, which does not check the usage

The runbook only reads data. It does not change or remove any application.

### Critical permissions and roles

With **Only apps with critical permissions or roles**, two lists decide which applications are checked:

- **Critical API permissions** - granted application permissions (app roles). A name without an API refers to Microsoft Graph, for example `RoleManagement.ReadWrite.Directory`. For other APIs write the API name, a slash and the permission, for example `Office 365 Exchange Online/full_access_as_app`. Delegated permissions are not checked.
- **Critical Entra ID roles** - Entra ID roles assigned directly to the application for the whole tenant, by display name or template ID. Assignments scoped to a single application or an administrative unit do not count.

Separate the entries with commas. Enter `none` to skip one kind of check; an empty field falls back to the default list. Entries that do not exist in the tenant are skipped and named in the run output and in the summary table.

The default lists cover the permissions and roles that let an application take over the tenant:

- API permissions (Microsoft Graph): `Application.ReadWrite.All`, `AppRoleAssignment.ReadWrite.All`, `Directory.ReadWrite.All`, `Domain.ReadWrite.All`, `Policy.ReadWrite.PermissionGrant`, `PrivilegedAccess.ReadWrite.AzureADGroup`, `PrivilegedAssignmentSchedule.ReadWrite.AzureADGroup`, `PrivilegedEligibilitySchedule.ReadWrite.AzureADGroup`, `RoleAssignmentSchedule.ReadWrite.Directory`, `RoleEligibilitySchedule.ReadWrite.Directory`, `RoleManagement.ReadWrite.Directory`, `UserAuthenticationMethod.ReadWrite.All`
- Entra ID roles: Global Administrator, Privileged Role Administrator, Privileged Authentication Administrator, Application Administrator, Cloud Application Administrator, Hybrid Identity Administrator

To use different lists in a tenant, set the tenant settings `CriticalAppAccess.ApiPermissions` and `CriticalAppAccess.EntraRoles` in the runbook customization, as a comma separated text or as a JSON array. They then prefill the fields in the dialog and can still be changed per run or schedule:

```json
{
    "Settings": {
        "CriticalAppAccess": {
            "ApiPermissions": "RoleManagement.ReadWrite.Directory, AppRoleAssignment.ReadWrite.All, Application.ReadWrite.All",
            "EntraRoles": [ "Global Administrator", "Privileged Role Administrator" ]
        }
    }
}
```

To change the lists for this runbook only, put the same `Settings` block into the runbook's own entry under `Runbooks`, keyed `rjgit-org_applications_list-inactive-applications_scheduled`; it takes precedence over the global `Settings`. See the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization) for where to add these blocks.

A schedule keeps the lists that were in the dialog when it was saved. After changing the settings, open and save existing schedules again to use the new lists. Schedules saved without a tenant setting and without a change in the fields use the default lists of the current runbook version.

### Owners

Owners are checked for own applications only:

- An own application counts the owners of its app registration and of its enterprise application. Only enabled users count.
- Disabled users and applications (service principals) set as owner do not count. The report still names them, marked with `(disabled)` or `(app)`.
- Deleted users are no longer returned as owners and therefore do not count either.
- Third-party and Microsoft applications show the owner state `Not checked`. They get no owner in your tenant when they are consented, and the owners of their app registration belong to the publisher's tenant, so almost all of them would count as without owner. The owner filter never lists them; they appear only through their usage.

When the owners of an application cannot be read, the application shows the owner state `Unknown` and is never treated as an application without owner. The run output and the summary table name the number of such applications.

### Usage data

The last sign-in comes from the Microsoft Entra **service principal sign-in activity** report. It keeps the last activity per application - delegated and app-only, as client and as resource - independent of the retention period of the sign-in logs, so a threshold of 180 days is as reliable as one of 7 days. The report needs a **Microsoft Entra ID P1 or P2** license. Without it the runbook stops, unless **Days without sign-in** is `0` or the owner filter is *Only apps without owner*; it then lists the applications by the other filters and shows no usage data.

## Scheduling

Typical schedules:

- **Monthly review of critical applications** - *Only apps with critical permissions or roles*, 90 days, *Inactive or without owner*
- **Overview of all critical applications** - *Only apps with critical permissions or roles*, 0 days, *Ignore owner*: every critical application with its last sign-in and its owners
- **Own applications without an owner** - *Own apps only*, *Only apps without owner*
- **General clean-up list** - *Any permissions*, 90 days, *Ignore owner*

Azure Automation links a schedule only once to the same runbook. For a second run with the same frequency, for example a second monthly run with other filters, create another schedule in the RealmJoin portal first (Runbook Logs, tab **Schedules**).

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal: a summary table plus one table per result list (*Inactive applications*, *No sign-in recorded*, *Active without owner*, *Own apps without owner* with *Only apps without owner*, or *Applications* when the usage check is off), each of which can also be exported to Excel. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

When no application matches the filters, no file is created. If email delivery is selected, the email is still sent, without attachments, and states that no application matches.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as **Report delivery**; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Notes and limitations

- The runbook replaces **List Inactive Enterprise Applications**. Schedules, customizations and runbook permissions of that runbook do not carry over; create them again for this runbook.
- Owners are read only for the own applications the other filters leave in the report, in Graph batch requests, so large tenants with many applications are handled without one request per application. With *Inactive or without owner* every application in scope is checked for owners, which takes longer in large tenants.
- Microsoft applications are recognized by the tenant they are registered in. A Microsoft application registered in another Microsoft tenant is shown as third-party.


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - AuditLog.Read.All
  - Directory.Read.All
  - Mail.Send *(optional: Email report)*
  - Organization.Read.All *(optional: Email report)*

### Permission notes
Azure Storage Account: 'Reader and Data Access' role for the Automation Account's managed identity on the target storage account - the upload retrieves the account keys via listKeys (only required for the download link options)


## Parameters
### AppOrigin
Own apps are registered in this tenant, third-party apps in other organizations. "All apps including Microsoft" adds the service principals of Microsoft applications, which have no owner and can rarely be removed.

| Property | Value |
|----------|-------|
| Default Value | Own and third-party apps |
| Required | false |
| Type | String |

### PermissionFilter
"Any permissions" checks every application in scope. "Only apps with critical permissions or roles" checks only applications holding at least one entry of "Critical API permissions" or "Critical Entra ID roles".

| Property | Value |
|----------|-------|
| Default Value | Any permissions |
| Required | false |
| Type | String |

### CriticalApiPermissions
Application permissions that make an app critical, separated by commas; for APIs other than Microsoft Graph write the API name and a slash first. Taken from the tenant setting CriticalAppAccess.ApiPermissions or a built-in list. Enter none to skip.

| Property | Value |
|----------|-------|
| Default Value | Application.ReadWrite.All, AppRoleAssignment.ReadWrite.All, Directory.ReadWrite.All, Domain.ReadWrite.All, Policy.ReadWrite.PermissionGrant, PrivilegedAccess.ReadWrite.AzureADGroup, PrivilegedAssignmentSchedule.ReadWrite.AzureADGroup, PrivilegedEligibilitySchedule.ReadWrite.AzureADGroup, RoleAssignmentSchedule.ReadWrite.Directory, RoleEligibilitySchedule.ReadWrite.Directory, RoleManagement.ReadWrite.Directory, UserAuthenticationMethod.ReadWrite.All |
| Required | false |
| Type | Object |

### CriticalEntraRoles
Entra ID roles that make an app critical when assigned to it for the whole tenant, by name or template ID, separated by commas. Taken from the tenant setting CriticalAppAccess.EntraRoles or a built-in list. Enter none to skip.

| Property | Value |
|----------|-------|
| Default Value | Global Administrator, Privileged Role Administrator, Privileged Authentication Administrator, Application Administrator, Cloud Application Administrator, Hybrid Identity Administrator |
| Required | false |
| Type | Object |

### OwnerFilter
"Ignore owner" lists inactive apps. "Only apps without owner" lists own apps without an enabled user as owner, whatever their usage. "Inactive or without owner" lists inactive apps and own apps without owner. Owners are checked for own apps only.

| Property | Value |
|----------|-------|
| Default Value | Ignore owner |
| Required | false |
| Type | String |

### Days
Applications with no sign-in for at least this many days, or none at all, count as inactive. With 0 the usage is not checked and the other filters alone decide.

| Property | Value |
|----------|-------|
| Default Value | 90 |
| Required | false |
| Type | Int32 |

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

### SendEmailReport
Send the report to the recipient email address.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### EmailTo
Send the report to these addresses. Separate several with commas; each recipient gets a separate email.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### ReportFileFormat
Deliver the report as CSV, as an Excel workbook, or both.

| Property | Value |
|----------|-------|
| Default Value | CSV & XLSX |
| Required | false |
| Type | String |

### CreateDownloadLink
Also upload the report and return a download link that expires after a few days.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### ContainerName
Storage container the report files are uploaded to. Set per runbook.

| Property | Value |
|----------|-------|
| Default Value | list-inactive-applications |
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

