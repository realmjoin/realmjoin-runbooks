## Who can run this runbook

The runbook creates Temporary Access Passes also for admin accounts, which the runbook of the same name in the category Security refuses. Anyone who holds such a pass can sign in as the account, so the runbook checks who started it before it changes anything:

- The tenant setting `RJPrivileged.OperatorGroupId` holds the object ID of the group whose members may run privileged runbooks.
- The user who started the runbook must be a member of this group, directly or through a nested group. Everyone else gets an error and no pass is created.
- Without the setting the runbook stops for everyone, so it stays unusable until the tenant sets up an operator group.

Set the group in the tenant settings of the runbook customizations:

```json
{
    "Settings": {
        "RJPrivileged": {
            "OperatorGroupId": "00000000-0000-0000-0000-000000000000"
        }
    }
}
```

Use a role-assignable group, so only a Privileged Role Administrator or Global Administrator can change who belongs to it. The check uses the name of the portal user who started the run, so users from outside the tenant, such as partner administrators, cannot run the runbook unless they have an account in this tenant that is a member of the group.

For more information on where to add these settings, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).

## Show the runbook only to the operators

The operator group decides who can run the runbook. The runbook permissions decide who sees it in the portal. Give the operators a role of their own for all privileged runbooks and keep them out of the patterns of every other role:

```json
{
    "Roles": {
        "PrivilegedOperators": {
            "Groups": [
                "00000000-0000-0000-0000-000000000000"
            ],
            "AllowedRunbookPatterns": [
                "rjgit-*_privileged_*"
            ]
        }
    }
}
```

A pattern such as `rjgit-user_*` in another role also matches `rjgit-user_privileged_create-temporary-access-pass`; list the categories of that role one by one instead. As soon as the runbook permissions contain `Roles`, users without a role see no runbooks at all, so add roles for every group that runs runbooks today. See [Runbook Permissions](https://docs.realmjoin.com/automation/runbooks/runbook-permissions).

## Activate user notification

The runbook can email the user about the new pass. To enable this, set `NotifyUser` in the runbook customization:

```json
"rjgit-user_privileged_create-temporary-access-pass": {
    "Parameters": {
        "NotifyUser": {
            "Default": true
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
