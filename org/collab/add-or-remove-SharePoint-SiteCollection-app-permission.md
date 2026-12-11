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
