# RealmJoin Runbooks Changelog

## 2026-12-28

- Update **Set SharePoint SiteCollection Settings** Runbook in Org/Collab (v1.1.0)
  - Add `DenyAddAndCustomizePages` to allow or block custom script (NoScript) on a site; SharePoint resets an allowed site to blocked within 24 hours.
  - Allowing custom script on a user's OneDrive is rejected, because SharePoint does not support it.
- Update **Remove Inactive Guests From SharePoint (Scheduled)** Runbook in Org/Collab (v1.2.1)
  - Scans large tenants faster: only the guests of each site are read instead of all users with their groups and alerts.

## 2026-12-22

- Add **Add Or Remove Multiple Users** Runbook in Group/General (v1.0.0)
  - Adds or removes several users in one run, chosen with a user picker, for Entra ID groups and for mail-enabled groups in Exchange Online.
  - Leaves users as they are who are already in the desired state, continues when a single user fails and lists the result per user in Output Data.
  - Stops before any change for dynamic, synchronized and role-assignable groups.
- Add **Report CA Excluded Users (Scheduled)** Runbook in Org/Security (v1.0.0)
  - Lists every user who is excluded from an active or report-only Conditional Access policy, directly or through a group including nested groups.
  - Shows the exclusions per policy with groups, roles and guest types, and deleted users and groups that are still listed in a policy.
  - Can send the report by email or provide it as a download link.
- Update **Report Expiring Application Credentials (Scheduled)** Runbook in Org/Applications (v1.7.1)
  - Also lists the active SAML signing certificates of enabled enterprise applications; existing schedules include them without a change.
  - New credential type "SAML signing certificates only".
  - The email names the selected credential type as in the run dialog and states when no file is attached because nothing matches.
- Update **Backup Conditional Access Policies** Runbook in Org/Security (v1.1.1)
  - Exports every policy when several policies have the same name; the file name of each further one ends with the policy ID.
  - Also exports policies that use a preview feature, in the format of the Graph beta endpoint.
  - Shows the number of exported policies.
- Evaluate Conditional Access policies more precisely when checking the Intune enrollment readiness
  - Evaluates the device platforms of a Conditional Access policy, so policies for other platforms no longer count as blockers.
  - Includes Conditional Access policies that use a preview feature.
  - Shows policies that only apply at an elevated insider risk as information, and recognizes guests by their user type.
  - Affected runbooks:
    - **Check Intune Enrollment Readiness** - User/General (v1.0.2)
    - **Report Intune Enrollment Readiness** - Org/General (v1.2.4)
- Skip role-assignable groups when removing group memberships
  - Lists the skipped groups, because RealmJoin cannot change their members.
  - Affected runbooks:
    - **Offboard User Permanently** - User/General (v1.4.1)
    - **Convert To Shared Mailbox** - User/Mail (v1.1.1)
- Support the tenant setting for the storage subscription and report the reason of errors in three more runbooks
  - Uploads the report to the subscription in the optional tenant setting `RJReport.StorageAccount.SubscriptionId`; without the setting nothing changes.
  - Writes the reason of every error that ends the job to the error stream, so a RealmJoin API caller sees it in the job streams.
  - Affected runbooks:
    - **Cleanup Inactive Guests (Scheduled)** - Org/Security (v1.1.0)
    - **Fix SharePoint User ID Mismatch** - Org/Collab (v1.1.0)
    - **Remove Inactive Guests From SharePoint (Scheduled)** - Org/Collab (v1.2.0)

## 2026-12-21

- Add **Add Or Remove SharePoint SiteCollection App Permission** Runbook in Org/Collab (v1.0.0)
  - Grants an Entra ID app with the Sites.Selected permission Read, Write, Manage or FullControl on a site collection, or removes it.
  - Changes an existing permission of the app to the selected level instead of creating a second one, and changes nothing if the level already matches.
  - Uses the app's name from Entra ID as display name of a new permission when none is given.
  - Shows the permissions of the app on the site before and after the change.
- Add **List SharePoint SiteCollection App Permission** Runbook in Org/Collab (v1.0.0)
  - Lists all apps with a Sites.Selected permission on a site collection with display name, App ID, permission level and permission ID, also as a table in Output Data.
- Update **Offboard User Permanently** Runbook in User/General (v1.4.0)
  - Removes the user only from groups they are a direct member of; groups inherited through a nested group are no longer touched.
  - The group membership export lists all groups including inherited ones, each marked as `Direct` or `Inherited` in the new field `membershipType`.
  - Group ownerships: a Microsoft 365 group always keeps a user as owner. The replacement is added before the user is removed, and the removal is retried while Microsoft Graph still reports that the group needs an owner.
  - A group whose ownership cannot be changed no longer stops the run; it is listed for manual follow-up and the runbook continues.
- Update **Monitor Service Health (Scheduled)** Runbook in Org/General (v1.6.0)
  - Opens the issue with a button that links to the Microsoft 365 admin center at admin.cloud.microsoft.
  - Shows every update of the issue in full, newest first, instead of only the beginning of the latest update.
- Update **Add Or Remove Owner** Runbook in Group/General (v1.0.4)
  - Makes a new owner also a member only in Microsoft 365 groups; in security groups the user becomes an owner without getting the group's access, licenses or policies.
  - Stops before a change when the user, the group or its owners cannot be read, and reports a failed owner or member change with the Graph error.
  - Stops with a clear message instead of a failed request when the user is the last owner, which Entra ID does not allow to remove.
- Update **Delete Application Registration** Runbook in Org/Applications (v1.1.0)
  - Keeps the groups assigned to the application by default and lists them in the Output Data table "Assigned groups".
  - New option "Delete assigned groups?" deletes only the groups that are assigned to no other application, assign no licenses and cannot hold Entra ID roles.
  - Ends as failed when an assigned group cannot be deleted; with the option on it stops before any change when the assignments cannot be read.
- Update **Offboard User Temporarily** Runbook in User/General (v1.3.0)
  - Stops before any change when the planned license or group changes would leave the user's mailbox without an Exchange Online license, which would delete the mailbox after 30 days.
  - Checks the license of "Group to add or keep" with the optional permission Organization.Read.All when the user does not hold that license yet.
  - Skips role-assignable groups as described and lists them.
  - Ends as failed and names the steps when removing a group or the licenses fails.

## 2026-12-16

- Update **Add Application Registration** Runbook in Org/Applications (v1.0.3)
  - Switching the sign-in type clears the redirect URI and SAML fields of the other types, so only the values of the chosen type are applied.
  - The SAML fields show their labels such as "SAML reply URL"; SAML sign-in follows the "Sign-in type" choice without a separate switch.
  - Checks for an existing application also when its name contains an apostrophe and stops with the Graph error when the check fails.
  - Calls Microsoft Graph with `Connect-MgGraph` and `Invoke-MgGraphRequest` and requires Microsoft.Graph.Authentication 2.41.2.
  - Assigns a newly created access group to the application also when Entra ID needs a moment to know the group.
- Update **Update Application Registration** Runbook in Org/Applications (v1.1.2)
  - Writes the entered web redirect URIs for the sign-in type "Web".
  - Waits 20 seconds after switching the service principal to SAML sign-in, so the following changes find it ready.
  - Switching the sign-in type clears the redirect URI and SAML fields of the other types, so only the values of the chosen type are applied.
  - Stops with the Graph error when the application, its service principal or its user assignments cannot be read.
  - Calls Microsoft Graph with `Connect-MgGraph` and `Invoke-MgGraphRequest` and requires Microsoft.Graph.Authentication 2.41.2.
- Update **Create Temporary Access Pass** Runbook in User/Security (v2.0.0)
  - Refuses users with an active or eligible Entra ID role or in a role-assignable group, lists the reasons and names the privileged runbook.
  - Needs RoleManagement.Read.Directory, GroupMember.Read.All and PrivilegedEligibilitySchedule.Read.AzureADGroup and stops when one is missing.
  - Shows a failed notification email as a warning in the runbook output.
  - Calls Microsoft Graph with `Connect-MgGraph` and `Invoke-MgGraphRequest` and requires Microsoft.Graph.Authentication 2.41.2.
- Add **Create Temporary Access Pass** Runbook in User/Privileged (v1.0.0)
  - Creates a Temporary Access Pass also for admin accounts, for members of the group in the tenant setting `RJPrivileged.OperatorGroupId` only.

## 2026-12-15

- Update **Export Non Compliant Devices** Runbook in Org/General (v1.1.1)
  - The full CSV lists every failing setting of a policy in a row of its own, so each row names its own setting and status.
  - Reads all pages of the per-device compliance reports, so devices with many policies or users and policies with many failing settings are complete.
- Update **Enrolled Devices Report (Scheduled)** Runbook in Org/General (v1.1.1)
  - Grouping by an attribute named like the fixed columns Serial, User or Model, such as the device model, works and adds the column `<attribute> (group)`.
  - The date column and the sort order follow the chosen criterion: `APAssignmentDate` for the Autopilot profile assignment, `IntuneEnrolledDate` for the Intune enrollment.
  - With the Autopilot criterion and grouping by user the CSV date column is now `APAssignmentDate`; evaluations that read `IntuneEnrolledDate` need an update.
  - Lists Autopilot devices that never enrolled as not enrolled, so the report completes instead of counting them as failed device lookups.
  - Needs only Device.Read.All instead of Device.ReadWrite.All to read the Entra ID devices.
- Update **List Inactive Devices** Runbook in Org/Security (v1.1.1)
  - Every device has the owner columns, empty for devices without a primary user or owner, so the CSV always contains them.
  - Shows the first registered owner for devices with several owners and fills the country column when listing by last sign-in.
- Update **Wipe Device** Runbook in Device/General (v1.2.0)
  - Checks the Entra ID, Intune and Autopilot records before the first change and stops with the actual error when a lookup fails.
  - Wipes or deletes the Intune record first, then removes the Autopilot registration and changes the Entra ID device last.
  - Stops without changes when a requested wipe or Intune deletion finds no Intune record or several; several records are listed with last sync.
  - Finds the Autopilot registration of hybrid joined devices by serial number and removes it only on a unique exact match.
  - Finds compliance exclusion groups with an apostrophe in the name and stops when the group or membership check fails.
  - Notes after sending a wipe that the device runs it at its next contact and that Intune shows whether it worked.
- Update **Outphase Device** Runbook in Device/General (v1.1.0)
  - Checks the Entra ID, Intune and Autopilot records before the first change and stops with the actual error when a lookup fails.
  - Wipes or deletes the Intune record first, then removes the Autopilot registration and changes the Entra ID device last.
  - Stops without changes when a requested wipe or Intune deletion finds no Intune record or several; several records are listed with last sync.
  - Finds the Autopilot registration of hybrid joined devices by serial number and removes it only on a unique exact match.
  - Stops before any change when the Defender for Endpoint lookup for the exclusion tag fails, and tags the machine seen last.
  - Notes after sending a wipe that the device runs it at its next contact and that Intune shows whether it worked.
- Update **Outphase Devices** Runbook in Org/Devices (v1.3.0)
  - Checks each device in Entra ID, Intune, Autopilot and Defender for Endpoint first, then changes Intune, Autopilot and Entra ID last.
  - Skips the remaining steps of a device when one step or lookup fails, shows the result per device in a summary and ends the run as failed.
  - Skips and lists devices and serial numbers with several Intune, Autopilot or Entra ID records.
  - Removes an Autopilot registration by serial number only on an exact match and tags the Defender for Endpoint machine seen last.
  - Reports serial numbers whose Intune device has no Entra ID device as failed and ignores empty and duplicate entries in the list.
  - Notes in the summary how many wipes were sent and that Intune shows whether they worked on the devices.
- Update **Bulk Delete Devices From Autopilot** Runbook in Org/General (v1.0.2)
  - Deletes a registration only when its serial number matches exactly; empty entries and duplicates in the list are ignored.
  - Lists serial numbers that match several registrations and skips them; a failed search or deletion ends the run as failed.
  - Shows the serial number and ID of each deleted registration and a summary of deleted, not found and failed serial numbers.
- Update **Bulk Retire Devices From Intune** Runbook in Org/General (v1.0.2)
  - Requires the permission DeviceManagementManagedDevices.PrivilegedOperations.All, which the retire action needs.
  - Ignores empty entries and duplicates in the list and skips serial numbers that match several Intune devices, listing them.
  - Shows a summary of retired, not found and failed serial numbers and ends the run as failed when a search or retire fails.
- Update **Assign Groups By Template** Runbook in User/General (v1.0.2)
  - Ignores empty entries and blanks in the group list and accepts only group object IDs when display names are switched off.
  - Checks every group of the template before the user is added to any of them and shows the actual error when a group cannot be read.
  - Finds groups whose display name contains an apostrophe.
  - Continues with the remaining groups when adding to one group fails, names the failed groups and ends the run as failed.
- Update **Assign Groups By Template (Scheduled)** Runbook in Org/General (v1.0.2)
  - Ignores empty entries and blanks in the group list and accepts only group object IDs when display names are switched off.
  - Checks every group of the template before the first user is added and shows the actual error when a group cannot be read.
  - Finds groups whose display name contains an apostrophe.
  - Continues with the remaining groups when an update fails, lists the users that were not added and ends the run as failed.
- Update **Add Devices Of Users To Group (Scheduled)** Runbook in Org/General (v1.1.2)
  - Reports every device that could not be added with its name and the Graph error, shows a summary and ends the run as failed.
  - Finds user and device groups whose display name contains an apostrophe and adds a device of several users only once.
  - Declares Device.Read.All, which the platform filter needs to read the operating system and join type of the users' devices.
  - The Android option includes Android Enterprise and AOSP devices, which Entra ID reports as AndroidEnterprise and AndroidAOSP.
- Update **Add Primary Users Of Devices To Group (Scheduled)** Runbook in Org/General (v1.3.0)
  - The iOS option includes iPadOS devices, so primary users of iPads are added to the target group and stay in it.
  - The summary shows the actual number of added and removed users, lists every failed change with the Graph error and ends the run as failed.
  - A report-only run shows the planned changes as "Would add" and "Would remove"; its email lists Mail.Send and Organization.Read.All as optional permissions.
  - Switching "Filter eligible users by group?" to "No" clears the chosen include and exclude groups, so all primary users are considered.
- Update **Unenroll Updatable Assets (Scheduled)** Runbook in Group/Devices (v1.2.0)
  - Unenrolls devices by their Entra ID device ID, which Windows Update for Business uses; the managed identity needs the additional permission Device.Read.All.
  - Shows "Triggered" only for successful calls and the Graph error for failed ones; devices that are not registered are reported as nothing to unenroll.
  - Ends with a summary and fails the run when a device could not be unenrolled or the devices of a user could not be read.
  - Explains a refusal (403) of the Windows Update for Business deployment service with the permission and the tenant prerequisites it needs.
- Update **Add User** Runbook in Org/General (v1.0.2)
  - Generates a random 16-character start password with upper and lower case letters, digits and symbols when none is given.
  - Stops with an error when the tenant details or the availability of the sign-in name cannot be read.
  - Finds groups whose name contains an apostrophe; a group that is ambiguous or cannot be looked up is skipped with an error naming the cause.
  - Derives the sign-in name also from names with accented letters, which lose their accent; characters a sign-in name cannot hold are left out.
  - Stops before creating anything when the sign-in name is already taken.
  - Reports a failed archive mailbox or distribution list step and lists every step that was not completed above the start password.
  - Waits for the new mailbox only once; without a mailbox the archive and distribution list steps are listed as open.
- Update **Reset Password** Runbook in User/Security (v1.1.1)
  - Generates a random 16-character password with upper and lower case letters, digits and symbols for every reset.
- Update **Reset MFA** Runbook in User/Security (v1.4.0)
  - Retries every remaining phone, Authenticator, software OATH and FIDO2 method in each of the up to four passes.
  - Reports success and emails the user only when none of these methods is left; otherwise the run fails without notifying the user.
  - Sends the notification email in German to users with usage location DE when no language is preset.
  - The notification email names the removed method types, and the output lists other sign-in methods that stay registered.
- Update **Convert To Shared Mailbox** Runbook in User/Mail (v1.1.0)
  - Turns a mailbox back into a regular mailbox only when it is a shared mailbox; for a user, room or equipment mailbox the run stops before anything changes.
  - Keeps the groups that assign the mailbox's licenses when it needs a license and no license group for Exchange Online Plan 2 is assigned.
- Update **Add Or Remove Teams Mailcontact** Runbook in Org/Mail (v1.0.3)
  - Updates the email addresses of the mail contact also when its name matches the alias or display name of another recipient.
  - Names a new mail contact after its friendly address, such as "info@contoso.com" with the alias "info.contoso.com", which no other recipient uses; the address book name stays the part before the @. Addresses longer than 64 characters use that part, numbered when taken.
  - Stops with the Exchange Online error when looking up, creating or updating the mail contact fails.
- Update **Hide Mailboxes (Scheduled)** Runbook in Org/Mail (v1.0.4)
  - Hides or shows all Bookings calendars, also in organizations with more than 1000 of them.
  - Continues with the next calendar when one cannot be updated, shows how many were updated and failed, and ends the run as failed when one failed.
- Update **Sync Device Serialnumbers To Entraid (Scheduled)** Runbook in Org/Devices (v1.1.0)
  - Matches each Intune device to its Entra ID device by device ID, so devices with the same display name each get their own serial number.
  - Skips and counts Intune devices without an Entra ID device ID, without a matching Entra ID device or with an ambiguous device ID.
  - Handles large tenants faster by looking up the Entra ID devices by device ID instead of searching the full list for every device.
  - Ends as failed after the summary and the report when the serial number could not be written for a device, and names the devices.
- Update **Sync MFA Secure Users To Group (Scheduled)** Runbook in Org/Security (v1.7.0)
  - Stops before any change when no user qualifies but the group has user members, for example after a typo in the secure methods override; a dry run still shows the removals.
  - Stops before any change when an admin role holder, a role-assignable group or an excluded user cannot be looked up.
- Update **Notify Users About Stale Devices (Scheduled)** Runbook in Org/Devices (v1.8.0)
  - The user filter includes members of nested groups in the include and exclude groups.
  - An include group without users means that no user is notified, and a group that cannot be read stops the run before any email is sent.
  - With the user filter on, a user who cannot be looked up is not notified.
  - The iOS option also covers devices that report iPadOS.
- Update **Cleanup Autopilot Devices (Scheduled)** Runbook in Org/Devices (v1.4.1)
  - A device whose Intune contact history cannot be read is never deleted; it is listed as "Not evaluated" and the run ends as failed after the report.
  - The run also ends as failed after the report when Autopilot or Entra ID deletions fail, and names their serial numbers.
- Update **Delete Stale Devices (Scheduled)** Runbook in Org/Devices (v2.4.0)
  - The iOS option also covers devices that report iPadOS: stale iPads are now listed and, with deletion switched on, deleted.
  - Summary, email and Output Data count iOS and iPadOS devices together as "iOS/iPadOS devices".
  - A device that never checked in counts from its enrollment date, so one enrolled less than the set number of days ago is kept and counted as skipped.
- Update **Dedup Device Names (Scheduled)** Runbook in Org/Devices (v1.1.0)
  - Leaves a duplicate name unchanged when all its records have the same serial number (stale records of one re-enrolled device) and lists it.
  - Empty and placeholder serial numbers such as "Default string" do not count as the same serial number; such duplicates are renamed as usual.
  - Writes the new name to Intune and Windows Autopilot only when Intune can rename the device, so both keep the same name for skipped devices.
  - The summary counts duplicates that are personally owned or on another platform and duplicates with a pending rename on their own lines.
  - New "Action" choice "Only list duplicate devices" shows which devices would be renamed and changes nothing; existing schedules keep renaming.
  - "Device name prefix" and "Total name length" are needed only for renaming.
  - Lists every record of a duplicate name with its result in the Output Data table "Duplicate device names".
  - Does not rename a device again while its last rename waits for a restart (done within the last 14 days), so later runs keep the new name.
  - Stops before any change when a Windows device would get a name longer than 15 characters, with other characters than letters, digits and hyphens, or with digits only.
  - Picks one of the free names when the prefix leaves three or fewer random digits, instead of giving up after 100 random attempts.

## 2026-12-11

- Show runbook categories and names in the generated runbook documentation as in the RealmJoin Portal
  - Categories of several words appear with spaces, for example "Agent Identity".
  - Product names keep their spelling in runbook names, for example "Check OneDrive Status" and "List SharePoint SiteCollections".

## 2026-12-10

- Add **Notify Users About Expiring Passwords (Scheduled)** Runbook in Org/Security (v1.0.0)
  - Emails enabled member users on fixed days before their Entra ID password expires (default 14, 7, 3 and 1 days), based on the domain's expiry policy.
  - Skips users synced from on-premises Active Directory by default; users with an Entra ID enforced expiry can be included.
  - Skips external users, federated domains, passwords that never expire and domains without an expiry value, and names the reason in the summary.
  - Built-in email in English or German; a custom subject and text with placeholders can be set in the runbook customization.
  - Optional include and exclude groups, a dry run that only lists who would get an email, and a test recipient that receives every email.
  - Lists expiring and expired passwords, the policy per domain and a summary as Output Data tables.
- Add **List Inactive Applications (Scheduled)** Runbook in Org/Applications (v1.0.0)
  - Lists applications without a sign-in for a given number of days, including never used ones, and optionally those without an enabled user as owner.
  - Filters by own, third-party or Microsoft applications and optionally by critical API permissions or Entra ID roles assigned for the whole tenant.
  - The critical permission and role lists are predefined and can be replaced with the tenant settings `CriticalAppAccess.ApiPermissions` and `CriticalAppAccess.EntraRoles`.
  - Owner filter: ignore the owner, only own applications without owner whatever their usage, or inactive applications plus own applications without owner.
  - Owners are checked for own applications only; disabled users and apps as owner do not count, third-party and Microsoft applications show "Not checked".
  - Treats P2P Server, which Entra ID creates in every tenant for the device registration, as a Microsoft application.
  - Shows the results as Output Data tables, can send them by email or as a download link, and replaces List Inactive Enterprise Applications.
- Update **List Inactive Enterprise Applications** Runbook in Org/Applications (v1.6.1)
  - Points to its successor List Inactive Applications (Scheduled) in the synopsis, the description and on every run; the runbook will be removed in a later release.

## 2026-12-03

- Add **Add Or Remove Shared Mailbox Access** Runbook in User/Mail (v1.0.0)
  - Grants or removes full access, Send As and Send on Behalf for this user on several shared mailboxes in one run.
  - Processes only shared mailboxes; other mailbox types, unknown entries and the user's own mailbox are skipped with a reason.
  - Shows the access before and after the change and the changed, unchanged, failed and skipped entries as Output Data tables.
  - Reports the result from the access read after the change and keeps informational Exchange Online warnings in the job log.

## 2026-12-02
- Update **Rename Devices By Group Tag (Scheduled)** Runbook in Org/Devices (v1.1.0)
  - The name template accepts `%RAND:x%` for x random digits, so names like `%GROUPTAG%LTP9%RAND:3%` are possible; `%SERIAL%` is optional when `%RAND:x%` is used and the 15-character limit is still enforced.
  - A device whose current name already fits the template, with any digits in the random part, keeps it, so random names stay stable between runs.
  - The name template and the keep patterns accept `%GROUPTAG:x%` for the first x characters of the group tag, for example `%GROUPTAG:3%-%SERIAL%`.
  - New optional parameter "Keep names matching" (`KeepNamePattern`): devices whose current name matches one of the patterns, for example `%GROUPTAG%LTP*`, keep their name and are not renamed after a template change.
  - Defaults are unchanged; existing schedules behave as before.
- Update **Auto Approve Driver Updates (Scheduled)** Runbook in Org/Devices (v1.6.0)
  - Add optional parameter `MinimumDriverAge` to approve only drivers released at least that many days ago, holding back new drivers for a while.
  - Combine with `MaximumDriverAge` to limit approval to a release-date window; a minimum larger than the maximum stops the run before anything is approved.
  - List the minimum age under "Filters Applied" in the report email.
  - The "Dry run?" option is a Yes/No toggle like in the other runbooks; existing schedules keep their setting.


## 2026-12-01

- Update **Rename Devices By Group Tag (Scheduled)** Runbook in Org/Devices (v1.1.0)
  - Add placeholder `%RAND:x%` to the name template as an alternative to `%SERIAL%`, for example `%GROUPTAG%-%RAND:3%`; random names avoid every name already used in Intune or Autopilot
  - Names that already fit the template keep their digits, so random names stay stable between runs
  - Add parameter **KeepNamePattern**: devices whose current name matches one of these patterns (`*` as wildcard, `%GROUPTAG%` for the group tag of the device) keep their name
- Update **Report SharePoint Tenant Storage (Scheduled)** Runbook in Org/Collab (v1.6.0)
  - Lists active and archived (Microsoft 365 Archive) site collections separately, because archived sites do not count against the tenant storage quota
  - Shows the archived storage and the combined active and archived storage in the run output, the Output Data tab and the alert email
  - **TopSiteCount** now applies separately to active and archived sites
- Add **List SharePoint SiteCollections** Runbook in Org/Collab (v1.0.0)
  - Lists all site collections of the tenant with Get-PnPTenantSite: all sites, SharePoint sites only or OneDrives only; nothing is changed
  - Shows the most important properties in the Output Data tab, grouped into General, Sharing, Access and security, and Storage and versioning
  - Offers all properties of every site as a CSV download link; all storage values are converted to GB
  - Add option to read every site individually, which fills owner email, sensitivity label and subsite count; slow in large tenants, off by default
- Add **Get SharePoint Tenant Settings** Runbook in Org/Collab (v1.0.0)
  - Lists all SharePoint and OneDrive tenant settings with Get-PnPTenant; nothing is changed
  - Groups the settings into General, Sharing, Access and security, Information protection, Storage and versioning, OneDrive and sync, Copilot and AI, and Features and display
  - Shows enum values by name and lists the settings in the Output Data tab; settings without a category are listed under Other, never left out
- Add **Set SharePoint SiteCollection Settings** Runbook in Org/Collab (v1.0.0)
  - Changes the settings of a site collection or OneDrive given by its URL with Set-PnPTenantSite
  - Changes a single setting or any combination of the 22 supported settings in one run; settings that are not filled in keep their current value
  - Covers lock state, sharing, link and guest expiration, storage quota, title, site collection administrators, sensitivity label, Copilot and search restrictions and more
  - Shows the value before and after the change for every changed setting
- Add **Get SharePoint SiteCollection Settings** Runbook in Org/Collab (v1.0.0)
  - Lists all settings of a site collection or OneDrive given by its URL with Get-PnPTenantSite; nothing is changed
  - Groups the settings into General, Sharing, Access and security, Storage and versioning, and Pages and display
  - Shows enum values by name and lists the settings in the Output Data tab; settings without a category are listed under Other, never left out

## 2026-11-25

- Add new runbook category **Agent Identity** in Org for Microsoft Entra Agent ID identities and blueprints
  - All runbooks require `RealmJoin.RunbookHelper` 0.8.10 and `Microsoft.Graph.Authentication` 2.41.2; the required Graph permissions are listed in the `.permissions.json` file next to each runbook
  - The report runbooks can optionally send the report by email (sender from `RJReport.EmailSender`, branding from the `RJReport.Branding.*` settings)
- Add **Add Or Remove Sponsor Owner** Runbook in Org/Agent Identity
  - Adds or removes sponsors or owners on agent identities and blueprints
  - Revalidates the target and every directory object and enforces the allowed object types for owners and sponsors
- Add **Create Blueprint** Runbook in Org/Agent Identity
  - Creates an agent identity blueprint and its blueprint principal; sponsors are mandatory
  - Optional owners, manager applications, tags and description are validated before they are added
- Add **Create Identity** Runbook in Org/Agent Identity
  - Creates an agent identity from an existing blueprint with mandatory sponsors and optional owners
  - Retries only throttling and recognized directory propagation failures
- Add **Report CA Targets (Scheduled)** Runbook in Org/Agent Identity (v1.0.1)
  - Lists which Conditional Access policies include or exclude agent identities and blueprint principals
  - Reports filters and unknown selectors as Unknown instead of evaluating them; does not infer effective protection or OBO coverage
- Add **Report Inventory (Scheduled)** Runbook in Org/Agent Identity (v1.0.2)
  - Inventories agent identities, blueprints, blueprint principals and agent users with sponsors, owners, tags, manager applications and state
  - Warns when app-only creation approaches the documented limit of 250 identities per blueprint
- Add **Report Signins (Scheduled)** Runbook in Org/Agent Identity (v1.0.2)
  - Reports retained agent identity sign-in events for an explicit UTC time window, summarized by result, resource and identity
- Add **Report Sponsors (Scheduled)** Runbook in Org/Agent Identity (v1.0.2)
  - Reports agent identities and blueprints with missing, disabled, deleted or guest sponsors; lookup failures stay Unknown
- Add **Transfer Sponsorships** Runbook in Org/Agent Identity
  - Finds the agent identity and blueprint sponsorships held by a user and reports them by default
  - Execute mode requires explicit confirmation, adds the new sponsor before removing the old one, enforces a cap and is idempotent
- Add **Cleanup Duplicate Intune Devices (Scheduled)** Runbook in Org/Devices (v1.0.0)
  - Finds Intune devices that share a serial number and deletes the older records, keeping the one that synced most recently
  - Deletes only the Intune record; the Entra ID device and the Autopilot registration stay
  - Skips records it cannot clearly identify as older, such as ties, a newest record that has not synced yet, or records with different manufacturers, models or platforms, and lists them with the reason
  - Limits the check by platform, device name prefix and included or excluded serial numbers, and deletes a record only after a minimum number of days without sync
  - Runs in WhatIf mode by default and deletes nothing when more devices would be removed than the configured maximum
  - The report can be sent by email or provided as a download link, as CSV, Excel or both

## 2026-11-23
- Update **Delegate Send As Runbook** in User/Mail
  - Add support for granting or removing Exchange Online Send As for multiple delegates in a single run via a multi user picker. The picker returns user principal names, so selected delegates are readable in the runbook log from the first line on.
  - Skip delegates without a mailbox instead of aborting the run, and treat already-granted or already-absent delegations as no-ops.
  - Print a per-delegate summary of changed, unchanged, failed, and skipped delegations; the run reports a failure if any delegate could not be processed, so a partial success is visible instead of being reported as a clean run.

## 2026-11-18

- Update **Disable Auto Approve Driver Updates** Runbook in Org/Devices
  - Add Parameter Category to differentiate between Recommended or Other Drivers

## 2026-11-17

- Add **Report SharePoint Retention Storage (Scheduled)** Runbook in Org/Collab (v1.0.0)
  - Measures the hidden Preservation Hold library that retention policies, retention labels and holds create in SharePoint sites and OneDrives
  - Compares the retention storage of every site with the total storage the site uses
  - Analyzes one site collection ad hoc, or all sites, SharePoint sites only or OneDrives only for a scheduled analysis
  - Lists the retention storage of the whole tenant, a breakdown by site type and the top 10 sites by retention storage
  - Offers the complete data set as CSV download link (enabled by default) and optionally sends it by email
  - Names every gap: sites that are skipped or cannot be read are listed and counted, never silently left out

## 2026-11-12

- Add **Report Access Package Assignments (Scheduled)** Runbook in Org/Security (v1.0.0)
  - Lists all access packages of Entra ID entitlement management, or those matching a package or catalog name filter with * as wildcard, such as a name prefix
  - Lists every assignment of users, guests and service principals and shows whether it came from a user request, an admin or an auto-assignment policy
  - Shows state, start, end and days left per assignment and counts assignments that expire within 30 days or failed to deliver
  - Adds tables for open requests, the groups, applications and SharePoint sites each package grants, and the assignment policies with approval and reviews
  - Counts expired assignments and optionally lists them in a separate table; the report can be sent by email or as a download link
  - Names every gap: lists that cannot be read completely are noted per access package and counted, never skipped

## 2026-11-09

- Update **Check Updateable Assets** Runbook in Group/Devices
  - Output the list to Output Data
- Add **Report Shared Channel Members (Scheduled)** Runbook in Org/Collab (v1.0.0)
  - Lists the shared channels hosted by the teams of the tenant with one row per member, including owners, guests and people from other tenants
  - Shows whether a person was added directly or reaches the channel through a team it is shared with, and names that team
  - Offers one table for all shared channels, one table and worksheet per channel, or shared channels given by comma-separated names
  - Reports all teams of the tenant or only the shared channels of several selected teams, with every table layout
  - Reads the members of partner teams one team at a time when the complete member list breaks off
  - Names every gap: teams that cannot be read and channels whose members cannot be read completely are listed and counted, never skipped
  - Shows the organization name of external members and the teams each channel is shared with; the report can be sent by email or as a download link

## 2026-11-06

- Update **Add Or Remove Teams Mailcontact** Runbook in Org/Mail (v1.0.2)
  - Accept the channel email address as Teams copies it ("Channel name <address>") and use only the address in the brackets
- Add **Add Or Remove Auto Attendant Authorized Users** Runbook in Org/Phone (v1.0.0)
  - Adds several users at once as authorized users of an auto attendant given by its name, or removes them again
  - Checks every user for Enterprise Voice and enforces the limit of 15 authorized users before anything is written
  - Optionally assigns or removes the Teams voice applications policy; it is kept while the user is authorized on another auto attendant or call queue
  - Changes only the authorized users of the auto attendant, reads it back to confirm and lists the results in the Output Data tab
- Update **Add Or Remove Call Queue Authorized Users** Runbook in Org/Phone (v1.1.0)
  - Lists the changed, skipped and unchanged users and the authorized users after the run as separate tables in the Output Data tab
  - Shows per user what happened to the voice applications policy; a user with the Global policy gets a warning that it usually allows no changes

## 2026-11-04

- Update **Remove Inactive Guests From SharePoint (Scheduled)** Runbook in Org/Collab
  - New `Scope` parameter: scan all site collections and OneDrives (default), only SharePoint sites or only OneDrives
  - Large tenants whose full scan exceeds the runtime limit can schedule one run per scope

## 2026-11-03

- New **Fix SharePoint User ID Mismatch** Runbook in Org/Collab
  - Finds stale user information list entries of the selected users whose ID (PUID) differs from the current account, e.g. after an account was deleted and recreated with the same user principal name
  - Scans all site collections, only SharePoint sites or only OneDrives; without dry run the stale entries are removed (including the site collection administrator role) so SharePoint adds the user again with the correct ID
  - Former SharePoint group memberships are listed in the report so they can be granted again; the old OneDrive of the user and read-only sites are only reported
  - Dry run (default); users, mismatches and skipped sites are written to CSV reports that can be sent by email or provided as a download link

## 2026-11-02

- Update **Check Intune Enrollment Readiness** Runbook in User/General (v1.0.1)
  - Fix Device Limit Restriction when checking Intune enrollment readiness
  - Add Support for Entra Limit Registered Devices
  - Count the devices the user has enrolled in Intune against the device enrollment limit with the new application permission `DeviceManagementManagedDevices.Read.All`
  - Read the Entra setting "Maximum number of devices per user" with the new application permission `Policy.Read.DeviceConfiguration` and the Entra devices of the user with the new application permission `Device.Read.All`; when the setting, the devices or the groups of the user cannot be read, the result shows a warning instead of skipping the check
  - Show the pilot group name only when the pilot group membership check is selected
- Update **Report Intune Enrollment Readiness** Runbook in Org/General (v1.2.3)
  - Fix Device Limit Restriction when checking Intune enrollment readiness
  - Add Support for Entra Limit Registered Devices
  - Count the devices each user has enrolled in Intune against the device enrollment limit with the new application permission `DeviceManagementManagedDevices.Read.All`
  - Read the Entra setting "Maximum number of devices per user" with the new application permission `Policy.Read.DeviceConfiguration` and the Entra devices of the users with the new application permission `Device.Read.All`; when the setting or the devices of a user cannot be read, the limit shows as Unknown with a warning instead of the check being skipped
  - Show the enrollment limit as Unknown with a warning when the groups of a user cannot be read, instead of applying the default limit
  - Use the first group, with a warning, when the pilot group name matches several groups; "Users checked" counts each user once
  - Show the pilot group name only when the pilot group membership check is selected
- Update **Monitor Service Health** Runbook in Org/General (v1.5.0)
  - Set Advisory Status for monitored services to true in default
- Add **Sync Device** Runbook in Device/General (v1.0.0)
  - Asks this device to check in with Intune so pending policies, apps and configuration apply without waiting for the next regular check-in
  - Shows device name, operating system, primary user, compliance state and last check-in first; stops with a clear message when the device is not in Intune
  - Sends the request with the managed identity of the Automation account, so devices can be synced while the RealmJoin app lacks the Intune remote action permission
- Update **Add Shared Mailbox** Runbook in Org/Mail (v1.1.0)
  - Pick several delegates at once; they are checked in Exchange Online before the mailbox is created and each gets full access and send on behalf
  - Offer all Windows time zones named after places with offset and cities as in Outlook, for example "(UTC+10:00) Canberra, Melbourne, Sydney"
  - Stop with a clear error when the mailbox cannot be created or does not become available; alias changes and unblocked sign-ins show as warnings
  - Block sign-in for the account of the new mailbox itself; before, another account with the same alias could be blocked
  - Fail the run at the end when the Sent Items copies, the language and time zone or the sign-in block cannot be set; the other steps still run
- Update **Revoke Or Restore Access** Runbook in User/Security (v1.1.0)
  - Stop with a clear message when the user is missing or Entra ID protects them because of an administrator role, naming the role and who can act
  - Show the user, the sign-in state and, with the optional RoleManagement.Read.Directory permission, the Entra ID roles before anything changes
  - Leave the sign-in state as it is when it already matches the selected action; revoking access still ends all sessions
  - The description states that access tokens already issued stay valid until they expire, apart from apps with continuous access evaluation
- Update **Reset Password** Runbook in User/Security (v1.1.0)
  - Stop with a clear message when the user is missing or Entra ID protects them because of an administrator role, naming the role and who can act
  - Show the user, the sign-in state and, with the optional RoleManagement.Read.Directory permission, the Entra ID roles before anything changes
  - Enable the account only when it is disabled
  - Set the new password before the account is enabled, so the account stays disabled when the password cannot be set
- Update the portal field definitions of 34 runbooks and remove a legacy execution policy step that current Azure Automation environments no longer need
  - All runbooks now declare their portal fields the same way, with the plain `Use-RJInterface` call
  - The portal dialog, the runbook behavior and the runbook versions stay the same
- Update 11 report runbooks with their own storage settings to also use the central report storage settings `RJReport.StorageAccount`
  - `RJReport.StorageAccount.ResourceGroup` and `RJReport.StorageAccount.StorageAccountName` are used when the runbook-specific storage settings are not configured; `RJReport.StorageAccount.LinkExpiryDays` sets how many days the download link stays valid (default 6)
  - The runbook-specific settings (`IntuneDevicesReport`, `EnrolledDevicesReport`, `TenantPolicyReport`, `OfficeLicensingReport`, `CaPoliciesExport`, `ListAdminsReport`, `InactiveDevices`, `VulnAppRegExport`, `EntAppsReport`) and the Automation variable `SettingsExports` keep working and take precedence over `RJReport.StorageAccount`
  - Existing scheduled runs and API calls keep uploading to the same storage account, container and file names as before (except the default container of **Export Policy Report**, see below)
  - The mapping of the runbook-specific keys to `RJReport.StorageAccount` and the steps to move to it are described in [Runbook Report Settings](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#runbook-specific-storage-settings-deprecated)
  - The runbooks that used the Az.Storage module now upload with `Publish-RjRbFilesToStorageContainer` from RealmJoin.RunbookHelper and require Az.Accounts 5.5.2
  - These runbooks no longer create the storage account: create it beforehand and assign `Reader and Data Access` on it to the Automation account's managed identity. The container is still created on the first upload
  - `StorageAccountLocation` and `StorageAccountSku` are deprecated and ignored; runs that still pass them (older scheduled runs, API calls) log a warning. Re-create these scheduled runs; a later version removes both parameters
  - Affected runbooks:
    - **Export Enterprise Application Users** - Org/Applications (v1.5.0)
    - **Enrolled Devices Report (Scheduled)** - Org/General (v1.1.0)
    - **Export All Autopilot Devices** - Org/General (v1.1.0)
    - **Export All Intune Devices** - Org/General (v1.2.0)
    - **Export Non Compliant Devices** - Org/General (v1.1.0)
    - **Export Policy Report** - Org/General (v1.1.0)
    - **Office365 License Report** - Org/General (v1.2.0)
    - **Backup Conditional Access Policies** - Org/Security (v1.1.0)
    - **List Admin Users** - Org/Security (v1.3.0)
    - **List Inactive Devices** - Org/Security (v1.1.0)
    - **List Vulnerable App Regs** - Org/Security (v1.1.0)
- Add the optional tenant setting `RJReport.StorageAccount.SubscriptionId` to all runbooks that upload reports to `RJReport.StorageAccount`
  - Set it to the ID of the subscription that contains the storage account; the upload then always uses this subscription. Setting it is recommended
  - Without it, the upload uses the subscription Azure selects when the managed identity signs in. This works while the managed identity holds roles in a single subscription only; once it also holds a role in another subscription, Azure may select that one and the upload fails because the storage account is not found
  - In the runbooks with their own storage settings above, `RJReport.StorageAccount.SubscriptionId` applies when the storage account comes from `RJReport.StorageAccount`; `IntuneDevicesReport.SubscriptionId` and `OfficeLicensingReport.SubscriptionId` keep applying to their own storage account
  - Existing settings and scheduled runs keep working unchanged
  - Affected runbooks, in addition to the runbooks above:
    - **List Inactive Enterprise Applications** - Org/Applications (v1.6.0)
    - **Report Application Registration** - Org/Applications (v1.5.0)
    - **Report Expiring Application Credentials (Scheduled)** - Org/Applications (v1.6.0)
    - **Report Teams Channels (Scheduled)** - Org/Collab (v1.1.0)
    - **Auto Approve Driver Updates (Scheduled)** - Org/Devices (v1.4.0)
    - **Cleanup Autopilot Devices (Scheduled)** - Org/Devices (v1.4.0)
    - **Delete Stale Devices (Scheduled)** - Org/Devices (v2.3.0)
    - **List Mobile Devices** - Org/Devices (v1.2.0)
    - **Report Devices Low Diskspace (Scheduled)** - Org/Devices (v1.2.0)
    - **Report Devices Without Primary User (Scheduled)** - Org/Devices (v1.11.0)
    - **Report Primary User Mismatch (Scheduled)** - Org/Devices (v1.9.0)
    - **Report RealmJoin Agent Contact (Scheduled)** - Org/Devices (v1.1.0)
    - **Report Stale Devices (Scheduled)** - Org/Devices (v1.7.0)
    - **Report Users With More Than 5 Devices (Scheduled)** - Org/Devices (v1.13.0)
    - **Report Windows Devices Without Autopilot (Scheduled)** - Org/Devices (v1.4.0)
    - **Report Intune Enrollment Readiness** - Org/General (v1.2.0)
    - **Report License Assignment (Scheduled)** - Org/General (v1.5.0)
    - **Sync Channel Or Group Members (Scheduled)** - Org/General (v1.4.0)
    - **Sync Shared Channel Owners (Scheduled)** - Org/General (v1.5.0)
    - **Monitor Pending EPM Requests (Scheduled)** - Org/Security (v1.4.0)
    - **Report EPM Elevation Requests (Scheduled)** - Org/Security (v1.5.0)
    - **Sync MFA Secure Users To Group (Scheduled)** - Org/Security (v1.6.0)
    - **List Group Memberships** - User/General (v1.8.0)
    - **List Group Ownerships** - User/General (v1.5.0)
    - **Offboard User Permanently** - User/General (v1.3.0)
    - **Offboard User Temporarily** - User/General (v1.2.0)
    - **List Signin Events** - User/Security (v1.2.0)
- Update **Export All Intune Devices**, **Backup Conditional Access Policies**, **List Vulnerable App Regs** and **Export Policy Report** to the standard runbook structure
  - The first three now call Microsoft Graph with `Connect-MgGraph` and `Invoke-MgGraphRequest` instead of the RealmJoin Graph helpers and require Microsoft.Graph.Authentication 2.41.2; the exported files and the run output stay the same, apart from a closing `Done!` line
  - Parameters and versions stay as listed above
  - **Backup Conditional Access Policies** now exports all pages of the policy list; before, only the first page was exported
  - **Export All Intune Devices** no longer uploads an empty CSV when the device list cannot be read; the run shows the error instead
- Update 10 runbooks to show their results as Output Data tables instead of formatted text
  - The results appear on the Output Data tab of the run, where they can be sorted, filtered and exported to Excel or CSV; each runbook adds a `Summary` table
  - The runbooks call Microsoft Graph with `Connect-MgGraph` and `Invoke-MgGraphRequest` and require Microsoft.Graph.Authentication 2.41.2; report emails are sent through the same connection
  - Parameters, exported files, uploads and report emails stay the same
  - **Export Enterprise Application Users** and **Enrolled Devices Report (Scheduled)** read all pages of their Graph lists, so large tenants get complete reports
  - **Delete Stale Devices (Scheduled)**, **Monitor Pending EPM Requests (Scheduled)** and **Export Enterprise Application Users** stop with an error when their main list cannot be read, instead of continuing with an empty result
  - Affected runbooks:
    - **Export Enterprise Application Users** - Org/Applications (v1.5.0)
    - **Delete Stale Devices (Scheduled)** - Org/Devices (v2.3.0)
    - **Notify Users About Low Diskspace (Scheduled)** - Org/Devices (v1.1.0)
    - **Report Windows Devices Without Autopilot (Scheduled)** - Org/Devices (v1.4.0)
    - **Enrolled Devices Report (Scheduled)** - Org/General (v1.1.0)
    - **Export All Autopilot Devices** - Org/General (v1.1.0)
    - **Export Non Compliant Devices** - Org/General (v1.1.0)
    - **Office365 License Report** - Org/General (v1.2.0)
    - **List Inactive Devices** - Org/Security (v1.1.0)
    - **Monitor Pending EPM Requests (Scheduled)** - Org/Security (v1.4.0)
- Update **Export Policy Report** Runbook in Org/General (v1.1.0)
  - Stop with a configuration hint before the policies are collected when no storage account is configured; before, all policies were collected and the upload then failed
  - Change the default container from `rjrb-licensing-report-v2`, the container of **Office365 License Report**, to `export-policy-report`; tenants that set `TenantPolicyReport.Container` keep their container, as do scheduled runs created with it, and earlier reports stay in `rjrb-licensing-report-v2`
  - Fail the run when the upload of the report fails, so a scheduled run without a delivered report shows as failed; the local report files are removed first
  - Show the name of each assigned group, or its ID when the group cannot be read; before, a deleted group showed the name of the group listed before it
  - Show the descriptions of the apps excluded by Conditional Access policies
  - Still report and upload the other parts when one part cannot be read, then fail the run; a part with a single policy is counted correctly
- Update **List Vulnerable App Regs** Runbook in Org/Security (v1.1.0)
  - Read the key credentials of app registrations with a credential from before 6 December 2021 per app registration for the CVE-2021-42306 check, because Microsoft Graph returns the key only there; an app registration is reported when such a credential contains a private key (PKCS#12)
  - The check no longer needs the Windows PKI module; the CSV export lists `DisplayName` and `AppId` of the affected app registrations
  - Fail the run when the upload of the report fails, so a scheduled run without a delivered report shows as failed; the local report files are removed first
  - Name app registrations whose key credentials cannot be read in a warning and in the Output Data table `Not checked`
- Update **Export All Autopilot Devices** Runbook in Org/General (v1.1.0)
  - Fix the success message, which said `Inactive Devices Export created.`
  - Rename the export options to "Output Data only" and "Also export to a CSV file"
  - Fail the run when the upload of the report fails, so a scheduled run without a delivered report shows as failed; the local report files are removed first and the Output Data is still written
  - Fail the run when collecting the device data stops with an error, instead of continuing with the devices collected so far
- Update **List Inactive Devices** Runbook in Org/Security (v1.1.0)
  - Rename the export options to "Output Data only" and "Also export to a CSV file"
  - Fail the run when the upload of the report fails; the local report file is removed first and the Output Data is still written
  - Fail the run when collecting the device data stops with an error, instead of continuing with the devices collected so far
- Update **Delete Stale Devices (Scheduled)** Runbook in Org/Devices (v2.3.0)
  - Stop before anything is deleted when a configured include or exclude user group cannot be read or the include group has no user members
  - With a user group filter, a device that Intune records with a primary user but without a user ID is not deleted; it is listed as skipped in the run output, the Output Data tables, the report files and the email
  - The permission file lists the optional `Organization.Read.All` for the tenant name in the report email
  - With an include user group, a device without a primary user is out of scope and is not deleted
  - Read the include and exclude user groups with their nested groups: users who are members through a nested group now count for both filters
  - Accept 1 to 3650 for `Days`; 0 or a negative value, which matched almost every device, is rejected before the run starts
  - Apply the include and exclude user groups whenever they are passed, also without `UseUserScope`; with "Yes, filter by group membership" but no group, the run stops before anything is deleted
  - Match the primary user by the user ID Intune records instead of the recorded UPN, so a renamed or reused UPN no longer bypasses the user groups
  - The exclude group also excludes the devices that are members of it
  - Still send the email and write the Output Data when the upload fails after devices were deleted; the run fails at the end
- Update **Report Windows Devices Without Autopilot (Scheduled)** Runbook in Org/Devices (v1.4.0)
  - Offer the standard "Report delivery" selection instead of two Yes/No switches; the default still creates a download link, and existing scheduled runs keep their settings
  - When a scheduled run saved before this change is edited, the choice shows "Also create a download link" whatever its saved settings are: select the delivery again before saving
  - Remove the report files and branding images and close the sessions also when the export, the upload or the email fails
  - Add the column `JoinType` (Entra joined, Hybrid joined, Entra registered) as the last column of the report files, the Output Data and the email table; hybrid joined and registered devices are no longer called orphaned
- Update **Notify Users About Low Diskspace (Scheduled)** Runbook in Org/Devices (v1.1.0)
  - Show the mail template as a regular field
  - The Output Data tables list every notified or skipped user and device with the reason
  - Group the devices by the Entra user found for them, so a renamed or reused UPN no longer puts a device into the email of another user
  - Fail the run after the Output Data when no affected user can be looked up for a reason other than a deleted user
  - Escape the section sign and `~` in device values, so a device name cannot add markup to the email
- Update **Monitor Pending EPM Requests (Scheduled)** Runbook in Org/Security (v1.4.0)
  - List the pending requests in the Output Data only with `DetailedReport`
  - Count a single pending request correctly in the run output
  - The permission file lists `Organization.Read.All`, which the runbook needs for the tenant name
  - Show the request values, such as the justification, as plain text in the approver email, so they cannot add links or images
  - Send the detailed report by email also with "CSV only"; before, the run failed
  - Warn when not every recipient got the email; when no recipient got it, write the Output Data and remove the report files before the run fails
- Update **Export Enterprise Application Users** Runbook in Org/Applications (v1.5.0)
  - The permission file lists the optional `Organization.Read.All` for the tenant name in the report email
  - Remove the report files and branding images and close the sessions also when the export, the upload or the email fails
  - Show service principals that own an app as `ServicePrincipal` with name and app ID, and mark owners, users and groups that cannot be read as `(lookup failed)` with a warning
- Update **Export All Intune Devices** Runbook in Org/General (v1.2.0)
  - Fail the run when the upload of the report fails, so a scheduled run without a delivered report shows as failed; the local report files are removed first
  - Fail the run when the device list or the filter group cannot be read; before, the run completed without a report
- Update **Report Stale Devices (Scheduled)** Runbook in Org/Devices (v1.7.0)
  - Read the include and exclude user groups with their nested groups: users who are members through a nested group now count for both filters
  - The exclude group also excludes the devices that are members of it
  - Warn when `MaxDays` is not above `Days`; the value is ignored as before
- Update **Export Non Compliant Devices** Runbook in Org/General (v1.1.0)
  - Report shared devices with several users completely; before, collecting stopped at the first such device and the run still completed
  - Fail the run when collecting the device data stops with an error, or when an upload fails; the remaining uploads and the Output Data still run
  - List each failing setting in the Output Data table of the devices; the CSV export stays the same
- Update **Office365 License Report** Runbook in Org/General (v1.2.0)
  - Leave the report privacy setting of the tenant unchanged when it cannot be read; before, the tenant could end up showing concealed names
  - Export `SharedMailboxLicensing.csv` also when there are several licensed shared mailboxes
  - `printOverview` set to false also hides the license totals and the license overview
- Update **Backup Conditional Access Policies** Runbook in Org/Security (v1.1.0)
  - Back up policies with square brackets in their name, such as `[CA001] Require MFA`; before, they were missing from the backup
- Update **List Admin Users** Runbook in Org/Security (v1.3.0)
  - List the members of role-assignable groups as admins and check their MFA; the role columns keep their `x` and `p` values, and the new last column `RoleGroups` names the groups, for example `Tier0 Admins (Global Administrator)`
  - Count hardware OATH tokens, external authentication methods and the macOS platform credential as MFA; the methods are read from the Microsoft Graph beta endpoint
  - Show admins whose authentication methods cannot be read in a section of their own instead of as admins without valid MFA
  - Fail the run when the role assignments, the PIM data or the members of a role-assignable group cannot be read, or when the upload fails; tenants without Entra ID P2 still run without PIM data
- Update **Enrolled Devices Report (Scheduled)** Runbook in Org/General (v1.1.0)
  - The description states that the report covers Windows devices registered in Autopilot only
  - Fail the run after the report was delivered when device or user lookups fail for a reason other than "not found"; before, a missing permission produced a report without enrollments
  - Stop with a clear message when the attribute to group by is empty or a name the report uses itself
  - Write the report file into a folder of its own per run and remove it also when the upload fails
- Update **Convert To Shared Mailbox** Runbook in User/Mail (v1.0.2)
  - Stop at the first failed step and fail the run, naming what was and was not done; the user is removed from groups only after Exchange Online reports the mailbox as shared
  - Stop before any change when a license group name matches several groups, and warn when it matches none
  - Stop before any change when the mailbox is a type that Exchange Online cannot convert, such as a Bookings mailbox; sign-in is no longer blocked first
  - Announce the removal of send on behalf permissions when the mailbox is turned back into a regular mailbox, and check the license group membership across all members
- Update **Report Devices Low Diskspace (Scheduled)** Runbook in Org/Devices (v1.2.0)
  - Escape the section sign and `~` in device values, so a device name cannot add markup to the email
- Update **List Group Memberships**, **List Group Ownerships**, **Sync Channel Or Group Members (Scheduled)** and **Sync MFA Secure Users To Group (Scheduled)** with the "Report delivery" choice and Output Data tables
  - One "Report delivery" choice (Output Data only, Also email the report, Also create a download link, Also email & download link) replaces the two yes/no choices for the email and the download link; before, the report file format could be hidden although the email attached files
  - Every run shows its results as Output Data tables: a Summary plus the group memberships, the group ownerships, the sync actions or the membership changes. The text output, the report files and the emails stay the same
  - Scheduled runs and API calls that pass the email and download link parameters directly keep working as before. When a scheduled run saved before this change is edited, the choice shows "Output Data only": select the delivery again before saving
  - **List Group Memberships** and **List Group Ownerships** call Microsoft Graph with `Connect-MgGraph` and `Invoke-MgGraphRequest` and require Microsoft.Graph.Authentication 2.41.2; **Sync MFA Secure Users To Group (Scheduled)** sends its email through the same Microsoft Graph session as its other calls
  - **Sync Channel Or Group Members (Scheduled)** and **Sync MFA Secure Users To Group (Scheduled)** stop before any change when a list of members, users or role assignments cannot be read completely; before, a failed read could lead to wrong removals, add admins to the group or skip the exclusion group. Without an Entra ID P2 license, Sync MFA Secure Users To Group still falls back to the active role assignments
  - **Sync MFA Secure Users To Group (Scheduled)** shows the right number of added and removed users when exactly one user was added or removed
  - Versions stay as listed above

## 2026-10-23

- Update **Invite External Guest Users** Runbook in Org/General (v2.1.0)
  - New option "Send the invitation email?" creates the guest without an invitation email, as in the Entra admin center
  - Without the email, the job output shows the redemption link to pass on to the guest; sending the email stays the default
  - Find an existing user with the same address also when the email address contains special characters such as an apostrophe
  - Check the usage location against the ISO 3166-1 country codes before the guest is invited, so a wrong value such as `UK` instead of `GB` stops the run before any change

## 2026-10-21

- Update the required `RealmJoin.RunbookHelper` module version to 0.8.10 in all 183 runbooks
  - Version 0.8.10 encodes file names in storage uploads and download links, so report files with spaces or umlauts upload and open
  - Applies to the 29 runbooks that upload report files to a storage account or create a download link (SAS link)

## 2026-10-20

- Name `Reader and Data Access` as the storage role for the download link of 19 runbooks, including the group membership export of both Offboard User runbooks
  - The upload only retrieves the storage account key via `listKeys`; `Reader and Data Access` on the target storage account is the smallest built-in role with it
  - `Storage Account Contributor` keeps working but also allows changing and deleting the storage account; existing assignments can be reduced
  - The permission declarations, the runbook documentation and the error hints shown when the upload fails name the new role

- New **Cleanup Inactive Guests (Scheduled)** Runbook in Org/Security
  - Disables guest accounts without a sign-in for a configurable number of days (default 14) and deletes disabled guests without a sign-in for a longer period (default 180); guests that never signed in are measured from their creation date
  - Members of the ignore groups (including nested groups) are never processed; a missing ignore group aborts the run
  - Dry run (default); all actions are written to a CSV report that can be sent by email or provided as a download link

- New **Remove Inactive Guests From SharePoint (Scheduled)** Runbook in Org/Collab
  - Removes disabled guests without a sign-in for a configurable number of days (default 90) from the user information list of every site collection and OneDrive (equivalent to `Remove-SPOUser`)
  - Determines all guests first and only scans the site collections when at least one guest needs to be removed; every site is read once for all guests together
  - Skips locked, archived and redirect sites and reports them; nothing is written to the guest account
  - Dry run (default); guests, site removals and skipped sites are written to CSV reports that can be sent by email or provided as a download link

## 2026-10-16

- Update the required `Microsoft.Graph.Authentication` module version to 2.41.2 in all 65 runbooks that use the Microsoft Graph connection
  - Versions 2.41.0 and 2.41.1 need System.Text.Json 10 (.NET 10) and fail at `Connect-MgGraph` in the PowerShell 7.4 runtime environment
  - Version 2.41.2 connects in RJ-PowerShell-7.4; raise the other `Microsoft.Graph.*` modules in the runtime environment to 2.41.2 as well

## 2026-10-06

- Update **Pre-Provision OneDrive** Runbook in User/Collab (v1.0.1)
  - Hide the user and caller fields in the portal and show the license check as "Check the SharePoint license first?"
  - Declare the Microsoft.Graph.Authentication module required for the Microsoft Graph connection, so RealmJoin imports it into the Automation account

## 2026-10-03

- Unify the report delivery option of report runbooks: one "Report delivery" choice for Output Data, email and download link (SAS link)
  - "Output Data only" is the default: the results appear as named tables in the portal's Output Data tab and no report files are created
  - "Also email the report", "Also create a download link" and "Also email & download link" add the report files on top of the Output Data tables
  - The recipient and the file format are shown only when an email or a download link is chosen; the recipient is then required
  - Existing scheduled runs keep sending their email; when such a scheduled run is edited, choose the report delivery again before saving
  - Excel worksheets carry the same names as the matching Output Data tables, so both exports of the same data look alike
  - Report Stale Devices (Scheduled) applies the user group filter as soon as a group is selected; the separate "Filter by primary user group?" choice is gone, and with an include group only devices whose primary user is a member are listed
  - Report Intune Enrollment Readiness can also provide the report as a download link
  - Report Expiring Application Credentials (Scheduled) and Report EPM Elevation Requests (Scheduled) send the email with the "CSV only" file format as well
  - Report Application Registration shows whether the service principal of each app is enabled, marks apps without one and counts the enabled ones
  - Report EPM Elevation Requests (Scheduled) shows the reviewer, the device name and the product version, and reduces a time range above 30 days to the 30 days Intune keeps
  - Report Stale Devices (Scheduled) includes iPadOS devices when iOS/iPadOS devices are selected
  - Sync Shared Channel Owners (Scheduled) skips teams whose owner group no longer exists and processes the remaining teams
  - Report Intune Enrollment Readiness reads all group and role memberships of a user for the Conditional Access check and adds a warning when they cannot be read
  - Connect to Microsoft Graph with the managed identity (`Connect-MgGraph`, `Invoke-MgGraphRequest`) and send the report email through that session
  - Affected runbooks:
    - **List Inactive Enterprise Applications** - Org/Applications (v1.5.0)
    - **Report Application Registration** - Org/Applications (v1.4.0)
    - **Report Expiring Application Credentials (Scheduled)** - Org/Applications (v1.5.0)
    - **List Mobile Devices** - Org/Devices (v1.1.0)
    - **Report Devices Low Diskspace (Scheduled)** - Org/Devices (v1.1.0)
    - **Report Devices Without Primary User (Scheduled)** - Org/Devices (v1.10.0)
    - **Report Stale Devices (Scheduled)** - Org/Devices (v1.6.0)
    - **Report Users With More Than 5 Devices (Scheduled)** - Org/Devices (v1.12.0)
    - **Report Intune Enrollment Readiness** - Org/General (v1.1.0)
    - **Report License Assignment (Scheduled)** - Org/General (v1.4.0)
    - **Sync Shared Channel Owners (Scheduled)** - Org/General (v1.4.0)
    - **Report EPM Elevation Requests (Scheduled)** - Org/Security (v1.4.0)

## 2026-10-02

- Update **List Room Mailbox Configuration** Runbook in User/Mail (v1.1.0)
  - List the resource delegates and the users and groups in the booking policies (BookInPolicy, RequestInPolicy, RequestOutOfPolicy) with display name and address
  - Show whether meeting requests are forwarded to the delegates and whether all users may send requests in and out of policy
  - Show the room details, the calendar processing settings and the delegates as named tables in the portal's Output Data tab
  - Fail the run with a clear error when the calendar processing settings cannot be read; missing room details only produce a note
  - Connect to Microsoft Graph with the managed identity (`Connect-MgGraph`, `Invoke-MgGraphRequest`)

- Update **Set Room Mailbox Configuration** Runbook in User/Mail (v1.1.0)
  - Add, replace or remove booking delegates; with "Let everyone else request the room?" requests from outside the booking group go to them for approval
  - Show the current booking rules and delegates before the change, and the result as tables in the portal's Output Data tab
  - Warn when the booking delegates would get no requests or when a run switches off an existing delegate approval
  - Companion documentation explains the booking modes and the difference between a booking delegate and full access
  - Connect to Microsoft Graph with the managed identity (`Connect-MgGraph`, `Invoke-MgGraphRequest`)

- Set the booking delegates of new room and equipment mailboxes through the calendar processing, like the Exchange admin center does
  - Several booking delegates can be selected and every booking request waits for their approval; without delegates the mailbox accepts requests automatically when it is free
  - The delegates get no full access and no Send on Behalf from the runbook; the options "Accept meeting requests automatically?" and "Open automatically in the delegate's Outlook?" are removed
  - Check the alias and the booking delegates before the mailbox is created and wait for the new mailbox with a time limit; a failed step ends the run with a clear error
  - Connect to Microsoft Graph with the managed identity (`Connect-MgGraph`, `Invoke-MgGraphRequest`) to block the sign-in of the mailbox account
  - Affected runbooks:
    - **Add Equipment Mailbox** - Org/Mail (v2.0.0)
    - **Add Room Mailbox** - Org/Mail (v2.0.0)

- Update **Report Primary User Mismatch (Scheduled)** Runbook in Org/Devices (v1.8.0)
  - Check who actually logs on to each device, using the logons Intune records and the users the RealmJoin agent saw signed in, and list devices whose primary user has not logged on within a configurable number of days while someone else has (new category, off by default)
  - Show the last logged-on user of both sources, the primary user's last logon and the Intune last sync per device; user ids from the Intune logon records are resolved to user principal names, deleted accounts are marked as such
  - List the results as separate named tables per category in the portal's Output Data tab; a "Report delivery" choice (Output Data only, email, download link or both) shows the recipient and the file format only when a report file is wanted, and existing schedules keep sending their email
  - Apply the include and exclude device group as soon as a group is selected; the separate "Filter by device group?" choice is gone
  - Retry throttled RealmJoin API calls and explain a rejected credential or a missing API feature in the run result; the companion documentation describes the categories, the logon sources and the API setup including the device users feature

- Add **Report RealmJoin Agent Contact (Scheduled)** Runbook in Org/Devices (v1.0.0)
  - Compares, for Windows devices, the last contact of the RealmJoin agent (newest last-seen of the device's users from the RealmJoin API) with the last Intune sync and lists devices that Intune saw well after the agent last reported, which points to an agent that is missing, blocked or broken
  - Optionally lists devices the agent has never reported a user on and devices known to only one side; include and exclude device groups narrow the scope
  - Retries throttled RealmJoin API calls, explains a rejected credential or a missing API feature in the run result, shows RealmJoin's own active client count for plausibility and lists the results as separate named tables in the portal's Output Data tab; the report can be sent by email or provided as a download link

- Add **Enable Or Disable Lost Mode** Runbook in Device/Security (v1.0.0)
  - Locks a supervised iOS or iPadOS device with Apple Lost Mode, showing a message, a callback phone number and an optional footer on the lock screen, or lifts Lost Mode again; the device is checked for Intune enrollment, operating system and supervision before anything is sent
  - Optionally requests the device position after locking and shows the coordinates with a map link when the device answers within a minute; otherwise points to the Intune admin center for the later result
  - Companion documentation with the supervision prerequisite, a customization example for tenant-wide lock screen texts and the related runbooks for a lost or stolen device

## 2026-10-01

- Update **Report Teams Channels (Scheduled)** Runbook in Org/Collab (v1.0.1)
  - Offer "Output Data only" as the default report delivery: the results appear as tables in the portal's Output Data tab and no report files are created
  - Name the Excel worksheet of channels without an owner "Channels without owner", like the matching table in the portal's Output Data tab

- Shorten Output Data table titles and Excel worksheet names to at most 31 characters, so "Export to Excel" in the RealmJoin portal works for every table
  - Affected runbooks:
    - **Report Expiring Application Credentials (Scheduled)** - Org/Applications

- Show the results of 10 runbooks as named tables in the portal's Output Data tab, where they can be sorted, filtered and exported to Excel
  - The console keeps short summaries with counts; an empty category shows a status line instead of an empty table
  - Connect to Microsoft Graph with the managed identity (`Connect-MgGraph`, `Invoke-MgGraphRequest`) and send report and alert emails through that session
  - Fail the run with a clear error when an input is invalid or a lookup fails (Get Teams Phone Number Assignment, List Owners, List User Devices)
  - List User Devices adds devices to the target group in batches of 20 and skips devices that are already members
  - List Signin Events offers "Output Data only" as report delivery; List Users By MFA Methods Count reads the authentication methods in batches
  - Report SharePoint Tenant Storage shows the site table of the alert email as a proper table
  - Affected runbooks:
    - **List Owners** - Group/General
    - **List User Devices** - Group/General
    - **Report SharePoint Tenant Storage (Scheduled)** - Org/Collab
    - **Monitor Service Health (Scheduled)** - Org/General
    - **Get Teams Phone Number Assignment** - Org/Phone
    - **List Inactive Users** - Org/Security
    - **List Information Protection Labels** - Org/Security
    - **List Users By MFA Methods Count** - Org/Security
    - **List Mailbox Permissions** - User/Mail
    - **List Signin Events** - User/Security

## 2026-09-28

- Update **Check OneDrive Status** Runbook in Org/Collab
  - Find the active OneDrive by its site owner instead of the user profile, so the status is also reported reliably when the profile cannot be read
  - Search up to 100,000 deleted OneDrive sites in the tenant recycle bin and report the used storage in GB

- Update **Report SharePoint Tenant Storage (Scheduled)** Runbook in Org/Collab
  - Report the used tenant storage in GB in the run output and the alert email

- Add **Pre-Provision OneDrive** Runbook in User/Collab
  - Requests the creation of the selected user's OneDrive in SharePoint Online via PnP PowerShell (`New-PnPPersonalSite`), connecting with the Automation account's system-assigned managed identity, so the OneDrive is available before the first sign-in (e.g. onboarding or migration).
  - Verifies via Microsoft Graph that the user account is enabled and aborts otherwise, as SharePoint silently ignores requests for users who are blocked from signing in.
  - Optional license check (`CheckSharePointLicense`, enabled by default) aborts when the user has no enabled SharePoint service plan, regardless of the license source (e.g. Microsoft 365 E3/E5, F3, SharePoint Online Plan 1/2, group-based licensing).
  - Idempotent: no request is sent if the OneDrive already exists; a warning is shown if a deleted OneDrive of the user is found in the tenant recycle bin. Provisioning is asynchronous, the runbook only queues the request and points to **Check OneDrive Status** for verification.

## 2026-09-24

- New **Report Teams Channels (Scheduled)** Runbook in Org/Collab
  - Lists the private and shared channels of every team with their owners and, optionally, their members; members from other tenants are marked as external and channels without an owner are listed separately
  - Reads channels and members through Graph batch requests so large tenants complete in reasonable time; teams that cannot be read are reported instead of aborting the run
  - Results as separate named tables in the portal's Output Data tab; the report can be sent by email or provided as a download link

## 2026-09-21

- Update **Delegate Full Access** Runbook in User/Mail
  - Address the mailbox by its directory object id in all permission reads and changes, so mailboxes whose name also matches other recipients in the tenant (for example a shared mailbox named `Export`) are processed reliably
  - Include the Exchange Online response in the run result when the connection, the mailbox lookup or the permission read-back fails

- Update **Add Or Remove User** Runbook in Group/General
  - Accept every Exchange Online recipient as a member of a distribution or mail-enabled security group, including mail users whose mailbox is hosted on-premises in a hybrid setup; a user without an Exchange Online recipient object is reported with a clear message

- Address recipients by unique identifiers in further Exchange Online runbooks, so recipient names shared with other objects in the tenant are handled reliably
  - **Add Or Remove User** and **Add Or Remove Nested Group** in Group/General: distribution group members are recognized and addressed by their directory object id
  - **Add Or Remove Owner** in Group/General: the owner is recognized by directory object id and added to or removed from the distribution group's owner list individually
  - **Hide Mailboxes (Scheduled)** in Org/Mail: Bookings calendars are addressed by their SMTP address
  - **List Room Mailbox Configuration** in User/Mail: the calendar processing settings are read via the user principal name
  - **Delegate Send On Behalf** and **List Mailbox Permissions** in User/Mail: Send on Behalf entries that resolve to more than one recipient are listed by name

- Update **Get Teams User Info** Runbook in User/Phone
  - Read the assigned Teams voice applications policy under its correct name, so a policy assigned to the user is reported instead of always showing `Global`

- Add **Add Or Remove Call Queue Agents** Runbook in Org/Phone
  - Adds several users at once as individually assigned agents of a call queue given by its name, or removes them; every user is checked for Enterprise Voice enablement and the limit of 20 individually assigned agents is enforced before any change
  - Recognizes call queues whose agents come from a Teams channel, a group or a Shifts schedule and explains where the members are managed instead of changing anything; a removal that would leave the queue without any agent is refused
  - Optional Graph permissions resolve team, channel and group names in the output; the call queue is read back after the change to confirm the result

- Add **Add Or Remove Call Queue Authorized Users** Runbook in Org/Phone
  - Adds several users at once as authorized users of a call queue given by its name, or removes them; every user is checked for Enterprise Voice enablement, the limit of 15 authorized users is enforced before any change and the list of hidden authorized users is kept consistent
  - Optionally assigns or removes the Teams voice applications policy of the users; a policy is only removed when the user is not an authorized user of another call queue or auto attendant, and group-based policy assignments are reported instead of changed

- New **Rename Devices By Group Tag (Scheduled)** Runbook in Org/Devices
  - Builds the computer name of every Windows Autopilot device from a template of group tag and serial number (for example `%GROUPTAG%-%SERIAL%`), writes it to the Autopilot record for the next deployment and renames already enrolled, Entra joined, corporate-owned devices through the Intune rename action
  - Shortens the serial number to fit the 15-character limit (end or start of the serial number), drops repeated, leading and trailing hyphens that hyphen-separated virtual machine serial numbers would otherwise leave in the name, reports and skips name collisions, invalid names, hybrid joined and personal devices and renames that are still pending
  - Dry run (default), group tag filter and exclude list with `*` wildcard (for example `MTR,SHARED,KIOSK` for device types that must keep their names) and a maximum number of changes per run for a staged rollout
  - Lists the result as separate named tables in the portal's Output Data tab: summary, planned or applied changes, skipped devices with their reason, devices already named
  - Replaces per-location Autopilot deployment profiles and dynamic groups that only exist to apply a location-specific naming template

## 2026-09-18

- Update **Show Bitlocker Recovery Key** Runbook in Device/Security
  - Add optional `skipIfAtRisk` parameter (default off): when enabled, the recovery keys are only shown if the device's Microsoft Defender for Endpoint risk score is not Medium or High, so the keys of a device potentially involved in a security incident are not disclosed without aligning with the security team first; the check runs before any key is read and aborts with a clearly visible warning
  - Adds the optional `WindowsDefenderATP` permission `Machine.Read.All` for the risk check
  - New companion documentation describing the check, its outcomes and how to enable it by default via runbook customization

- Update **Reset Mobile Device Pin** Runbook in Device/Security
  - Add optional `skipIfAtRisk` parameter (default off): when enabled, the passcode is only reset if the device's Microsoft Defender for Endpoint risk score is not Medium or High, so a reset on a device potentially involved in a security incident does not grant access or interfere with the investigation; the check runs before the Intune device is looked up and aborts with a clearly visible warning
  - Adds the optional `WindowsDefenderATP` permission `Machine.Read.All` for the risk check
  - New companion documentation describing the check, its outcomes and how to enable it by default via runbook customization

- Update **Wipe Device** Runbook in Device/General
  - Describe the Microsoft Defender for Endpoint risk check (`skipWipeIfAtRisk`) in the companion documentation, including its outcomes and a customization example to enable it by default
  - Mark the `WindowsDefenderATP` permission `Machine.Read.All` as optional in the permission manifest, as it is only needed when the risk check is enabled

- Revise the portal help texts (synopsis, description and parameter descriptions) of all runbooks for readability in the RealmJoin Portal; technical background moves to the companion documentation, every parameter is documented and the runbook customization of three runbooks is parsed again
  - **Report SharePoint Tenant Storage (Scheduled)**: the alert thresholds in gigabytes are evaluated again after the parameter rename

## 2026-09-16

- Update **Notify Users About Low Diskspace (Scheduled)** in Org/Devices
  - Point out in the documentation, in the override warning and in the notification summary that the override mailbox receives one email per affected user within seconds, that mail filters may classify such a burst as bulk or spam, and where to look when the emails do not arrive (junk folder, quarantine, message trace of the sender)

- Move the background notes of 27 runbooks from the comment-based help (`.NOTES`) into their companion documentation (`<runbook>.md` next to the script), so the generated runbook reference presents each topic once and in a consistent place; use cases, parameter interactions, limitations and configuration examples that were previously only available in the notes are now part of the documentation page, permission lists are covered by the permission manifests
  - New companion documentation for **Add Or Remove Trusted Site**, **Check Intune Enrollment Readiness**, **Check OneDrive Status**, **Dedup Device Names (Scheduled)**, **Enable Or Disable External Mail**, **Invite External Guest Users**, **List SharePoint Site Collection Permission** and **Report SharePoint Tenant Storage (Scheduled)**
  - Extended companion documentation for **Add Primary Users Of Devices To Group (Scheduled)**, **Auto Approve Driver Updates (Scheduled)**, **Cleanup Autopilot Devices (Scheduled)**, **Delete Stale Devices (Scheduled)**, **List MFA Methods**, **List Mobile Devices**, **List Signin Events**, **Monitor Pending EPM Requests (Scheduled)**, **Monitor Service Health (Scheduled)**, **Notify Users About Low Diskspace (Scheduled)**, **Notify Users About Stale Devices (Scheduled)**, **Report Devices Low Diskspace (Scheduled)**, **Report EPM Elevation Requests (Scheduled)**, **Report Intune Enrollment Readiness**, **Report Primary User Mismatch (Scheduled)**, **Report Stale Devices (Scheduled)** and **Sync Shared Channel Owners (Scheduled)**

## 2026-09-15

- Update **Report Expiring Application Credentials (Scheduled)** in Org/Applications
  - Emit the credential list as structured objects at the end of the run, so it appears as a sortable and filterable table in the portal's Output Data tab - also when neither email nor download link is configured

## 2026-09-10

- Update **Notify Users About Low Diskspace (Scheduled)** and **Report Devices Low Diskspace (Scheduled)** in Org/Devices
  - Evaluate the threshold against the exact free disk space and round the displayed values down, so a device just below the configured limit is reliably reported and never shown with a value that equals the threshold
  - Rank the flagged devices by the metric the threshold uses, so the most urgent devices lead the report and the notification in both threshold modes
  - Render device name, operating system, model and primary user as Intune reports them, including values containing Markdown characters such as "|", "*" or "<"
  - Describe in both runbooks why the pair can list a different number of devices: the report includes devices with a stale inventory, the notification skips them

- Update **Notify Users About Low Diskspace (Scheduled)** in Org/Devices
  - Resolve the primary user by the Entra object id that Intune reports in `managedDevice.userId`, with the escaped user principal name as fallback, so guest accounts and users whose UPN has changed are reached as well
  - Group all devices of a person into a single notification, also when Intune reports an object id for some of them and only a user principal name for others
  - Return the resolved group scopes as a set, so the include/exclude user scope and the device group scope match case-insensitively and report their real size
  - Report the delivery result per recipient, so a partially delivered notification is visible and a run without a single delivery ends as a failed job
  - Keep a custom mail template in its own language by taking the headline from the custom subject and omitting the generated closing note

- Update **Report Devices Low Diskspace (Scheduled)** in Org/Devices
  - Deliver the report email independently of the optional download link: a failed upload is reported as a warning naming the likely cause and the run continues
  - Ship "CSV & XLSX" as the `ReportFileFormat` default, matching the parameter help, the dropdown and the runbook description
  - Treat manufacturer and model filter entries as literal substrings, so an entry containing `*`, `?`, `[` or `]` matches as written
  - Reduce the tenant name to a file-safe form before it becomes part of the report file name
  - Attach and announce only the report files that were actually written, and report the delivery result per recipient

- Update **List Inactive Enterprise Applications** Runbook in Org/Applications
  - Determine the last sign-in from the Entra service principal sign-in activity report, which keeps the date per application, instead of the raw sign-in log with its 7 resp. 30 day retention - a threshold above the retention period, such as the default of 90 days, is evaluated on data that covers it
  - Assign every application of the tenant to exactly one of the two result lists
  - Leave the tenant unchanged: the runbook reports only and no longer writes the date of the last sign-in into the application's `notes` field
  - Read the tenant with two paged Graph calls instead of one lookup per application, which noticeably shortens the runtime in tenants with many enterprise applications

## 2026-09-07

- Fix **Report SharePoint Tenant Storage** as the Quota was not calculated correctly
- Update **Report SharePoint Tenant Storage** now takes GB instead of MB as a more reasonable unit

## 2026-09-06

- Update **List Mobile Devices** and **Notify Users About Low Diskspace (Scheduled)** in Org/Devices
  - Replace the inline Graph `$batch` loops of both runbooks with the `RealmJoin.RunbookHelper` module function `Invoke-RjRbGraphBatch`, which is already used by the other batch-based runbooks: the per-device detail requests (`IncludeNetworkDetails`) and the user lookups are now sent through the module function, so throttled inner requests (status 429) are retried up to five times with the Retry-After interval reported by Graph instead of a single retry after a fixed wait, and results can no longer be silently lost under Graph throttling in large tenants

- Add **Notify Users About Low Diskspace** Runbook in Org/Devices
  - Scheduled notification for the primary users of Intune managed Windows and macOS devices whose free disk space is below a configurable threshold; uses the same `ThresholdType` / `FreeSpaceThresholdGB` / `FreeSpacePercentThreshold` settings and the same Critical/Warning rating as **Report Devices Low Diskspace**, and `NotifyOnSeverity` limits the notification to critical devices when required
  - One email per user lists all affected devices (name, operating system, model, free and total disk space, rating, last inventory) with practical cleanup steps rendered per platform (Windows: Storage Sense, Disk Cleanup, Recycle Bin, Downloads, OneDrive Files On-Demand, unused apps, caches; macOS: System Settings > Storage, Optimize Storage, Trash, Downloads, unused apps, Time Machine snapshots); built-in English and German templates or a custom template via runbook customization, Service Desk contact block and email branding as in **Notify Users About Stale Devices**
  - Recipients are resolved via the user's mail attribute (UPN as fallback) using the Graph batch endpoint; disabled accounts, failed lookups and devices without a primary user are skipped and listed in the output, and `MaxInventoryAgeDays` skips devices whose last Intune sync is older than the given number of days so users are not notified based on outdated inventory
  - Optional scoping by user group (include/exclude, transitive membership resolved once per run) and by Entra device group; `SimulationMode` lists the affected users and devices without sending anything, and `OverrideEmailRecipient` redirects all notifications to a test or shared mailbox

## 2026-09-04

- Update **Add Shared Mailbox** in Org/Mail
  - Improve when Domain is specified for the shared mailbox creation, it is correctly included in the primary SMTP address and the UPN.
- Update **Add Primary Users of Devices to Group** in Org/general
  - Add Report Only mode to limit the runbook to generating a report without making any changes

## 2026-09-02

- Add **List Mobile Devices** Runbook in Org/Devices
  - Lists all Intune managed Android and iOS/iPadOS devices with mobile-specific inventory such as IMEI, serial number, phone number, carrier, ownership, compliance and enrollment details
  - The `IncludeNetworkDetails` option (off by default) adds the last reported IP address and subnet, ICCID, eSIM identifier, cellular technology, UDID, battery health and Shared iPad state per device; the network table is sorted by subnet so devices group by the network they were last seen in
  - The network details require one additional Graph request per device, always sent through the Graph batch endpoint in chunks of up to 20 with a retry on throttling; the companion documentation explains why this option should be used with care on tenants with many mobile devices
  - The phone number column can be omitted entirely via `IncludePhoneNumber`, and optional scope filters limit the output to the members of an Entra device group and/or to devices whose primary user is a member of a user group (nested group memberships are resolved)
  - The inventory can optionally be sent as an email report (CSV and/or XLSX) and/or uploaded to the `RJReport.StorageAccount.*` storage account with a time-limited download link, as in the other report runbooks

- Extend **Offboard User Temporarily** in User/General
  - New option `ReplaceManagerReferences` sets the replacement person as manager for all direct reports of the offboarded user
  - New option `ReplaceSponsorReferences` replaces the offboarded user as sponsor (typically on guest users); as Microsoft Graph offers no reverse lookup for sponsors it scans all users of the tenant, and sponsorships held only through a group membership stay untouched
  - Both are off by default and reuse the established replacement person (the new `ManagerAsReplacementOwner` option takes precedence over `ReplacementOwnerName`, which is now picked from the directory instead of the former `OffboardUserTemporarily.ReplacementOwnerName` setting); without a resolvable replacement, or if a single change fails, the affected users are named in the output for manual follow-up instead of aborting the offboarding
  - New option `UserTypeSelector` limits the runbook to member or guest users and aborts before any change on a mismatch; hide the parameter via RunbookCustomization to make the restriction binding, and note that accounts with an unset `userType` count as members
  - The replacement person is resolved once at the start of the run instead of once per affected group, and all Graph calls now use native `Connect-MgGraph` / `Invoke-MgGraphRequest` with the shared `Get-GraphPagedResult` helper; user principal names and group name filters are URL encoded, so guest accounts (whose UPN contains `#EXT#`) and names with special characters resolve correctly

- Modernize the group membership export of **Offboard User Temporarily** and **Offboard User Permanently** in User/General
  - The export (`exportGroupMemberships`) now uploads a timestamped `<UPN>-groupmemberships.json` file per run to the storage account configured in the central `RJReport.StorageAccount.*` settings and returns a time-limited SAS download link, instead of overwriting a single unversioned blob per user
  - The runbook-specific `OffboardUser*.export*` settings (resource group, storage account name, location, SKU, container) are replaced by the shared `RJReport.StorageAccount.*` settings plus a `ContainerName` parameter (default `user-leaver-groupmemberships`); the storage account is no longer created on the fly, and the managed identity only needs the `Storage Account Contributor` role on the target storage account instead of Contributor on the subscription or resource group
  - The upload uses the `RealmJoin.RunbookHelper` storage functions, so the `Az.Storage` module requirement is dropped in favor of `Az.Accounts`, which also avoids the known assembly conflict between `Az.Storage` and `ExchangeOnlineManagement`

- Improve **Offboard User Permanently** in User/General
  - The `RevokeAccess` option now binds to the documented `OffboardUserPermanently.revokeAccess` setting; previously a misspelled attribute name was read, so configuring the documented setting had no effect and the option always ran with its default. Tenants that configured the misspelled `revokaAccess` attribute should rename it to `revokeAccess`

- Correct the documented storage role for the report upload of **Report Devices Low Diskspace** (Org/Devices), **Sync Channel Or Group Members** and **Sync Shared Channel Owners** (Org/General) and **List Signin Events** (User/Security)
  - The Automation Account's managed identity needs the `Storage Account Contributor` role on the target storage account, as the upload retrieves the account keys via `listKeys`; the previously documented `Storage Blob Data Contributor` role does not include that action
  - The role is corrected in the permissions declaration and runbook documentation as well as in the authorization-error hint that **List Signin Events** prints when the upload is not permitted

## 2026-08-30

- Add **Report SharePoint Tenant Storage** Runbook in Org/Collab
  - Monitors SharePoint Online tenant storage on a schedule, connecting to the SharePoint admin center via PnP.PowerShell using the managed identity.
  - Reads the tenant storage quota and lists the top site collections by consumed storage, including title, URL, created date, primary owner, and storage in GB.
  - Excludes OneDrive for Business sites from the top site collections list, as personal-site storage does not count against the tenant storage quota.
  - Sends a branded alert email only when free storage falls below a configured low-storage limit or rises above a configured unused-storage limit, indicating reclaimable licensed storage.
- Add **Check OneDrive Status** Runbook in Org/Collab
  - Checks the OneDrive (personal site) status of a single user in SharePoint Online via PnP PowerShell, connecting with the Automation account's system-assigned managed identity.
  - Reports whether the OneDrive still exists as an active site collection, its archive status, its lock state and whether it currently sits in the tenant recycle bin along with its deletion time.
  - Supports checking the OneDrive of an already-deleted user account by matching its personal site in the tenant recycle bin via the site owner email.
  - Strictly read-only; makes no changes.
- Add **List SharePoint Site Collection Permissions** Runbook in Org/Collab
  - Lists the permissions of a SharePoint Online site collection, connecting via PnP.PowerShell using the Azure Automation account's system-assigned managed identity.
  - Reports the site collection administrators and the members of the associated Owners, Members and Visitors groups, resolved via the site's associated-group properties so it works regardless of the site's display language.
  - Reports each member's type (user, SharePoint group, Entra ID group, security group). Read-only, changes nothing.

## 2026-08-29

- Add **Report Devices Low Diskspace** Runbook in Org/Devices
  - Scheduled report of Intune managed devices whose free disk space is below a configurable threshold; `ThresholdType` selects whether the threshold is a fixed amount of free space (`FreeSpaceThresholdGB`, default 20 GB) or a percentage of the disk size (`FreeSpacePercentThreshold`), and every reported device is rated as Critical (below half of the threshold) or Warning
  - Filterable by platform (Windows and macOS on by default; iOS/iPadOS and Android available but off by default, because the threshold in gigabytes is dimensioned for desktop disks and mobile storage inventory is less reliable) and by comma-separated manufacturer and model substring filters
  - Devices without usable storage inventory (a reported total disk size of zero bytes, e.g. Android Enterprise work profiles) are excluded from the evaluation and reported as a summary count; the Last Sync column shows how fresh the underlying Intune hardware inventory of a row is
  - Report delivery as CSV, XLSX or both (`ReportFileFormat`, with severity highlighting in the Excel workbook), optional email report (`EmailTo`, summary statistics plus the ten devices with the least free space inline) and optional time-limited download link (`CreateDownloadLink`) based on the existing `RJReport.*` tenant settings

## 2026-08-28

- Extend **Offboard User Permanently** in User/General
  - New option `ReplaceManagerReferences` sets the replacement person as manager for all direct reports of the offboarded user
  - New option `ReplaceSponsorReferences` replaces the offboarded user as sponsor (typically on guest users); as Microsoft Graph offers no reverse lookup for sponsors it scans all users of the tenant, and sponsorships held only through a group membership stay untouched
  - Both are off by default and reuse the established replacement person (`ManagerAsReplacementOwner` takes precedence over `ReplacementOwnerName`); without a resolvable replacement, or if a single change fails, the affected users are named in the output for manual follow-up instead of aborting the offboarding
  - New option `UserTypeSelector` limits the runbook to member or guest users and aborts before any change on a mismatch; hide the parameter via RunbookCustomization to make the restriction binding, and note that accounts with an unset `userType` count as members
  - All Graph calls now use native `Connect-MgGraph` / `Invoke-MgGraphRequest` with the shared `Get-GraphPagedResult` helper; user principal names and group name filters are URL encoded, so guest accounts (whose UPN contains `#EXT#`) and names with special characters resolve correctly

- Add **Check Intune Enrollment Readiness** Runbook in User/General
  - Evaluates a single selected user for Intune device enrollment readiness and reports a clear result (Ready, Ready with warnings, Not ready) together with the concrete blockers found
  - Checks account state, Intune license and service plan, tenant MDM authority, device enrollment limit, enrollment platform restrictions and registered authentication methods
  - Performs a static Conditional Access "What If" for the selected `EnrollmentPlatform` (Windows, iOS, Android, macOS or all platforms): only policies that explicitly target device registration or the Intune enrollment apps are treated as strict gates, while compliant-device requirements coming from "All resources" policies are exempted per documented Microsoft Entra behavior; platform-scoped policies and browser-only client-app conditions are matched against the selected platform
  - Optional pilot group check (`CheckPilotGroupMembership`, `PilotGroupDisplayName`): users outside the pilot group are reported as "Not ready", an unresolvable group produces a warning instead of a failure

- Add **Report Intune Enrollment Readiness** Runbook in Org/General
  - Runs the same readiness analysis for a whole user set: one or more users (`UserName`), all (transitive) members of a group (`GroupName`), or both combined
  - Produces a per-user report with readiness result, blockers and warnings, optionally including a pilot group membership column
  - Report delivery as CSV, XLSX or both (`ReportFileFormat`) with optional email delivery (`SendEmailReport`, `EmailTo`, individual email per recipient for privacy); email branding follows the existing `RJReport.Branding.*` tenant settings

## 2026-08-21

- Update the required `RealmJoin.RunbookHelper` module version to 0.8.9 in all 136 runbooks that were still pinned to 0.8.8, so all 168 runbooks now use a consistent, current module version

## 2026-08-20

- Update all `Az.*` module requirements to the current releases: `Az.Accounts` 5.5.2 (27 runbooks, previously mixed pins 5.1.1-5.5.0), `Az.Storage` 9.7.2, `Az.DesktopVirtualization` 6.0.0, `Az.Compute` 11.8.0 and `Az.ManagementPartner` 0.8.0
  - The release notes between the previous and new versions were reviewed: none of the documented breaking changes affects a cmdlet used in these runbooks, and all versions are compatible with the PowerShell 7.4 runtime environment. `Az.Storage` 9.7.2 additionally includes a security fix for `Get-AzStorageBlobContent`.
- Streamline the module requirements of **List Inactive Devices**, **List Vulnerable App Regs** (both Org/Security) and **Export CloudPC Usage (Scheduled)** (Org/General): the storage export is fully covered by `Az.Storage`, so `Az.Resources` is no longer listed as a requirement - this keeps the runtime environment leaner and reduces module maintenance

## 2026-08-19

- Improve the remove action of **Add Or Remove SafeLinks Exclusion** in Org/General
  - Selecting "Remove URL Pattern from Policy" now reliably removes the given URL pattern from the policy's `DoNotRewriteUrls` list

- Update the required `ExchangeOnlineManagement` module version to 3.9.2 in all 29 runbooks that were still pinned to older versions, so all 32 Exchange Online runbooks now use a consistent, current module version
  - Version 3.9.2 is intentionally chosen over the latest release 3.10.1: the 3.10.x releases require PowerShell 7.6, while the RealmJoin hosted runbook environment currently runs on the PowerShell 7.4 runtime environment, where 3.9.2 is the latest supported module version. The pins will be raised to 3.10.1 or later once a PowerShell 7.6 runtime environment is available.

- Improve the email routing of **Notify Users About Stale Devices (Scheduled)** in Org/Devices
  - `OverrideEmailRecipient` is now a true global override: when set, ALL emails (user notifications, pattern-routed notifications and the combined email for devices without a primary user) are redirected to this address, independent of all other settings, and a warning is logged on every run while the override is active. Previously, enabling `SendNoPrimaryUserDevicesToOverride` switched the notifications of regular users back to direct delivery, which could be unexpected when the override recipient was configured as a test or central mailbox.
  - Add the dedicated recipient parameter `NoPrimaryUserEmailRecipient` for the combined email of stale devices without a primary user (`SendNoPrimaryUserDevicesToOverride`); while the global override is active, the combined email goes to the override recipient instead, so existing configurations keep working
  - Add the dedicated recipient parameter `UserNamePatternEmailRecipient` for notifications of users matching `OverrideUserNamePattern` (e.g. `DEM-*` accounts); the pattern routing is now independent of `SendNoPrimaryUserDevicesToOverride`, and an active pattern is stated as a warning in the run output
  - Incomplete routing configurations (a pattern or the combined email enabled without a matching recipient and without a global override) now stop the runbook with a clear error instead of silently changing the delivery, and the run summary always states which notifications were redirected and which were sent directly to end users

## 2026-08-18

- Add **List Signin Events** Runbook in User/Security
  - Retrieves and analyzes a target user's Entra ID sign-in events from the Microsoft Graph beta endpoint over a configurable lookback period (`Days`, 1-30, default 7), with filters for the sign-in type (interactive, non-interactive or both), failed sign-ins only, and an optional application name filter (partial match)
  - Shows a per-application summary with success/failure counts, failure rate and the most common error codes with their failure reasons, a failed sign-in detail table, and the most recent sign-in events (console tables capped at the 50 most recent entries for readability; exported report files always contain the full result set)
  - Optional report delivery via the **Report delivery** selector: email report (`SendEmailReport`) and/or a time-limited download link (`CreateDownloadLink`, uses the `RJReport.*` tenant settings); report files (CSV and Excel workbook with cover sheet, failure highlighting and per-application summary) are only generated when a delivery method is selected and sign-in events were found
  - A companion documentation page covers the required Entra ID P1/P2 license, the `Directory.Read.All` workaround for tenants where the reporting API requires it, storage RBAC prerequisites and guidance on interpreting sign-in interrupt error codes

## 2026-08-14

- Update the required `RealmJoin.RunbookHelper` module version to 0.8.9 and adopt the new module functions in all 28 report runbooks plus 4 runbooks using the Graph batch API
  - Add customizable email template colors: the accent color (table headers, buttons, accent borders) and the primary text color of the report emails can now be overridden per tenant via the new `RJReport.Branding.AccentColor` and `RJReport.Branding.TextColor` settings (6-digit hex values, e.g. `#0052cc`); an empty or invalid value falls back to the default RealmJoin colors and never prevents a report email from being sent. Without these settings the emails look exactly as before.
  - Replace the inline helper `Get-RjRbBrandingMailParams` with the module function of the same name (28 runbooks); branding images are now additionally validated by file signature inside the module (`Resolve-RjRbImageSource`), so a renamed non-image can no longer produce a broken inline attachment
  - Replace the inline helper `Send-RjRbGuardedReportEmail` with the attachment size guard built into `Send-RjReportEmail` 0.8.9 (`-FallbackAttachments`, `-FallbackMarkdownContent`, `-MaxAttachmentBytes`); the guard behavior (budget check, reduced attachment set, retry safety net) is unchanged (20 runbooks)
  - Replace the inline `Invoke-GraphBatch` helpers and hand-rolled Graph `$batch` loops with the module function `Invoke-RjRbGraphBatch`: **Sync MFA Secure Users To Group (Scheduled)** (Org/Security), **Check Device Onboarding Exclusion (Scheduled)** (Org/General), **Add Primary Users Of Devices To Group (Scheduled)** (Org/General), **Find SMS Auth Phone Number** (Org/Security) and **Set Or Remove Mobile Phone MFA** (User/Security) - throttled inner batch requests (status 429) are now retried with the reported Retry-After interval in all five runbooks instead of only one, so results can no longer be silently lost under Graph throttling in large tenants
  - Point the configuration error messages to the central [Runbook Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) instead of the repository-internal setup page (22 runbooks)

## 2026-08-13

- Add customizable email branding to all 28 runbooks that send report or notification emails
  - The header image, the footer image and the footer link of the report emails can now be overridden per tenant via the new `RJReport.Branding.HeaderImageUrl`, `RJReport.Branding.FooterImageUrl` and `RJReport.Branding.FooterLink` settings in the runbook customization (see `docs/general/setup-email-reporting.md`)
  - The images are downloaded from the configured public HTTPS URL on each run and validated before use (PNG, JPEG or GIF by file signature, maximum 200 KB per image); the temp file is cleaned up after the send
  - When a setting is empty, the default RealmJoin graphics and footer link are used; when a download or validation fails, the runbook logs a warning and sends the report with the default graphics - a broken branding configuration never prevents a report email from being sent
  - The new parameters (`BrandingHeaderImageUrl`, `BrandingFooterImageUrl`, `BrandingFooterLink`) are hidden and sourced from the RJReport tenant settings (new inline helper `Get-RjRbBrandingMailParams`, planned to be absorbed into the RealmJoin.RunbookHelper module)
  - Affected runbooks:
    - **Check Device Compliance** - Device/General
    - **Export Enterprise Application Users** - Org/Applications
    - **List Inactive Enterprise Applications** - Org/Applications
    - **Report Application Registration** - Org/Applications
    - **Report Expiring Application Credentials (Scheduled)** - Org/Applications
    - **Auto Approve Driver Updates (Scheduled)** - Org/Devices
    - **Cleanup Autopilot Devices (Scheduled)** - Org/Devices
    - **Delete Stale Devices (Scheduled)** - Org/Devices
    - **Notify Users About Stale Devices (Scheduled)** - Org/Devices
    - **Report Devices Without Primary User (Scheduled)** - Org/Devices
    - **Report Primary User Mismatch (Scheduled)** - Org/Devices
    - **Report Stale Devices (Scheduled)** - Org/Devices
    - **Report Users With More Than 5 Devices (Scheduled)** - Org/Devices
    - **Report Windows Devices Without Autopilot (Scheduled)** - Org/Devices
    - **Monitor Service Health (Scheduled)** - Org/General
    - **Report Apple MDM Cert Expiry (Scheduled)** - Org/General
    - **Report License Assignment (Scheduled)** - Org/General
    - **Sync Channel Or Group Members (Scheduled)** - Org/General
    - **Sync Shared Channel Owners (Scheduled)** - Org/General
    - **Monitor Pending EPM Requests (Scheduled)** - Org/Security
    - **Report EPM Elevation Requests (Scheduled)** - Org/Security
    - **Sync MFA Secure Users To Group (Scheduled)** - Org/Security
    - **List Group Memberships** - User/General
    - **List Group Ownerships** - User/General
    - **Create Temporary Access Pass** - User/Security
    - **List MFA Methods** - User/Security
    - **Reset MFA** - User/Security
    - **Set Or Remove Mobile Phone MFA** - User/Security

## 2026-08-12

- Update the required `RealmJoin.RunbookHelper` module version to 0.8.8 in all runbooks (167 runbooks)
  - Remove the inline `Export-RjRbXlsx` function from the 20 runbooks that carried it: the function is now provided by the `RealmJoin.RunbookHelper` module (since 0.8.8), so the runbooks pick up the latest version automatically (adds `DateTimeOffset` support, a text fallback for dates before 1900 and PSProvider-aware path resolution)
- Update the required `MicrosoftTeams` module version to 7.9.0 (latest GA) in all 6 Teams phone runbooks
  - Switch `Set-CsPhoneNumberAssignment` in **Set Teams Phone** (User/Phone) to the current parameter names `-TelephoneNumber` and `-NumberType` (the former `-PhoneNumber`/`-PhoneNumberType` remain as aliases only)
  - No further changes required: the runbooks use none of the cmdlets affected by the 7.7.0–7.9.0 breaking changes (Teams Shifts Connection, tenant federation settings, Mainline Attendant), and the WAM authentication default only affects interactive sign-ins, not the managed identity connection used by the runbooks

## 2026-08-11

- Introduce schema version 2 for the runbook `*.permissions.json` files
  - Add a JSON Schema (`.schema/permissions.schema.json`) with editor support and PR content validation
  - Permissions and directory roles can be marked as `Optional` with `Feature` and `Reason`; `Mail.Send` is now optional in the 28 runbooks where the email report is configuration-driven
  - Store directory roles with their tenant-stable `roleTemplateId` and canonical display name
  - The aggregated permission export and manual permissions are unchanged
  - Document permission reasons for all runbooks: each permission entry now carries a `Reason` describing what the runbook uses it for
  - Permission housekeeping: reconcile every permission file with the calls its runbook actually makes (least privilege per runbook); the aggregated permission set stays the same

## 2026-08-07

- Update **Delegate Full Access Runbook** in User/Mail
  - Add support for granting or removing Exchange Online FullAccess for multiple delegates in a single run via a multi user picker, applying the same action and AutoMapping setting to all of them. The picker returns user principal names, so selected delegates are readable in the runbook log from the first line on.
  - Skip delegates without a mailbox instead of aborting the run, and treat already-granted or already-absent delegations as no-ops.
  - Print a per-delegate summary of changed, unchanged, failed, and skipped delegations; the run reports a failure if any delegate could not be processed, so a partial success is visible instead of being reported as a clean run.

## 2026-08-06

- Update **Monitor Service Health (Scheduled)** Runbook in Org/General
  - Add optional `EmailTo` parameter to send a summary email report of the service health status; the sender address is taken from the `RJReport.EmailSender` tenant setting
  - Add optional `ServiceHealthScope` parameter to filter the report to specific services (comma-separated list of service names, e.g. `Exchange,SharePoint,Teams`); by default, all services are included
  - Add optional `IncludeHistoricalData` switch to include historical service health data in the report (default off)

## 2026-08-05

- Update the required `Microsoft.Graph.Authentication` module version to 2.39.0 in all runbooks using the Microsoft Graph PowerShell modules (40 runbooks) to address S360 open-source vulnerability findings (SFI-ES5.2)

## 2026-08-04

- Update **Notify Users About Stale Devices (Scheduled)** Runbook in Org/Devices
  - Add optional override routing (`SendNoPrimaryUserDevicesToOverride`, default off): stale devices without a primary user are collected into a single summary email to the `OverrideEmailRecipient` instead of being skipped, while all other notifications are sent directly to the end users
  - Add optional `OverrideUserNamePattern` (comma-separated wildcards, e.g. `DEM-*`): notifications for primary users matching the pattern (such as Device Enrollment Manager accounts) are also redirected to the override recipient
  - Note: enabling the routing option requires `OverrideEmailRecipient`; devices without a primary user bypass the user scope filtering
- Update **Sync MFA Secure Users To Group (Scheduled)** Runbook in Org/Security
  - Add the `ExcludeAdmins` option (enabled by default): users holding an Entra ID directory role (active or PIM-eligible, including members of role-assignable groups) are never synced into the target group and are removed if already members — avoids forcing a second factor on admins when the target group drives SSPR
  - Add an optional exclusion group (`ExcludeGroupId`): transitive user members (e.g. break glass or service accounts) are never synced into the target group and are removed if already members
  - Add optional individually excluded users (`ExcludeUserIds`, multi-user picker) for one-off exclusions without maintaining a dedicated group; the list accepts user object IDs and UPNs, unresolvable entries (e.g. deleted accounts) log a warning and are ignored so a stale entry never breaks a scheduled sync
  - Extend the report with an `ExclusionReason` column and the exclusion configuration and counts on the Excel cover sheet, in the email summary and in the job output
  - Document how to maintain both the excluded users and the exclusion group centrally via JSON-based Runbook Customization (without the portal pickers)
  - Note: the managed identity requires the additional Graph permission `RoleManagement.Read.Directory`; with `ExcludeAdmins` enabled by default, admins are removed from the target group on the next run — review existing schedules if this is not desired
- Update **Set Out Of Office** Runbook in User/Mail
  - Add optional `ExternalAudience` parameter (`None`, `Known` or `All`, default `All`) to control who receives the external automatic reply; the parameter is hidden when "Disable Out-of-Office" is selected
  - Show the current auto-reply configuration (state, external audience, internal and external message) as a status quo before applying any changes
  - Improve error handling and output: clear per-step sections (connect, status quo, enable/disable) with descriptive error messages when a step fails

## 2026-07-17

- Update **Report Users With More Than 5 Devices (Scheduled)** Runbook in Org/Devices
  - Extend the detailed report export (CSV and Excel workbook) with a `Compliant` column (yes/no/unknown, based on the Entra ID device compliance state), highlighted green/red in the Excel workbook alongside the existing `InIntune` column
- Update **Delete Stale Devices (Scheduled)** Runbook in Org/Devices
  - Streamline the deletion control to the single `DeleteDevices` parameter with a clear mode selection: **report-only simulation** (default, lists devices that *would be deleted*) or "Delete stale devices from Intune" - fully unattended-safe for scheduled runs
  - Improve the report accuracy: devices are deleted before the report is generated, so the report reflects the actual per-device results (Deleted/Failed)
  - Adopt the standard email reporting pattern: optional `EmailTo`, sender from the `RJReport.EmailSender` tenant setting, Markdown-based report email with attachment size guard and Excel-workbook-only fallback
  - Add report file delivery as CSV and/or formatted Excel workbook with a per-device `DeletionStatus` column, plus the storage download link option (`CreateDownloadLink` with the `RJReport.StorageAccount.*` settings)
  - Add optional **user scope filtering** (`UseUserScope` with `IncludeUserGroup`/`ExcludeUserGroup` group pickers) based on primary user group membership
  - Align the runbook with the current standards: region structure, full parameter logging, parameter validation and cleanup of temporary report files
  - Note: the runbook parameters changed (`ConfirmDeletion`, `sendAlertTo` and `sendAlertFrom` were replaced by the patterns above) - existing schedules and customizations should be reviewed and updated

## 2026-07-16

- Extend the Excel (xlsx) report writer to all modern report runbooks (19 runbooks)
  - Affected runbooks:
    - **Export Enterprise Application Users** - Org/Applications
    - **List Inactive Enterprise Applications** - Org/Applications
    - **Report Application Registration** - Org/Applications
    - **Report Expiring Application Credentials (Scheduled)** - Org/Applications
    - **Auto Approve Driver Updates (Scheduled)** - Org/Devices
    - **Cleanup Autopilot Devices (Scheduled)** - Org/Devices
    - **Report Devices Without Primary User (Scheduled)** - Org/Devices
    - **Report Primary User Mismatch (Scheduled)** - Org/Devices
    - **Report Stale Devices (Scheduled)** - Org/Devices
    - **Report Users With More Than 5 Devices (Scheduled)** - Org/Devices
    - **Report Windows Devices Without Autopilot (Scheduled)** - Org/Devices
    - **Report License Assignment (Scheduled)** - Org/General
    - **Sync Channel Or Group Members (Scheduled)** - Org/General
    - **Sync Shared Channel Owners (Scheduled)** - Org/General
    - **Monitor Pending EPM Requests (Scheduled)** - Org/Security
    - **Report EPM Elevation Requests (Scheduled)** - Org/Security
    - **Sync MFA Secure Users To Group (Scheduled)** - Org/Security
    - **List Group Memberships** - User/General
    - **List Group Ownerships** - User/General
  - Every report runbook now delivers its data as CSV and/or as a formatted Excel workbook; runbooks with multiple result sets (Report Application Registration, Report Users With More Than 5 Devices, Sync Shared Channel Owners, Sync MFA Secure Users To Group) deliver a single workbook with one worksheet per result set and an "Info" cover worksheet
  - Add a **report file format selection** ("CSV only" / "CSV & XLSX" / "XLSX only", default "CSV & XLSX") that controls which files are generated, attached to the report email and uploaded to the storage account; shown when the email or download link option is enabled
  - Add the **storage download link option** (`CreateDownloadLink` with the `RJReport.StorageAccount.*` settings) to the report runbooks that only supported email delivery so far: Report EPM Elevation Requests, Monitor Pending EPM Requests, Report License Assignment, Report Application Registration, Report Expiring Application Credentials, Cleanup Autopilot Devices, Report Stale Devices and Report Primary User Mismatch
  - Add the **email report option** to **Export Enterprise Application Users** (previously storage-only) and rework its report generation from hand-built CSV strings to typed objects
  - **List Inactive Enterprise Applications** (previously console output only) now also delivers its two result sets (apps with stale sign-ins, apps without any sign-in record) via email and/or download link - as CSV files and as an Excel workbook with an "Info" cover worksheet
  - Add an **attachment size guard** to every report email (new inline helper `Send-RjRbGuardedReportEmail`, planned to be absorbed into `Send-RjReportEmail` in the RealmJoin.RunbookHelper module): with "CSV & XLSX" the email automatically falls back to the Excel workbook alone when the attachments exceed the email size limit (~4 MB Graph sendMail request limit), with a retry safety net; with "CSV only" or "XLSX only" a failed send raises a clear error pointing to the other formats and the download link option
  - Runbooks that previously required a recipient address (EPM reports, Report License Assignment, Report Application Registration, Report Stale Devices, Report Primary User Mismatch) now also run with the download link option alone
- Update **Auto Approve Driver Updates (Scheduled)** Runbook in Org/Devices - now produces a driver approval detail report (policy, driver name, version, manufacturer, driver class, release date and per-driver approval outcome) as CSV/Excel attachment and download; the per-policy driver lists in the email body are capped at 15 entries with a pointer to the attached report
- Add **Sync MFA Secure Users To Group (Scheduled)** Runbook in Org/Security
  - Synchronizes an Entra ID group with all member users that have at least one "secure" MFA method registered, based on the Entra authentication methods registration report (`userRegistrationDetails`)
  - Secure method groups are configurable via toggles: Passkeys/FIDO2, platform credentials (Windows Hello for Business / macOS Secure Enclave), Microsoft Authenticator app, software OTP, hardware OTP and certificate-based authentication
  - Optional strict mode (`SecureOnly`): users that also have an unsecure method registered (phone, email, security questions) never qualify and are removed from the group
  - Hidden expert parameters allow fully custom comma-separated secure/unsecure method lists; a companion documentation page lists every known `methodsRegistered` value with its classification
  - Optional email report (`SendEmail`, disabled by default; the recipient field only appears when enabled) and optional download links (`CreateDownloadLink`, disabled by default, uses the `RJReport.*` tenant settings); report files (CSV and Excel) are only generated when one of the two options is enabled
  - Large-tenant safe email delivery: when the CSV files exceed the email attachment size budget, the mail is sent with only the Excel workbook attached (complete data in compressed form) and a corresponding note; a failed full-size send is retried automatically with the workbook only
  - The Excel report (via `Export-RjRbXlsx`) contains an "Info" cover sheet with the chosen parameters and result counts, a "Changes" worksheet (added users highlighted in green, removed in red) and an "All Users" worksheet with the per-user method evaluation
- Introduce the inline helper function `Export-RjRbXlsx` - a dependency-free Excel (xlsx) report writer (pure .NET, no additional PowerShell modules required) - and use it in **Report Devices Without Primary User (Scheduled)** (Org/Devices), **Report Users With More Than 5 Devices (Scheduled)** (Org/Devices) and **List Group Memberships** (User/General)
  - The reports are now additionally exported as a formatted Excel workbook - attached to the report email and included in the storage upload alongside the CSV files
  - Typed cells: .NET numbers and dates as well as ISO-8601 date strings become real, sortable Excel values (localized by the client); serial numbers, IMEIs and other IDs always stay text and formula injection is not possible; http/https URLs become clickable hyperlinks
  - RealmJoin-branded report design: custom table style with a navy header (white bold text) and zebra striping that follows re-sorting; an explicit white second stripe keeps grid lines from showing through inside the table; worksheet tab colors (first tab in RealmJoin orange, further tabs in gray); frozen header row with filter dropdowns and calculated column widths
  - Optional `CoverSheet` parameter that renders an indented "Info" cover worksheet: large navy title with an orange accent line plus label/value rows (e.g. tenant, generation time, runbook version, filters)
  - Optional `HighlightRules` parameter for conditional formatting of status columns (exact match, case-insensitive; Green/Red/Yellow classic Excel presets)
  - Optional `DataBarColumns` parameter that renders orange in-cell data bars for numeric columns, making outliers visible at a glance while the cells stay sortable and filterable
  - Optional `HyperlinkText` parameter for friendly hyperlink display texts per column (e.g. "Open in Intune" instead of the full URL; the link target stays the URL)
  - Optional `HideGridLines` and `UseThousandsSeparator` switches (both off by default)
  - Automatic print setup: orientation (portrait/landscape) is derived from the content width, the table is scaled to one page wide and the header row is repeated on every printed page
  - **Report Users With More Than 5 Devices** delivers its summary and detail exports as a single workbook with two worksheets ("Summary" and "Details"), starts it with an "Info" cover worksheet (report name, generation time (UTC), runbook version, scope and result counts) and highlights the "InIntune" column via conditional formatting ("yes" in green, "no" in red; the rule is skipped automatically when the column is omitted via `IntuneOnlyDevices`)

## 2026-07-15

- Update **Report Devices Without Primary User (Scheduled)** Runbook in Org/Devices
  - Add the device operating system to the report output, the CSV export and the email report
  - Add platform filter parameters (`IncludeWindows`, `IncludeMacOS`, `IncludeIOS`, `IncludeAndroid`, `IncludeOther`) to limit the report to selected platforms; all platforms are included by default
  - The selected platforms are listed in the runbook output and the email report
  - Optimize the managed device query so only the required device properties are requested from Microsoft Graph
  - Add an optional download link (`CreateDownloadLink`, disabled by default): the report CSV is uploaded to an Azure Storage Account and a time-limited download link is returned in the runbook output (uses the `RJReport.StorageAccount.*` settings)
- Update **Report Users With More Than 5 Devices (Scheduled)** Runbook in Org/Devices
  - Enhance the detailed CSV export: each device entry now includes the device display name
  - Rename the `DeviceId` column to `DeviceObjectId` to clarify that it contains the Entra object ID, and add an `EntraIDDeviceID` column with the Entra ID device ID
  - Add an `InIntune` column ("yes"/"no") to the detailed CSV export, indicating whether the device is also present in Intune as a managed device
  - Add an `IntuneOnlyDevices` parameter (disabled by default) to limit the report to devices that are present in Intune; the `InIntune` column is omitted in this case and the report scope is noted in the email
  - Add an optional download link (`CreateDownloadLink`, disabled by default): the summary and detail CSV files are uploaded to an Azure Storage Account and time-limited download links are returned in the runbook output (uses the `RJReport.StorageAccount.*` settings)
- Enable the "Scheduled" option for the following runbooks in Org/Devices (files renamed with the `_scheduled` suffix):
  - **Report Devices Without Primary User**
  - **Report Users With More Than 5 Devices**
  - **Report Windows Devices Without Autopilot**

## 2026-07-10

- Add **Wipe Managed App Data** Runbook in Device/General
  - Performs an "App selective wipe" (MAM) for a device, mirroring the Intune portal flow *Apps > App selective wipe > Create wipe request* - removes company data from apps protected by app protection policies without wiping the whole device (typical use case: lost or stolen MAM-managed devices)
  - Resolves the users registered on the device, matches their MAM app registrations against the device (via `azureADDeviceId`, with a device-name fallback for registrations without an EntraID device id) and creates a wipe request per affected user/device tag via `wipeManagedAppRegistrationsByDeviceTag`
  - Wipe requests can be monitored/cancelled in the Intune portal under *Apps > App selective wipe*
  - Requires the `DeviceManagementApps.ReadWrite.All`, `Device.Read.All` and `User.Read.All` Graph permissions

## 2026-07-09

- Update **Wipe Device** Runbook in Device/General
  - Add optional `addToExclusionGroup` switch that adds the (Windows) device to the compliance exclusion group (`exclusionGroupName`), granting it a longer compliance grace period after it is re-enrolled via Autopilot (aligns with the **Check Device Onboarding Exclusion** runbook)
  - Add an optional `exclusionGroupId` parameter (hidden by default) that, when set, always overrides `exclusionGroupName` to avoid display-name conflicts;
  - The exclusion group is resolved and validated in an upfront preflight check, so the runbook aborts before any destructive action (wipe/delete/disable) if the group is missing, avoiding a "half-baked" device state
  - The device is added before any EntraID object deletion; the operation is skipped for non-Windows devices, when the device is being deleted from EntraID, or when it is already a member of the group
  - Add the `GroupMember.ReadWrite.All` Graph permission

## 2026-07-08

- Add **Sync Channel Or Group Members** Runbook in Org/General
  - Scheduled runbook that mirrors membership in one direction: shared channel members into a security group, group members into another group, or group members into a shared channel
  - Adding missing members is always performed; removing members that only exist in the target is opt-in via `RemoveExtraMembers`
  - Group sources are expanded transitively; guest handling (`IncludeGuests`) and removing channel members from the host team (`RemoveFromTeam`) are configurable, plus a `WhatIfMode` dry run
  - Optional email report and time-limited download link (CSV of all changes) via the `RJReport.*` settings
- Update **Wipe Device** Runbook in Device/General
  - The Microsoft Defender for Endpoint risk check (`skipWipeIfAtRisk`) now runs as an upfront preflight check before any device object or wipe operations are performed
  - When the device's risk score is Medium or High, the runbook aborts with a clearly visible warning banner and a distinct error message, protecting forensic data of devices potentially involved in a security incident

## 2026-07-07

- Add **Add GSA Application Registration** Runbook in Org/Applications
  - Creates a Global Secure Access application (Enterprise App or Quick Access App) from the application template, assigns a connector group and adds an application segment (FQDN, IP, CIDR or IP range)
  - Creates a security group per naming scheme and assigns it to the application's service principal (with retry to handle replication delays)
  - Naming scheme is configurable via Runbook Customization: app prefix (default `GSA-`, free text) and admin-defined group prefix (default `App - Entra - GSA - `, shown read-only in the UI)
  - Pre-flight validation (connector group, names) before anything is created; update mode adds segments to an existing application; rollback removes objects created in a failed run
- Add **Delete GSA Application Registration** Runbook in Org/Applications
  - Deletes a GSA application by display name including its naming scheme security group; verifies the target is a GSA / App Proxy application before deleting
  - Other assigned groups are listed but only deleted with explicit opt-in (`deleteAllAssignedGroups`)

## 2026-07-01

- Update **List Group Memberships** and **List Group Ownerships** Runbooks in User/General
  - Add optional email delivery (`SendMail`/`EmailTo`) that sends the result as a CSV attachment
  - Add optional download link creation (`CreateDownloadLink`) that uploads the CSV via `Publish-RjRbFilesToStorageContainer` and returns a time-limited link in the runbook output
  - Add the `Az.Accounts` module requirement and the `Mail.Send` and `Organization.Read.All` Graph permissions

## 2026-06-30

- Update **Wipe Device** Runbook in Device/General
  - Add optional `skipWipeIfAtRisk` parameter (default off): when enabled, the wipe is only performed if the device's Microsoft Defender for Endpoint risk score is not Medium or High. This protects forensic data (e.g. logs) of devices potentially involved in a security incident from being destroyed.
  - Adds the `WindowsDefenderATP` permission `Machine.Read.All`.
- Add **Check Defender Status** Runbook in Device/Security
  - Compares a device between Entra ID and Microsoft Defender for Endpoint based on its Entra device ID, reporting presence, onboarding/health state and the Defender risk score.

## 2026-06-18

- Bump required `RealmJoin.RunbookHelper` module version from `0.8.6` to `0.8.7` across all runbooks
  - this module version includes new functions for password/key vault handling and several improvements to the email-sending function, including improved compatibility with Outlook Classic
- Increment each affected runbook's internal `$Version` by one patch level (e.g. `1.0.0` → `1.0.1`)
- Bump required `Microsoft.Graph.Authentication` module version from `2.37.0` to `2.38.0` across all affected runbooks

## 2026-06-16

- Add **Add Exchange Online Mail Contact** Runbook in Org/Mail
  - Creates an Exchange Online external mail contact via `New-MailContact` using managed identity authentication.
  - Validates external email address format and checks for duplicate contacts, aliases, and display names before creation.
  - Optionally sets first name, last name, and alias, and supports hiding the contact from the Global Address List.

## 2026-06-12

- Add "do not reply" footer to all runbooks sending email via `Send-RjReportEmail` (localized where applicable)
- Add optional `ServiceDeskPortalUrl` and `ServiceDeskTicketUrl` parameters (both hidden by default) to all runbooks that include Service Desk contact information in notification emails; if configured, each is rendered as a clickable link in the Service Desk section
  - `ServiceDeskPortalUrl` is sourced from the RJReport tenant setting `RJReport.ServiceDesk_PortalUrl`
  - `ServiceDeskTicketUrl` is a direct link to the related Service Desk ticket; empty by default, so no ticket link is added
  - **Reset MFA**, **List MFA Methods**, **Set or Remove Mobile Phone MFA**, **Create Temporary Access Pass** in User/Security
  - **Notify Users About Stale Devices (Scheduled)** in Org/Devices
- Update **Cleanup Autopilot Devices (Scheduled)** Runbook to Org/Devices
  - Add Parameter `Manufacturer` and `Model` to allow filtering for specific device models, which can be useful for targeting cleanup efforts on certain types of devices that are more prone to enrollment issues or that are being phased out.
- Update **Add User** Runbook in User/Userinfo section
  - Add support for setting the user's sponsor

## 2026-06-09

- Add **Cleanup Autopilot Devices (Scheduled)** Runbook to Org/Devices
  - This runbook identifies and removes orphaned or never-enrolled Autopilot devices based on configurable criteria, with optional email reporting of the cleanup results. It also includes an option to delete the corresponding Entra ID device objects for orphaned devices, which can help maintain a clean directory and prevent confusion in device management. The runbook is designed to be run on a scheduled basis to ensure ongoing maintenance of the Autopilot device inventory.

## 2026-06-08

- Update **Report Primary User Mismatch (Scheduled)** Runbook in Org/Devices
  - Add optional inclusion of devices whose Intune primary user has been deleted from Entra ID in the report. Disabled by default.

## 2026-06-03

- Add **Sync Shared Channel Owners (Scheduled)** Runbook in Org/General
  - Ensures the members of a mapped security group are owners of selected Teams and of every shared channel those teams host (shared channels do not inherit ownership from their parent team)
  - Teams are targeted by exact display name; the team-name-to-owner-group mapping is maintained centrally via the `SharedChannelOwners.Mapping` org setting
  - Add-only (existing owners/members are never removed); `WhatIfMode` dry run
  - Optional email report (via `Send-RjReportEmail`) and/or storage download link, each with per-team and per-change CSV output (both default off)
- Add **Report Primary User Mismatch (Scheduled)** Runbook in Org/Devices
  - Compares the primary user recorded in Intune against the primary user recorded in the RealmJoin customer API for Windows managed devices, flags any device where the primary user differs, and emails the differences with a CSV attachment on a scheduled basis.

## 2026-06-02

- Bump `Microsoft.Graph.Authentication` module to >= 2.37.0 in all runbooks that use it
- Add **Report Windows Devices Without Autopilot** Runbook in Org/Devices
  - Lists all Windows Entra device objects that have no associated Windows Autopilot object (matched via the Autopilot object's `azureActiveDirectoryDeviceId`)
- Update **Outphase Device** Runbook in Device/General
  - Add optional Microsoft Defender for Endpoint exclusion: tags the device with a configurable exclusion tag (default `ExcludeFromRemediation`) to mark it as excluded from remediation (opt-in, default off)
  - Consolidates the previously separate Defender exclusion variant into this Runbook
  - Adds the `WindowsDefenderATP` permissions `Machine.Read.All` and `Machine.ReadWrite.All`
- Update **Outphase Devices** Runbook in Org/Devices
  - Add the same optional Microsoft Defender for Endpoint exclusion tagging, applied to every device in the list (opt-in, default off)
  - Adds the `WindowsDefenderATP` permissions `Machine.Read.All` and `Machine.ReadWrite.All`

## 2026-06-01

- Bump `RealmJoin.RunbookHelper` to >= 0.8.6 in every Runbook that uses the module
  - This module version ships an extensive update to the email-sending function around image embedding and Outlook Classic compatibility
- Update **Export Enterprise Application Users** Runbook in Org/Applications
  - Remove inline `Publish-RjRbFilesToStorageContainer` helper function — now provided by `RealmJoin.RunbookHelper` >= 0.8.6
- Update **Office 365 License Report** Runbook in Org/General
  - Remove inline `Publish-RjRbFilesToStorageContainer` helper function — now provided by `RealmJoin.RunbookHelper` >= 0.8.6
- Update **Check Device Onboarding Exclusion (Scheduled)** Runbook in Org/General
  - Fix `System.OutOfMemoryException` on tenants with large Intune inventories: managed devices are now filtered server-side instead of pulling the full inventory into memory and filtering client-side
  - Migrate to native Microsoft Graph

## 2026-05-27

- Update **Reset MFA** Runbook in User/Security
  - Add `NotifyUser` option: optionally sends a notification email to the target user when an administrator resets their MFA methods (default off/setting hidden)
  - Add `EmailFrom`, `ServiceDeskDisplayName`, `ServiceDeskEmail`, `ServiceDeskPhone` parameters for email configuration (sourced from RJReport tenant settings, all hidden by default)
  - Add `LanguageOverride` parameter to force DE or EN email language (default: auto-detect via usage location)
  - Add StatusQuo section to resolve user display name, primary email, and usage location
  - File renamed from `reset-mfa.ps1` to `reset-MFA.ps1` (capital letters)
- Update **Set or Remove Mobile Phone MFA** Runbook in User/Security
  - Add `NotifyUser` option: optionally sends a notification email to the target user when an administrator adds or removes their mobile phone MFA method (default off/setting hidden)
  - Add `EmailFrom`, `ServiceDeskDisplayName`, `ServiceDeskEmail`, `ServiceDeskPhone` parameters for email configuration (sourced from RJReport tenant settings, all hidden by default)
  - Add `LanguageOverride` parameter to force DE or EN email language (default: auto-detect via usage location)
  - Email text distinguishes between add and remove actions
  - File renamed from `set-or-remove-mobile-phone-mfa.ps1` to `set-or-remove-mobile-phone-MFA.ps1` (capital letters)

## 2026-05-26

- Update **List MFA Methods** Runbook in User/Security
  - Add support for overriding the language of the user notification email with a parameter

## 2026-05-20

- Update **Update User** Runbook in User/Userinfo section
  - Add support for updating the user's manager

## 2026-05-15

- Add **Manage Archive Mailbox** Runbook to User/Mail
  - Enables, disables, or retrieves the current status of the in-place archive mailbox for an Exchange Online user
  - When enabling, automatically reconnects a soft-deleted archive mailbox (within 30 days) instead of creating a new one
  - Disable action includes a note that the archive can be recovered within 30 days

## 2026-05-13

- Update **Report Apple MDM Cert Expiry (Scheduled)** Runbook in Org/General
  - Fix VPP tokens being silently dropped from the report due to a faulty paged-result check
  - Fix DEP onboarding settings using the same faulty paged-result check
  - Only send the email report when at least one alert is detected (aligns with the License Threshold Report behavior)

## 2026-05-12

- Add **List MFA Methods** Runbook in User/Security
  - Lists all Microsoft Entra ID MFA and authentication methods registered for a target user.
  - Optionally masks phone numbers (last 4 digits only), with an option to display them in full (default off/setting hidden).
  - Optionally sends a notification email to the user when an administrator retrieves their MFA methods (default off/setting hidden).
- Improve PSScriptAnalyzer compatibility across several runbooks by resolving issues or suppressing false positive warnings:
  - **Assign Groups By Template (Scheduled)** Runbook in Org/General
    - `PSReviewUnusedParameter` for the `GroupsTemplate` parameter, which is used indirectly via RJ Portal Customization to populate the `GroupsString` parameter
  - **Export Enterprise Application Users** Runbook in Org/Applications
    - Remove unused parameter `rfcDate``
    - Restructure script with proper regions and parameter logging
  - **Office 365 License Report** Runbook in Org/General
    - Remove unused parameter `rfcDate`
    - Restructure script with proper regions and parameter logging
  - **Create Endpoint Analytics Baseline (Scheduled)** Runbook in Org/Devices
    - Replace empty try/catch blocks by directly using `Disconnect-MgGraph` with `-ErrorAction SilentlyContinue`
  - **List Admin Users** Runbook in Org/Security
    - Replace empty `try/catch` blocks
  - **Export Policy Report** Runbook in Org/General
    - Replace empty `try/catch` blocks

## 2026-05-07

- Update **Add Shared Mailbox** Runbook in Org/Mail
  - Add parameter for time zone selection with predefined options and default value

## 2026-05-06

- Update **Invite External Guest Users** Runbook in Org/General
  - Add parameter to handle sponsor assignment
  - Modify summary for manager and sponsor to show the UPN instead of the ID for better readability
  - Add support for customized email invitation message and invite redirection URL as parameters

## 2026-04-30

- Update **Office 365 License Report** Runbook in Org/General
  - Add `includeUserData` parameter to optionally include real user data (UPNs) in Graph activity reports by temporarily disabling the Microsoft 365 report privacy setting
  - Add `ReportSettings.ReadWrite.All` permission to support toggling report privacy setting
  - Restructure script with proper regions, parameter logging and enhanced error handling
  - Update PowerShell module
- Add **Dedeup Device Names (Scheduled)** Runbook to org/devices section
  - Renames the most recently enrolled duplicate using a configurable prefix and random digit suffix; syncs resolved names to Autopilot
  - OS filter parameter (All / Windows / macOS / Other); skips personal-owned devices and unsupported platforms with warnings
  - Checks for pending rename actions before queuing to avoid duplicate MDM commands
- Update **Export Enterprise Application Users** Runbook in Org/Applications
  - Update the export function to the enhanced one used in the Office 365 License Report runbook

## 2026-04-29

- Update **Invite External Guest Users** Runbook in Org/General
  - Add Parameter: Given name, Surname, Manager, UsageLocation, Company
  - Add DisplayName generation based on given name and surname if display name is not provided

## 2026-04-24

- Update **Export Policy Report** Runbook in Org/General
  - Replace all `$top=1000` Graph API calls with `Get-GraphPagedResult` to correctly handle pagination and prevent missing policies in large tenants
  - Add helper function and restructure script with proper regions
  - Add logging of the count of retrieved policies for each policy type

## 2026-04-21

- Update **Enroll Updatable Assets** Runbook in Device/General
  - Add "All" option to `UpdateCategory` to sequentially enroll into Driver, Feature and Quality updates
  - Restructure script with proper regions and parameter logging

## 2026-04-13

- Update **Set Or Remove Mobile Phone MFA** Runbook in User/Security
  - Switch from UPN-based (`$UserName`) to Object ID-based (`$UserId`) user identification to fix 404 errors for guest users
  - Add user resolution after connect to display UPN, display name and guest user status
  - Add display of current phone method state (phone number and SMS Sign-In state) before making changes
  - Restructure error handling for Graph API 409 Conflict / "phoneNumberNotUnique" errors: suppress error, wait, verify actual MFA assignment state, and report success with SMS Sign-In conflict note if MFA was assigned
  - Add embedded `Find-PhoneNumberOwner` function to search for the user holding a phone number when MFA assignment truly fails
- Update **Find SMS Auth Phone Number** Runbook in Org/Security
  - Add dynamic progress interval based on total user count for batch processing output
  - Update "not found" output to indicate that soft-deleted user accounts may still hold the phone number reservation
- Add **Show FileVault Recovery Key** Runbook to Device/Security
  - This runbook retrieves and displays the FileVault recovery key for a specified Mac device.

## 2026-04-09

- Update **Add Defender Indicator** Runbook in Org/Security
  - Fix logic issue regarding the alert handling.
  - Optimized output of the runbook to provide clearer information about the created indicator and its status in Microsoft Defender.
- Add **Assign Groups By Template** Runbook in Device/General
  - Adds a device to one or more Entra ID groups using either group object IDs or display names.

## 2026-04-07

- Optimize PSScriptAnalyzer checkability across several runbooks by:
  - Suppress false positive PSScriptAnalyzer warnings across multiple runbooks
    - `PSUseDeclaredVarsMoreThanAssignments` for variables used inside ForEach-Object blocks or for output suppression
    - `PSReviewUnusedParameter` for parameters used indirectly via Get-Variable or RJ Portal Customization
    - `PSAvoidUsingPlainTextForPassword` for non-password type selector parameter
  - Fix PSUseApprovedVerbs naming issues in internal functions by replacing non-approved verbs with approved ones
  - Fix PSUseSingularNouns naming issues in internal functions through rename plural function names to singular
  - Affected runbooks:
    - **Show LAPS Password** - Device/Security
    - **Enroll Updatable Assets** - Device/General
    - **Unenroll Updatable Assets** - Device/General
    - **Unenroll Updatable Assets (Scheduled)** - Group/Devices
    - **Add Application Registration** - Org/Applications
    - **Report Expiring Application Credentials (Scheduled)** - Org/Applications
    - **Update Application Registration** - Org/Applications
    - **Outphase Devices** - Org/Devices
    - **Add Devices Of Users To Group (Scheduled)** - Org/General
    - **Add Primary Users Of Devices To Group (Scheduled)** - Org/General
    - **Add Security Group** - Org/General
    - **Add Viva Engage Community** - Org/General
    - **Assign Groups By Template (Scheduled)** - Org/General
    - **Check Assignments Of Devices** - Org/General
    - **Check Assignments Of Users** - Org/General
    - **Export CloudPC Usage (Scheduled)** - Org/General
    - **Export Policy Report** - Org/General
    - **Office365 License Report** - Org/General
    - **Get Teams Phone Number Assignment** - Org/Phone
    - **Backup Conditional Access Policies** - Org/Security
    - **Assign Groups By Template** - User/General
    - **Disable Teams Phone** - User/Phone
    - **Get Teams User Info** - User/Phone
    - **Set Teams Permanent Call Forwarding** - User/Phone
    - **Update User** - User/Userinfo
- Remove an unused parameter in an internal function in **Add Security Group** Runbook in Org/General
- Simplify internal `Save-ToDataTable` function in **Export CloudPC Usage (Scheduled)** Runbook by consolidating parameter sets into a single optional switch
- Fix typo in **Office 365 License Report** Runbook in Org/General
- Fix severity parameter not being passed to the API in **Add Defender Indicator** Runbook in Org/Security
- Output optimization in **Notify Changed CA Policies** Runbook in Org/Security
- Fix fromMailAddress parameter not being passed to the API in **Resize Windows 365** Runbook in User/General

## 2026-04-01

- Add **Create Endpoint Analytics Baseline (Scheduled)** Runbook to org/devices section
  - This runbook creates a new Endpoint Analytics Baseline in Microsoft Intune
  - Naming Schema can be adjusted in the runbook parameters, e.g. to include a timestamp for better tracking of baseline versions

## 2026-03-27

- Add **Auto Approve Driver Updates (Scheduled)** Runbook to org/devices section
  - This runbook automatically approves pending driver updates in Intune based on specified criteria (e.g., device category, driver update class) on a scheduled basis.
- Add **Sync Apple Tokens** Runbook to org/general section
  - This runbook synchronizes Apple MDM push notification tokens between Intune and Apple Push Notification Service (APNS) to ensure that devices receive timely updates and notifications.
- Update **Create Temporary Access Pass** Runbook in user/security section
  - Add parameter validation for the duration of the temporary access pass to ensure it falls within acceptable limits
  - Add support for user notification via email when a temporary access pass is created
    - Could be enabled via Runbook Customization parameters
    - Based on usage location of the user, the email will be sent in German if the usage location is Germany, otherwise in English
- Update **Update Application Registration** Runbook in org/applications section
  - Add output of the updated redirect URI list for better visibility of the changes made by the runbook

## 2026-03-24

- Fix pagination function and replace with simplified Get-GraphPagedResult function in multiple runbooks:
  - **Report Application Registration** - Org/Applications
  - **Report Expiring Application Credentials (Scheduled)** - Org/Applications
  - **Notify Users About Stale Devices (Scheduled)** - Org/Devices
  - **Report Devices Without Primary User** - Org/Devices
  - **Report Stale Devices (Scheduled)** - Org/Devices
  - **Report Users With More Than 5 Devices** - Org/Devices
  - **Add Primary Users Of Devices To Group (Scheduled)** - Org/General
  - **Report Apple MDM Cert Expiry (Scheduled)** - Org/General
  - **Report License Assignment (Scheduled)** - Org/General
  - **Find SMS Auth Phone Number** - Org/Security
  - **List Admin Users** - Org/Security
  - **Monitor Pending EPM Requests (Scheduled)** - Org/Security
  - **Report EPM Elevation Requests (Scheduled)** - Org/Security
  - **Set Or Remove Mobile Phone MFA** - User/Security

## 2026-03-20

- Add **Find SMS Auth Phone Number** Runbook to Org/Security
  - This runbook searches for which user has a specific phone number registered for SMS Sign-In or as a phone MFA method in Microsoft Entra ID. It helps administrators identify phone number ownership for troubleshooting "phoneNumberNotUnique" errors.
- Update **Set or Remove Mobile Phone MFA** Runbook in User/Security
  - Add detection and reporting for "phoneNumberNotUnique" errors when a phone number is already reserved for SMS Sign-In by another user
  - Adapt to native GraphAPI Calls

## 2026-03-10

- Add **Set Primary User** Runbook to device/general section
  - This runbook allows you to set or change the primary user of a device in Intune, which can be useful for ensuring accurate device management and reporting.
- Add **Add Primary Users Of Devices to Group (Scheduled)** Runbook to group/general section
  - This runbook automatically adds the primary users of devices that meet specified criteria (e.g., platform, last activity date) to a designated group on a scheduled basis, helping to keep user groups up to date with device ownership.

## 2026-03-06

- Add **Check Device Compliance** Runbook to Org/Devices
  - This runbook checks the compliance status of devices in Intune and can be used to identify the reason for this status.
- Update **Export Enterprise Application Users** Runbook to Org/Applications
  - Add generalized function for the export to Azure Storage Account.

## 2026-02-25

- Update documentation for **Notify Users About Stale Devices (Scheduled)** Runbook
  - Added detailed instructions for email configuration and custom mail template usage in the runbook documentation to enhance clarity and usability for users setting up email notifications.
  - Added Mail Template Language Selection section (EN, DE, Custom)
- Add **Show Bitlocker Recovery Key** Runbook to Device/Security section
  - This runbook retrieves and displays the BitLocker recovery key for a specified device.
- Update **Assign OWA Mailbox Policy** Runbook to User/Mail section
  - Added new OWA mailbox policies to the selection options, including "OwaMailboxPolicy-NoSignatures" for users who should not have email signatures in OWA, "BookingsCreators" for users who create Bookings appointments and need the corresponding add-in enabled and "GetCurrent" to assign the currently active policy for the user.
- Update **Check Assignments Of Users** Runbook to Org/General section
  - Added support for processing multiple users in a single run by multi user picker.
  - Add required permissions for app assignment checks to the documentation.
- Update **Check Assignments Of Groups** Runbook to Org/General section
  - Added support for processing multiple groups in a single run by multi group picker.

## 2026-02-24

- Update **Unenroll Updatable Assets** to **Unenroll Updatable Assets (Scheduled)** (in group/general)
  - Add option to include user owned devices in the unenrollment process, which allows for a more comprehensive management of updatable assets by optionally targeting devices that are owned by users which are in membership of the specified group.
- Update **List Admin Users** Runbook
  - Add output of PIM role assignment status (permanent vs eligible) and expiration date to the runbook output and CSV export.

## 2026-02-20

- Add two new Endpoint Privilege Management (EPM) runbooks for org/security:
  - **Monitor Pending EPM Requests (Scheduled)**: Monitoring for pending elevation requests requiring admin review. Sends email notifications only when pending requests exist, includes optional detailed CSV export.
  - **Report EPM Elevation Requests (Scheduled)**: Reporting for EPM elevation requests with flexible filtering by status (Pending, Approved, Denied, Expired, Revoked, Completed) and time range.
- Update **Export All Intune Devices** Runbook
  - Fix issue, regarding some properties if the device primary user data is missing or incomplete
  - Add filtering option to only include devices that are members of a specific group to avoid exporting all devices in large tenants and to focus on relevant devices.
    - With group picker for easier selection of the group
- Complete overhaul of the comment-based help in **all runbooks** to improve clarity, consistency and detail of the documentation, including:
  - More detailed descriptions of the runbooks' functionality and parameters
  - Clearer instructions for required permissions and setup steps
  - Improved formatting for better readability
- Removed **Report Last Device Contact by Range** Runbook, as the functionality is now covered by the updated **Report Stale Devices (Scheduled)** Runbook with enhanced filtering options.
- Add **Notify Users About Stale Devices (Scheduled)** Runbook, which sends email notifications to users with stale devices based on last activity date and platform. This runbook complements the reporting functionality by proactively notifying users about their stale devices and providing guidance for remediation.
- Update **Report Stale Devices (Scheduled)** Runbook, Include/Exclude User Groups

## 2026-02-04

- Update documentation for permissions used by the Application Registration runbooks
  - Replaced the required app role assignment **Application.ReadWrite.All** with **Application.ReadWrite.OwnedBy** to improve security.
  - Removed **Directory.ReadWrite.All**, as it is not required for the operations performed by these runbooks.

## 2026-01-30

- Update org/devices/outphase-devices Runbook
  - Added handling for serial numbers not found in Intune, but provided for outphasing regarding autopilot devices.

## 2026-01-27

- Update RealmJoin.RunbookHelper to v0.8.5 in all runbooks
- Remove redundant email functions following runbooks:
  - org/applications/report-expiring-application-credentials_scheduled
  - org/devices/report-devices-without-primary-user
  - org/devices/report-last-device-contact-by-range
  - org/devices/report-stale-devices_scheduled
  - org/devices/report-users-with-more-than-5-devices
  - org/general/report-apple-mdm-cert-expiry_scheduled
  - org/general/report-license-assignment_scheduled

## 2026-01-22

- Update Show LAPS Password Runbook
  - Add check for empty credentials to prevent script failure when no LAPS password exists
- Update List Admin Users Runbook
  - Add info, if PIM role assignments are permanent or eligible and their expiration date
  - Add switch to also enhance the csv export

## 2026-01-07

- Fix error handling in list inactive enterprise applications runbook
- Add parameter validation to rename device runbook

## 2026-01-06

- Update Graph PowerShell Module to 2.34.0 in following runbooks:
  - device/general/remove-primary-user
  - group/general/list-all-members
  - org/applications/report-application-registration
  - org/applications/report-expiring-application-credentials_scheduled
  - org/devices/report-devices-without-primary-user
  - org/devices/report-last-device-contact-by-range
  - org/devices/report-stale-devices_scheduled
  - org/devices/report-users-with-more-than-5-devices
  - org/general/Invite-external-guest-users
  - org/general/add-security-group
  - org/general/export-policy-report
  - org/general/report-apple-mdm-cert-expiry_scheduled
  - org/general/report-license-assignment_scheduled
  - org/security/list-users-by-MFA-methods-count

## 2025-12-30

- Add handling for skipping role and on-premises groups in offboarding scripts in following runbooks:
  - user/general/offboard-user-permanently
  - user/general/offboard-user-temporarily
  - user/mail/convert-to-shared-mailbox

## 2025-12-12

- Fix nested group handling in Add Devices of Users to Group (scheduled) Runbook

## 2025-11-20

- Add Report License Assignment Runbook (scheduled)
  - Thresholds for license availability reporting:
    - Minimum threshold: Alert when available licenses fall below this number
    - Maximum threshold: Alert when available licenses exceed this number

## 2025-11-13

- Enhance CSS part in all reporting runbooks
- Update PowerShell module version in all reporting runbooks

## 2025-11-10

- New Add or Remove Tenant Allow/Block List Runbook
- Update Teams PowerShell Module to 7.5.0 in all Teams Phone Runbooks
- Separate Exchange Module definitions

## 2025-11-06

- Update Set or Remove Mobile Phone MFA Runbook
  - Clarify phone number format in description and parameter help

## 2025-10-22

- Update Add Shared Mailbox Runbook
  - Add functionality to add shared mailbox with same alias but different domain
- Add List Group Memberships Runbook

## 2025-10-16

- Update Report Apple MDM Cert Expiry (scheduled) Runbook
  - Update regarding new email functions
- Update Report Devices Without Primary User Runbook
  - Update regarding new email functions
- Update Report Users With More Than Five Devices Runbook
  - Update regarding new email functions
- Update Report Last Device Contact By Range Runbook
  - Update regarding new email functions
- Update List Stale Devices Runbook
  - Update regarding new email functions
- Update general mail setup documentation
  - Improve clarity and detail on email configuration steps
- Upgrade to List Application Credentials Expiry to Report Expiring Application Credentials (Scheduled) Runbook

## 2025-10-06

- Update List Application Runbook
- Add Resource Account License Check to Get Teams User Info and Set Teams Phone Runbooks

## 2025-09-26

- Add runbook in Org/Applications
  - Updated/Added Versions add, update, delete and list application registrations

## 2025-08-27

- Add AVD runbook
  - device/avd/restart-host
    - Restart the AVD Session Host.
  - device/avd/toggle-drain-mode
    - Sets Drainmode on true or false for a specific AVD Session Host.
  - user/avd/user-signout
    - Removes (Signs Out) a specific User from their AVD Session.

## 2025-07-21

- Add runbook in Org/Devices:
  - "Delete stale devices (scheduled)"
    - Scheduled deletion of stale devices based on last activity date and platform.
    - Can be scheduled to run automatically and send a report via email.
  - "List stale devices (scheduled)"
    - Scheduled report of stale devices based on last activity date and platform.
    - Automatically sends a report via email.
  - "Sync device serial numbers to Entra ID (scheduled)"
    - Syncs serial numbers from Intune devices to Entra ID device extension attributes.
    - Helps maintain consistency between Intune and Entra ID device records.

## 2025-06-18

- Add runbook in Org/General:
  - "Invite external guest users"
    - Invite external guest users to the tenant and optionally add them to a specified group.
  - "Remove primary user"
    - Remove the primary user from devices in Intune.

## 2025-06-16

- Add runbook in Org/Devices:
  - "Report Last Device Contact by Range"
    - Get the devices based on the last device contact date and time, grouped by the specified ranges.
    - Also includes the filtering options for operating system.
  - "Report Users with more than five devices"
    - Get the users with more than five devices enrolled in Intune.
  - "Report devices without primary user"
    - Get the devices without a primary user assigned in Intune.

## 2025-05-02

- Update RealmJoin.RunbookHelper to v0.8.4 in all runbooks

## 2025-04-22

- Add documentation workflow and scripts to the repository

## 2025-03-05

- Update User/Phone/Set Teams permanent call forwarding
  - Make sure, that unanswered calls settings would be disabled before setting the forwarding

## 2025-02-24

- Update all phone related runbooks:
  - Teams PowerShell module updated to 6.8.0
  - Add Permissions in .Notes section
  - Remove outdated service user (credential) based connection
  - Update version number

## 2025-02-19

- New Runbook: Org/Phone/Get Teams Phone Number Assignment - Get the phone number assignment of the specified phone number and output the user if assigned

## 2025-02-13

- Update Runbook org/devices/ "outphase-devices" - add support for serialnumbers

## 2025-02-12

- Fix: add-devices-of-users-to-group_scheduled - add AndroidForWork condition

## 2025-02-11

- New Runbook: Group/General/List all members - list members of a specified EntraID group, including members from nested groups

## 2025-01-24

- Check UpdateAbleAssets (device and group): Adapted to new graph response, general rework
- Minor fixes (like typos) to multiple runbooks

## 2025-01-15

- Update Runbook: get-teams-user-info
  - Version 1.0.1
  - Changes:
    - Add support for group based policy assignment
    - Suppress warning for getting Call Queues
    - Enhance output for policies (TeamsVoiceApplicationsPolicy,CurrentTeamsSharedCallingRoutingPolicy)
    - Add current UsageLocation (important for Teams Dial Plan)
    - Update Teams PowerShell module version to 6.7.0
    - Add regions in the script
    - Remove old credential based connect from the Teams PowerShell Module

## 2024-12-05

- Add version info to all runbooks

## 2024-11-19

- Fix: Add devices of users to group: Filters for iOS/iPadOS updated

## 2024-11-27

- New Runbook: Multi-Device Outphasing

## 2024-11-14

- New Runbook: Add/remove a nested group to/from a group.

## 2024-11-11

- New Runbook: List all Administrative Template Policies

## 2024-11-08

- Updated runbook "Enroll updatableAssets" and moved to device

## 2024-11-07

- Fix: Autopilot Bulk Delete: Not all devices found.

## 2024-11-05

- New Runbook: Get BitLocker recovery key

## 2024-10-31

- Check/Unenroll-UpdateAbleAssets: Added option to unenroll from all categories. Several improvements in output and error handling. Bug fixes.

## 2024-10-30

- Check/Unenroll-UpdateAbleAssets: Relocated to groups and devices.
- Unenroll-UpdateAbleAssets: Fix issue with JSON encoding.

## 2024-10-28

- Get Teams User Info: Voicemail and CallQueue status added. Extended license check - is the application active in the license?
- All user/phone runbooks: Update MicrosoftTeams module

## 2024-10-21

- Add Security Group: Allowed characters for security groups added, Update of the required PowerShell module (newer version)

## 2024-10-14

- Fix: Show LAPS Password fails - MS Graph API change

## 2024-10-01

- New Runbook: Add Security Group

## 2024-10-07

- New Runbook: Add Microsoft Store App Logos

## 2024-10-12

- Fix: Export Policy Reports: Fixed issue where empty descriptions in settings would break the export.

## 2024-08-27

- New Runbook: Bulk retire devices from Intune
- New Runbook: Check Updatable Assets

## 2024-07-09

- New runbook: Check Assignments Of Users
- New runbook: Check Assignments Of Groups
- New runbook: Check Assignments Of Devices
- Resize W365: Added mail customization
- Resize W365: Fixed Info box
- Reporovision W365: Added mail customization

## 2024-06-20

- Add Devices Of Users To Group (Scheduled)
- Report Apple Mdm Cert Expiry
- List Application Creds Expiry - Supports App ID Filtering
- Allow "Enrolled Devices Report" to be scheduled

## 2024-06-19

- Moved "Check Device Onboarding Exlusion" into to repo
- Bulk Delete Devices From Autopilot
- Check AAD Sync Status
- Report Pim Activations
- Update: Export All Autopilot Devices

## 2024-06-12

- Office365 Support: Supprt for custom Azure Subscription ID
- Export Non Compliant Devices: Support for custom Azure Subscription ID
- Export All Intune Devices: Support for custom Azure Subscription ID

## 2024-06-04

- Fixed: Failed to add/remove owners from groups.

## 2024-04-05

- Set Room Mailbox Configuration: Only allow MailEnabled groups

## 2024-03-06

- Fix: Teams Phone Runbooks: Update phone number validation to include extension format

## 2024-03-01

- Fix: Convert to Shared Mailbox: Did not remove all groups
- Fix: Offboard User: Did not remove all groups

## 2024-02-29

- Show LAPS PW: Fix LAPS password retrieval and display device name

## 2024-02-28

- Updates to Teams Phone Runbooks

## 2024-02-20

- Export all Intune Devices: Added more fields (CompanyName and JobTitle)

## 2024-01-15

- New Runbook: Export all AutoPilot devices

## 2024-01-12

- Wipe Device: Support MacOS Obliteration Modes

## 2023-12-07

- Add/Remove Mail Address: Fix - Could not remove address

## 2023-12-05

- All Phone Runbooks: Update module versions and add validation for user input

## 2023-11-24

- Add Shread/Room/Equip. Mailbox: Add mailbox creation wait logic

## 2023-11-14

- List Mailbox Permissions: Only list Trustees with a mailbox in this tenant.
- Reset MFA: Handle token becoming invalid after failed auth. method deletion

## 2023-11-13

- (Un)Assign License: (fixed) Group prefix was case sensitive.
- Update User: (fixed) Fails if a group is not found.

## 2023-10-26

- List Inactive Devices: Fixed: Failed if the primary owner has been deleted from AAD.
- Assign groups by template: Performance improvements

## 2023-10-20

- Set User Photo: (fixed) Updated API Call

## 2023-10-17

- New Runbook: List a device's LAPS credentials (i.e. local admin passwords)

## 2023-09-28

- Avoid failed runs due to a known issue in Azure Automation / Avoid module dependency in param block

## 2023-09-18

- Update to RJRBHelper v0.8.3 - Fix problems with newer Azure Automation Containers

## 2023-09-07

- Teams Phone Runbooks: Bugfix (variables cleanup)

## 2023-08-18

- New Runbook: Assign groups by template (user and group scope)
- New Runbook: Reset mobile device PIN

## 2023-08-11

- Export Policy Report - Compatibility with Microsoft Graph PowerShell Module 2.x
- Updated Phone Runbooks

## 2023-08-04

- Updated Phone Runbooks

## 2023-08-02

- Updated Phone Runbooks

## 2023-07-20

- Set Out-of-Office: Allow blocking calendar for the Out-of-Office period

## 2023-07-19

- Export CloudPC Usage: Updated to reflect API changes.

## 2023-07-13

- New Runbook: Submit Defender Threat Indicator / Hash

## 2023-07-11

- New Runbook: Rename Device in Intune and Autopilot

## 2023-06-28

- Assign Windows 365 - Support FrontLine Worker (Shared Use Service Plan) Cloud PCs
- Unassign Windows 365 - Support FrontLine Worker (Shared Use Service Plan) Cloud PCs

## 2023-06-26

- Resize Windows 365 - Bugfix: Will not remove User Setting / Provisioning Policy

## 2023-06-21

- Export Policy Report - Ignore Cyrillic characters (as PanDocs does not support them).

## 2023-06-20

- Wipe Device: Support for Protected Wipe

## 2023-06-19

- Convert to Shared Mailbox - Dis-/Enable User on conversion and fixed potential issue with missing steps

## 2023-06-16

- Add equipment/room/shared mailbox: AAD user object is disabled by default.

## 2023-06-15

- Require update of RealmJoin.RunbookHelper to 0.8.1 prevent potential token leakage.
- New Runbook: Add Viva Engage (Yammer) Community

## 2023-05-26

- New Runbook: List/Export all non-compliant devices in Intune and corresponding compliance policies/settings
- Bugfix: List Admin Users: Some role assignments were not listed
- Change Exports to use ";" as delimiter and UTF8 file format for all runbooks

## 2023-05-11

- Assign Win365: Support long deployment times
- Convert to shared mailbox: Skip removing on-prem synced groups

## 2023-04-25

- New Runbook: Create an Application Registration

## 2023-03-29

- List inactive users: Supports listing users that have never logged on.
- New runbook: List PIM groups without owners

## 2023-03-28

- New Runbook: Create a report on a tenant's Intune and Conditional Access Policies

## 2023-03-23

- Configure Room Mailboxes: Allows setting Capacity
- Reprovision and Resize available for Windows 365 management

## 2023-03-15

- Added audit logging info to phone runbooks

## 2023-03-07

- Teams Phone: Update all user/phone runbook. Update to Teams Module v5. Better error handling.

## 2023-02-14

- Update User: Support User Templates, Group Management, PW Reset

## 2023-02-07

- New Runbook: Export CloudPC Usage Statistics

## 2023-02-01

- New Runbook: Remove Room/Shared/Booking Mailbox

## 2023-01-31

- New Feature: Assign/Unassign Windows365 Cloud PCs

## 2023-01-30

- New Feature: Manage MS Bookings
- New Runbook: set-booking-config: Enable Bookings (tenant-wide)

## 2023-01-13

- New Runbook: Sync all Intune Devices

## 2022-12-22

- Add Autopilot Device: Support assigning (optional) GroupTag

## 2022-12-02

- Report SPO Shared Links: Support anon. links

## 2022-12-01

- Import a device into Intune via corporate identifier.
- Add/remove user (from/to group): Support EXO based groups (Distribution Lists and Mail-enabled Sec. Groups)

## 2022-11-30

- Add shared mailbox: Option to localize new mailboxes.

## 2022-11-29

- Report SPO Shared Links: Support for private channels added

## 2022-11-28

- New runbook: Report extern. shared links in all teams to the respective teams owners

## 2022-11-25

- Bugfix - List Room Mailbox Config - Could not read config, if room UPN was not the same as primary eMail address
- Bugfix - Add/Remove eMail Address - Adding an address failed if mailbox has exactly one email address

## 2022-10-27

- Isolate Device / Restrict Device Code exec.: Bug fixed, incorrect behavior if device is not yet available in DefenderATP service.

## 2022-10-20

- Convert to shared mailbox:
  - Assign EXO E2 License if needed when converting to shared mailbox
  - Assign M365 Lic when converting back to user mailbox
  - Nicer output (UPN vs ID)
  - Remove groups when converting to shared mailbox

## 2022-10-04

- All runbooks report their Caller in Verbose output.

## 1.1.0 (2022-09-19)

## 2022-09-19

- List Admin Users: Export Admin-to-Role Overview as CSV (optional)

## 2022-09-15

- Add "Check-Autopilot-SerialNumbers" runbook

## 2022-09-13

- Add "List Room Mailbox Configuration" runbook
- "List Admin Users" will list/validate MFA Methods for each admin
- Reset PW allows to not "force change on next logon"

## 2022-09-7

- Add Shared Mailbox: Support Custom Domains

## 2022-08-02

- merge Teams Voice Runbook into master branch
- List mailbox permissions: add support for mail enabled groups as trustee

## 2022-07-22

- new runbook: List groups that have license assignment errors
- "Convert to shared mailbox" will now check for litigation holds, mbox size and archives and inform you if a license is needed.

## 2022-07-05

- new runbook: Add/Remove AzureAD group member

## 2022-06-20

- new runbook: Assign new AutoPilot GroupTag to a device

## 2022-06-14

- Add-User: Will only provision a license of there still licenses available
- new runbook: Add/Remove Public Folder
- Add Shared Mailbox: Support for redirecting sent mail

## 2022-06-08

- rewriting RBs to have max. one active "Customizing" block per Runbook
  - offboard-user-\*

## 2022-06-03

- moved all teams phone/voice related runbooks to branch "feature-teamsvoice".

## 2022-06-01

- rewriting RBs to have max. one active "Customizing" block per Runbook
  - outphase-device
- better output and error handling in several runbooks

## 2022-05-30

- offboard-user-\*:
  - Handle group ownership on offboarding (replace owner)
- new runbook: List a user's group ownerships

## 2022-05-25

- list-inactive-devices:
  - can read now alternatively query by last Intune sync
  - can export to CSV
- new runbook: list app registrations that are vulnerable to CVE-2021-42306.

## 2022-05-24

- list inactive app:
  - Fix - List of apps was truncated
  - Fix - Display AppId if DisplayName is not available

## 2022-05-20

- new runbook: List expiring AzureAD / PIM role assignments

## 2022-05-19

- new runbook: List/Add/Remove SmartScreen Exclusions (indicators) in MS Security Center

## 2022-05-16

- new runbook: Export all Intune devices (to a storage account)
- Many runbooks: Improve output
- device wipe and device outphase: Show owner/user UPN for the device

## 2022-05-12

- Add User: Supports adding users to Exchange Distr. Lists / mail enabled groups

## 2022-05-11

- Offboard user permanently / temporarily: Added support for removing Exchange groups / distr. lists
- Multiple Runbooks: Use displaynames instead of UIDs in output were possible for better readability

## 2022-05-06

- List expiring app credentials: Can limit output to creds about to expire.
- New Runbook: Report changes to Cond. Access Policies via eMail
  - intended for scheduled execution (daily)
  - needs Send eMail permissions
- New Runbook: List devices of members (users) in a group
  - Can optionally collect the devices into an AAD group

## 2022-05-05

- New Runbooks using MDE / Defender ATP
  - Isolate Device
  - Restrict Code Execution

## 2022-04-28

- New Runbook: Convert user mailbox to shared mailbox
- Fixes to "Add/Remove Group Owner"
  - add owners as members if needed
  - delete owner was broken

## 2022-04-21

- New Runbook: Set Room Mailbox Configuration

  Configure BookIn Policy, Auto-acceptance and other settings specific to room resources.

## 2022-04-20

- Bugfix: Corrected reporting for SendOnBehalf Mailbox permissions in multiple runbooks
- Better usernames reporting in user/mail runbooks

## 2022-04-12

- new runbook: Archive Team

## 2022-04-11

- moved to licensing report v2
- report "SendAs" and "SendOnBehalf" in List Mailbox Permissions

## 2022-03-30

- new runbook: List mailbox permissions

## 2022-03-23

- user_security_reset-mfa: Include reset of OATH and FIDO2 methods

## 1.0.1 (2022-03-10)

- Office 365 Lic. Reporting v2
  - Merged with 'CloudEconimics' reports intended for PowerBI

## 2022-02-16

- New Runbook: Set PAL / Azure Management Partner Link

## 2022-02-14

- Split Wipe/Outphase Runbook into two to allow separate roles/defaults

## 2022-02-09

- Support to create Distribution Groups as Roomlists

## 2022-02-02

- Bugfix - `group\general\add-or-remove-owner` could break if multiple users have similar display names

## 1.0.0 (2022-02-01)

- Official release of Runbook Library for RealmJoin and start of ongoing change tracking.
- User assignment in `org/general/add-autopilot-device` hidden by default as Microsoft is not supporting that feature anymore
- When auto creating UPNs in `org/general/add-user` German umlauts are automatically transcribed.
- All runbooks that were using the AzureAD module have been ported to use MS Graph natively
- Enabling/Disabling devices in Graph is currently limited to Windows devices. (MS limitation)
