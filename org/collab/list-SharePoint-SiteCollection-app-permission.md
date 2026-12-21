## Parameter behaviour

- `SiteUrl` must point at a site collection root (for example `https://contoso.sharepoint.com/sites/project`), not at a sub-site.
- Lists the permissions that were granted to apps with the permission `Sites.Selected` (application or delegated), for example with the runbook Add Or Remove SharePoint SiteCollection App Permission. Apps with tenant-wide permissions such as `Sites.Read.All` are not listed, because they have no entry on the site.
- The display name is the name stored with the permission when it was granted. It can differ from the app's name in Entra ID.
