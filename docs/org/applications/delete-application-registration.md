# Delete Application Registration

Delete an application registration and its service principal

## Detailed description
Deletes an application registration from Entra ID together with its service principal. Groups assigned to the application are listed and kept; on request, groups that are assigned to no other application and assign no licenses are deleted as well. Applications that still sign users in stop working immediately.

## Where to find
Org \ Applications \ Delete Application Registration

## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - Application.ReadWrite.OwnedBy
  - Group.ReadWrite.All

### RBAC roles
- Application Developer


## Parameters
### ClientId
Client ID (appId) of the application registration to delete.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String |

### DeleteAssignedGroups
Also deletes the assigned groups that are assigned to no other application, assign no licenses and cannot hold Entra ID roles. All other groups are kept and listed. Deleted security groups cannot be restored.

| Property | Value |
|----------|-------|
| Default Value | False |
| Required | false |
| Type | Boolean |


[Back to Table of Content](../../../README.md)

