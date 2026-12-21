## Admin accounts

The runbook refuses users who count as admin accounts and lists the reasons in the output. A user counts as an admin account when one of these applies:

- An Entra ID role is assigned to the user, active or eligible through Privileged Identity Management, at any scope.
- The user is a member or owner of a role-assignable group, directly, through a nested group or as eligible through PIM for Groups.

Every role-assignable group counts, whether or not a role is assigned to it, because only a Privileged Role Administrator or Global Administrator can change its members. To protect users without an admin role as well, for example executives, add them to a role-assignable group created for this purpose.

When the roles or group memberships cannot be read, the runbook stops without creating a pass.

Temporary Access Passes for admin accounts are created with the runbook of the same name in the category Privileged (`rjgit-user_privileged_create-temporary-access-pass`). Only members of a group set in the tenant settings can run it; see its [documentation](https://docs.realmjoin.com/automation/runbooks/runbook-references/user/privileged/create-temporary-access-pass).

## Activate user notification

This runbook sends an email to the user with the temporary access pass. To enable this, you need to activate user notification in the runbook customization.

The json configuration for this is as follows:

```json
"rjgit-user_security_create-temporary-access-pass": {
    "parameters": {
        "UserName": {
            "Hide": true
        },
        "NotifyUser": {
            "Default": true,
            "Hide": true
        },
        "EmailFrom": {
            "Hide": true
        },
        "ServiceDeskDisplayName": {
            "Hide": true
        },
        "ServiceDeskEmail": {
            "Hide": true
        },
        "ServiceDeskPhone": {
            "Hide": true
        },
        "ServiceDeskPortalUrl": {
            "Hide": true
        },
        "ServiceDeskTicketUrl": {
            "Hide": true
        },
        "CallerName": {
            "Hide": true
        }
    }
}
```

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).

## Setup regarding email sending

The notification email is optional and only sent when `NotifyUser` is enabled. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).
