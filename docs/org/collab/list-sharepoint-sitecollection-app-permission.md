# List SharePoint SiteCollection App Permission

List the apps with Sites.Selected access to a site collection

## Detailed description
Lists every Entra ID app that was granted access to one SharePoint site collection, as used by apps with the Sites.Selected permission. Each entry shows the display name stored with the permission, the App ID, the permission level and the permission ID. Nothing is changed.

## Where to find
Org \ Collab \ List SharePoint SiteCollection App Permission

## Parameter behaviour

- `SiteUrl` must point at a site collection root (for example `https://contoso.sharepoint.com/sites/project`), not at a sub-site.
- Lists the permissions that were granted to apps with the permission `Sites.Selected` (application or delegated), for example with the runbook Add Or Remove SharePoint SiteCollection App Permission. Apps with tenant-wide permissions such as `Sites.Read.All` are not listed, because they have no entry on the site.
- The display name is the name stored with the permission when it was granted. It can differ from the app's name in Entra ID.


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - Sites.FullControl.All


## Parameters
### SiteUrl
Full URL of the site collection, e.g. https://contoso.sharepoint.com/sites/project.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | true |
| Type | String |


[Back to Table of Content](../../../README.md)

