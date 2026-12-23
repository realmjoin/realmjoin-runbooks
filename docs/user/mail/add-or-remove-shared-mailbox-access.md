# Add Or Remove Shared Mailbox Access

Grant or remove this user's access to several shared mailboxes

## Detailed description
Gives this user full access, Send As or Send on Behalf on the selected shared mailboxes in one run, or removes that access again. The current access is shown before and after the change, and a failure on one mailbox does not stop the others. Mailboxes that are not shared mailboxes are skipped, and explicit Deny entries are never changed.

## Where to find
User \ Mail \ Add Or Remove Shared Mailbox Access

## How it works

The runbook starts from the **user**: it answers "which shared mailboxes may this user access". The `delegate-*` runbooks in User/Mail start from the **mailbox** instead ("who may access this mailbox"). Use this runbook when one person needs access to many shared mailboxes, for example a new team member.

On each run the runbook:

1. Connects to Exchange Online with the Automation account's managed identity.
2. Verifies that the selected user has a mailbox. Without one the run stops before anything is changed.
3. Resolves every selected mailbox and keeps only shared mailboxes (see below).
4. Reads and prints the current access of the user on each mailbox for every selected permission (*Access before*).
5. Grants or removes each selected permission on each mailbox, one at a time.
6. Reads the access again (*Access after*) and prints a summary.

### Selecting the mailboxes

The **Shared mailboxes** field is a multi-select user picker. Shared mailboxes are user accounts with sign-in disabled, so the picker only offers member accounts whose sign-in is blocked (`accountEnabled eq false`). This list can also contain disabled regular users, for example former employees.

The runbook therefore checks every selected entry in Exchange Online and only processes mailboxes of the type **SharedMailbox**. Everything else is skipped with a reason:

- regular user mailboxes, room and equipment mailboxes
- entries without a mailbox in Exchange Online
- entries that match more than one recipient
- the user's own mailbox

Two picker entries that resolve to the same mailbox are processed once. If no shared mailbox remains, the run stops.

### Permissions

All selected permissions are applied to every selected mailbox with the same action:

- **Full access** - `Add-MailboxPermission` / `Remove-MailboxPermission` with `FullAccess`. When access is granted, **Map the mailboxes in Outlook automatically?** decides whether the mailboxes appear in the user's Outlook on their own.
- **Send As** - `Add-RecipientPermission` / `Remove-RecipientPermission` with `SendAs`. Mail sent this way shows only the shared mailbox as the sender.
- **Send on Behalf** - `Set-Mailbox -GrantSendOnBehalfTo @{Add=...}` / `@{Remove=...}`. Other trustees of the mailbox stay untouched. Recipients see "user on behalf of mailbox".

At least one permission must be selected, otherwise the run stops during parameter validation.

### Idempotent by design

Nothing is done twice and nothing fails just because it was already true. Granting a permission the user already holds, or removing one the user does not have, is reported as *unchanged*. When the current state cannot be read, the runbook calls Exchange Online anyway and lets its response decide.

### Results

The Output Data tab shows these tables:

- **Access before** and **Access after** - one row per mailbox with a column per selected permission. The values are `Yes`, `No`, `Inherited`, `Deny` or `Unknown` (the state could not be read).
- **Changes**, **Unchanged** and **Failed** - one row per mailbox and permission, with the reason for unchanged and failed entries.
- **Skipped mailboxes** - selected entries that were not processed, with the reason.
- **Summary** - counts per outcome.

A failure on one mailbox does not stop the others. If any change failed, the job still ends as failed after all mailboxes were processed, so a partial success does not look like a clean run.

## Shared mailboxes that allow sign-in

Some tenants enable sign-in for shared mailboxes. Those mailboxes do not appear in the picker. To offer all member accounts instead, override the picker filter in the runbook customization. The runbook still processes shared mailboxes only.

```json
{
    "Runbooks": {
        "rjgit-user_mail_add-or-remove-shared-mailbox-access": {
            "Parameters": {
                "SharedMailboxes": {
                    "GraphFilter": "userType eq 'Member'"
                }
            }
        }
    }
}
```

See the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization) for details.

## Notes and limitations

- **Explicit Deny entries are never changed.** A grant on a mailbox with a Deny entry for the user is reported as failed, because the Deny entry would still block the access. Remove the Deny entry in the Exchange admin center first.
- **Inherited access cannot be removed.** Access that comes from a group or role assignment is shown as `Inherited` and has to be removed there.
- **Access through groups is not shown.** The before and after tables list permissions assigned to the user directly. A user can still have access to a mailbox through a mail-enabled security group.
- **AutoMapping is set when full access is granted.** For a user who already has full access, the mapping is not changed. Remove the access and grant it again to change it.
- Outlook can take a while to show newly mapped mailboxes or the new sender options.


## Permissions
### Application permissions
- **Type**: Office 365 Exchange Online
  - Exchange.ManageAsApp

### RBAC roles
- Exchange Administrator


## Parameters
### UserName
User principal name of the user the runbook acts on. Set by the portal from the selected user.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String |

### SharedMailboxes
Shared mailboxes this user gets or loses access to. You can pick several at once; mailboxes of any other type are skipped.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String Array |

### Remove
Grant access gives this user the selected permissions on every selected mailbox, Remove access takes them away.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### FullAccess
Full access lets this user open the shared mailboxes and read and manage their content.

| Property | Value |
|----------|-------|
| Default Value | True |
| Required | false |
| Type | Boolean |

### AutoMapping
Makes the shared mailboxes appear automatically in this user's Outlook. Applies only when full access is granted.

| Property | Value |
|----------|-------|
| Default Value | True |
| Required | false |
| Type | Boolean |

### SendAs
Send As lets this user send email that appears to come from the shared mailbox itself.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |

### SendOnBehalf
Send on Behalf lets this user send email for the shared mailbox. Recipients see this user's name "on behalf of" the mailbox.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |


[Back to Table of Content](../../../README.md)

