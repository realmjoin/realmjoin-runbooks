## How it works

The runbook reads all Conditional Access policies that are switched on or in report-only mode and lists the users they exclude. Policies that are switched off are left out, because they protect nobody. Policies that use a preview feature are included.

A user counts as excluded when at least one of these policies excludes the user

- directly, in the list of excluded users, or
- as a member of an excluded group. Conditional Access applies to nested groups as well, so their members count too.

Every user appears once, no matter how many policies and groups are involved. Members and guests are both included, disabled accounts too.

The results are split into separate tables:

- **Summary** - counts for the whole report.
- **Excluded users** - one row per user with user type, account status, the groups that lead to the exclusion and the policies the user is excluded from. **ExcludedAs** tells whether the user is named in a policy (*User*), is excluded through a group (*Group member*) or both.
- **Policy exclusions** - one row per policy with at least one exclusion: the number of excluded users, how many of them are named directly, and the excluded groups, roles and guest types.
- **Deleted exclusions** - users and groups that no longer exist but are still listed in a policy. They have no effect and can be removed from the policy.

### Roles and guest types

A policy can also exclude Entra ID roles and types of guests or external users. These exclusions do not name single users, so the report shows them per policy and does not add role holders or guests to the excluded users.

### What an exclusion does not tell

An exclusion is not a finding by itself: emergency access accounts and service accounts are usually excluded on purpose. The report also lists users who are excluded from a policy that would not apply to them anyway, for example because the policy covers other users only. A user can be excluded from one policy and still be protected by another one.

## Report delivery

The results always appear as named tables in the Output Data tab of the run in the RealmJoin portal. Report files are only generated when the **Report delivery** option includes an email and/or a download link; *Output Data only* creates no report files. Email delivery and download link generation are independent and can be combined.

The Excel workbook holds one worksheet per table plus a cover sheet with the summary. With CSV, each table is written to its own CSV file. When the CSV files and the workbook together exceed the email attachment limit, the email carries the workbook only.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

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

- The report is read-only. Exclusions are changed in the Entra admin center under Conditional Access.
- The report shows the current state. Memberships that are only eligible in Privileged Identity Management for Groups count once they are active.
