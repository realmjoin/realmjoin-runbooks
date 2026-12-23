# Add Or Remove Multiple Users

Add several users to this group or remove them in one run

## Detailed description
Adds all selected users as members of this group or removes them. Works for security groups and Microsoft 365 groups in Entra ID as well as for distribution groups and mail-enabled security groups in Exchange Online. Users who are already in the desired state stay as they are. If a single user cannot be changed, the others are still processed and the run ends as failed with the reasons.

## Where to find
Group \ General \ Add Or Remove Multiple Users

## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - GroupMember.ReadWrite.All
  - User.Read.All
- **Type**: Office 365 Exchange Online
  - Exchange.ManageAsApp *(optional: Mail-enabled groups)*

### RBAC roles
- Exchange Administrator *(optional: Mail-enabled groups)*


## Parameters
### GroupID
Object ID of the group the runbook acts on. Set by the portal from the selected group.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String |

### UserIds
One or more users who are added to or removed from the group.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String Array |

### Remove
Add makes the selected users members. Remove takes their membership away.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |


[Back to Table of Content](../../../README.md)

