# Add Or Remove SharePoint SiteCollection App Permission

Grant or remove a Sites.Selected app permission on a site collection

## Detailed description
Grants an Entra ID app Read, Write, Manage or FullControl access to one SharePoint site collection, or removes it again. Apps with the Sites.Selected permission reach only the sites granted this way, with application and delegated access. An existing permission of the app is changed to the selected level, not added a second time. Removing deletes all permissions of the app on the site. The permissions are shown before and after the change.

## Where to find
Org \ Collab \ Add Or Remove SharePoint SiteCollection App Permission

## Parameter behaviour

- Use this runbook for apps that have the permission `Sites.Selected` (Microsoft Graph or SharePoint). Such an app has no access to any site until it is granted a permission on a site collection with this runbook.
- The same grant is used for both kinds of `Sites.Selected`:
  - Application permission (no signed-in user): the app gets exactly the granted level on the site.
  - Delegated permission (on behalf of a user): the granted level and the signed-in user's own permissions on the site are intersected. The app never gets more than the user has, and the user never gets more than the granted level through the app.
- `SiteUrl` must point at a site collection root (for example `https://contoso.sharepoint.com/sites/project`), not at a sub-site.
- `Action` = Add: if the app has no permission on the site, a new one with the selected level is created. If it already has one, it is changed to the selected level (also a downgrade, e.g. from FullControl to Read). If it already has exactly this level, nothing is changed.
- `Action` = Remove: every permission of the app on the site is removed. `Permission` and `DisplayName` are ignored.
- `DisplayName` is only stored when a new permission is created. If it is empty, the app's name from Entra ID is used, or the App ID if the name cannot be read.
- Permission levels: Read and Write give access to the content, Manage also allows managing lists and libraries, FullControl gives full control of the site collection.


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - Sites.FullControl.All
  - Application.Read.All *(optional)*


## Parameters
### SiteUrl
Full URL of the site collection, e.g. https://contoso.sharepoint.com/sites/project.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String |

### AppId
Application (client) ID of the Entra ID app registration that has the Sites.Selected permission.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String |

### Action
"Add" grants the permission or changes an existing one to the selected level. "Remove" deletes all permissions of the app on the site.

| Property | Value |
|----------|-------|
| Default Value | Add |
| Required | false |
| Type | String |

### Permission
Permission level to grant: Read, Write, Manage or FullControl. Only used with Add.

| Property | Value |
|----------|-------|
| Default Value | Read |
| Required | false |
| Type | String |

### DisplayName
Name stored with the permission so it can be recognized later, e.g. "Move-IT Automation - Write". It does not have to match the app name. Leave empty to use the app's name from Entra ID. Only used when a new permission is created.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |


[Back to Table of Content](../../../README.md)

