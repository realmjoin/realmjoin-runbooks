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
