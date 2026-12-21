# Notify Users About Expiring Passwords (Scheduled)

Email users before their Entra ID password expires

## Detailed description
Emails enabled member users on the chosen days before their password expires, calculated from the last password change and the expiry policy of their domain. Users synced from an on-premises Active Directory are skipped by default, because their password usually expires by the on-premises policy, which Entra ID does not know. If they are included, only the Entra ID policy counts and an earlier on-premises expiry is missed. External users, users of federated domains and passwords that never expire are skipped as well.

## Where to find
Org \ Security \ Notify Users About Expiring Passwords_Scheduled

## How it works

The runbook reads the password expiry policy of every domain and all enabled member users (no guests). For each user it takes the domain of the user principal name and calculates the expiry date as the last password change plus the password validity of that domain. Users whose password expires in exactly one of the configured numbers of days get an email at their `mail` address.

Schedule the runbook once a day. With the default `14,7,3,1`, every user then receives up to four reminders, each exactly once. A run on another cadence misses the days in between.

Passwords that have already expired are listed in the Output Data tab but not emailed: the user has to set a new password at the next sign-in anyway.

## Which users are skipped

| Situation | Reason |
| --- | --- |
| External user (user principal name contains `#EXT#`, also with the user type Member) | The password belongs to the home tenant |
| User synced from on-premises Active Directory | Skipped by default, see below |
| Domain is federated | The identity provider enforces the password policy |
| User password set to never expire (`DisablePasswordExpiration`) | No expiry date |
| Domain password set to never expire | No expiry date |
| Domain without a password expiry value | Unclear whether passwords expire, see below |
| User has no email address | Listed with "No email address" when a notification is due, also when all emails are redirected |

### Hybrid identities

For users synced from an on-premises Active Directory, the password usually expires according to the on-premises policy (default domain policy or fine-grained password policies). Entra ID does not know that policy. With password hash sync, Entra Connect even marks these users with `DisablePasswordExpiration`, so Entra ID never expires their cloud password. The runbook therefore skips synced users by default. Use an on-premises solution for them.

When the tenant enforces the cloud password policy for synced users (`CloudPasswordPolicyForPasswordSyncedUsersEnabled`), Entra ID removes `DisablePasswordExpiration` at the next password change of each user. Enable **Include users synced from on-premises AD?** to check those users as well. Their expiry date is calculated from the Entra ID policy only. If the on-premises policy expires the password earlier, the runbook does not notice.

### Domains without a password expiry value

According to the Microsoft Graph documentation, a domain without a password validity value uses 90 days. According to the Entra ID documentation, passwords in newer tenants do not expire by default. Because both cases are possible, the runbook skips such domains and says so in the job output. Set the password expiration policy explicitly in the Microsoft 365 admin center (Settings > Org settings > Security & privacy > Password expiration policy) to have the users checked.

## First run

Run the runbook once with **Dry run?** enabled. It calculates everything and lists in the **Expiring passwords** table who would get an email and at which address, but sends nothing. Check that table and the **Domain policies** and **Summary** tables in the Output Data tab.

To see the actual emails, run it again with **Redirect all emails to** set to your own address. All emails then go to that address, with the affected user in the subject and in the text. Users without an email address are skipped here as well, so the redirected run sends exactly the emails a live run would send. A value that is not a valid address stops the run before any email is sent; separate several addresses with commas. Schedule the runbook for all users only after both checks.

## Email language and text

**Email language** selects the built-in English or German email. The language also sets the date format (`yyyy-MM-dd` or `dd.MM.yyyy`), the wording of the days left, the service desk block, the redirect note and the footer. The German email addresses users formally.

The built-in email links to the Microsoft My Sign-ins page (`https://mysignins.microsoft.com/security-info`), where users select **Password** to change it. Set `AccountSecurityUrl` to another page, for example an on-premises password portal, or leave it empty to omit the link and the steps.

`CustomMailSubject` and `CustomMailBody` replace the built-in subject and text, for example to word the email differently or to write it in another language. The body is Markdown. The service desk block and the automatic footer are always appended in the selected language. These placeholders are filled in per user:

- `{DisplayName}` - display name of the user
- `{UserPrincipalName}` - user principal name
- `{ExpiryDate}` - expiry date (UTC) in the date format of the selected language
- `{DaysLeft}` - number of days until expiry
- `{DaysLeftText}` - "today", "tomorrow" or "in N days" in the selected language
- `{PasswordChangeUrl}` - value of `AccountSecurityUrl`

The example preselects German for the run dialog and replaces subject and text:

```json
{
    "Runbooks": {
        "rjgit-org_security_notify-users-about-expiring-passwords_scheduled": {
            "Parameters": {
                "MailLanguage": {
                    "Default": "German"
                },
                "CustomMailSubject": {
                    "Default": "Action required: your password expires {DaysLeftText}"
                },
                "CustomMailBody": {
                    "Default": "# Time for a new password\n\nHello {DisplayName},\n\nthe password of **{UserPrincipalName}** expires on {ExpiryDate}.\n\nChange it at [{PasswordChangeUrl}]({PasswordChangeUrl}) or press Ctrl+Alt+Del on your company PC."
                }
            }
        }
    }
}
```

See the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization) for details.

## Setup regarding email sending

The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Service desk contact information

The optional `RJReport.ServiceDesk_DisplayName`, `RJReport.ServiceDesk_EMail`, `RJReport.ServiceDesk_Phone` and `RJReport.ServiceDesk_PortalUrl` tenant settings add a contact block to the end of every notification email.

### Email branding

The notification email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - Domain.Read.All
  - Mail.Send
  - Organization.Read.All
  - User.Read.All
  - GroupMember.Read.All *(optional: Group scope)*


## Parameters
### NotificationDays
Users get an email when their password expires in exactly this many days. Separate several values with commas, for example 14,7,3,1. Schedule the runbook daily so that no notification day is missed.

| Property | Value |
|----------|-------|
| Default Value | 14,7,3,1 |
| Required | false |
| Type | String |

### IncludeSyncedUsers
Also checks users synced from an on-premises Active Directory whose password expiry is enforced by Entra ID. Their expiry date follows the Entra ID policy only; an earlier expiry by the on-premises policy is not detected.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### IncludeUserGroup
Only members of this group are checked, nested groups included. Leave empty to check all enabled member users.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### ExcludeUserGroup
Members of this group are never notified, nested groups included, for example service accounts. Leave empty to exclude nobody.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### OverrideEmailRecipient
Sends every email to these addresses instead of the users, separated by commas. Use it for tests and pilots. Leave empty to email the users directly.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### WhatIfMode
Only reports which users would get an email and at which address, without sending any. Use it for a first run before scheduling.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### MailLanguage
Language of the email, English or German. A custom subject or text from the runbook customization replaces the built-in one; dates, the service desk block and the footer still follow this language.

| Property | Value |
|----------|-------|
| Default Value | English |
| Required | false |
| Type | String |

### AccountSecurityUrl
Page linked in the email where users change their password. Set it in the runbook customization when users change their password elsewhere; leave empty to omit the link.

| Property | Value |
|----------|-------|
| Default Value | https://mysignins.microsoft.com/security-info |
| Required | false |
| Type | String |

### CustomMailSubject
Subject of the email in place of the built-in one. Set in the runbook customization; placeholders such as {ExpiryDate} and {DaysLeft} are filled in per user.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### CustomMailBody
Markdown text of the email in place of the built-in one. Set in the runbook customization; placeholders such as {DisplayName}, {ExpiryDate} and {PasswordChangeUrl} are filled in per user.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### EmailFrom
Sender address of the notification email. Taken from the tenant setting RJReport.EmailSender.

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

### ServiceDeskDisplayName
Service desk name shown in the email. Taken from the tenant setting RJReport.ServiceDesk_DisplayName.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### ServiceDeskEmail
Service desk email address shown in the email. Taken from the tenant setting RJReport.ServiceDesk_EMail.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### ServiceDeskPhone
Service desk phone number shown in the email. Taken from the tenant setting RJReport.ServiceDesk_Phone.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### ServiceDeskPortalUrl
Link to the service desk portal shown in the email. Taken from the tenant setting RJReport.ServiceDesk_PortalUrl.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |


[Back to Table of Content](../../../README.md)

