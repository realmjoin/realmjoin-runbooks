<a name='runbook-overview'></a>
# RealmJoin runbook overview
This document provides a comprehensive overview of all runbooks currently available in the RealmJoin portal. Each runbook is listed along with a brief description or synopsis to give a clear understanding of its purpose and functionality.

To ensure easy navigation, the runbooks are categorized into different sections based on their area of application. The following categories are currently available:
- Device
- Group
- Organization
- User

Each category contains multiple runbooks that are further divided into subcategories based on their functionality. The runbooks are listed in alphabetical order within each subcategory.

# Runbooks - Table of contents

- [Device](#device)
  - [AVD](#device-avd)
      - [Restart Host](#restart-host)
      - [Toggle Drain Mode](#toggle-drain-mode)
  - [General](#device-general)
      - [Assign Groups By Template](#assign-groups-by-template)
      - [Change GroupTag](#change-grouptag)
      - [Check Device Compliance](#check-device-compliance)
      - [Check Updatable Assets](#check-updatable-assets)
      - [Enroll Updatable Assets](#enroll-updatable-assets)
      - [Outphase Device](#outphase-device)
      - [Remove Primary User](#remove-primary-user)
      - [Rename Device](#rename-device)
      - [Set Primary User](#set-primary-user)
      - [Sync Device](#sync-device)
      - [Unenroll Updatable Assets](#unenroll-updatable-assets)
      - [Wipe Device](#wipe-device)
      - [Wipe Managed App Data](#wipe-managed-app-data)
  - [Security](#device-security)
      - [Check Defender Status](#check-defender-status)
      - [Enable Or Disable Device](#enable-or-disable-device)
      - [Enable Or Disable Lost Mode](#enable-or-disable-lost-mode)
      - [Isolate Or Release Device](#isolate-or-release-device)
      - [Reset Mobile Device Pin](#reset-mobile-device-pin)
      - [Restrict Or Release Code Execution](#restrict-or-release-code-execution)
      - [Show Bitlocker Recovery Key](#show-bitlocker-recovery-key)
      - [Show Filevault Recovery Key](#show-filevault-recovery-key)
      - [Show Laps Password](#show-laps-password)
- [Group](#group)
  - [Devices](#group-devices)
      - [Check Updatable Assets](#check-updatable-assets)
      - [Unenroll Updatable Assets (Scheduled)](#unenroll-updatable-assets-(scheduled))
  - [General](#group-general)
      - [Add Or Remove Multiple Users](#add-or-remove-multiple-users)
      - [Add Or Remove Nested Group](#add-or-remove-nested-group)
      - [Add Or Remove Owner](#add-or-remove-owner)
      - [Add Or Remove User](#add-or-remove-user)
      - [Change Visibility](#change-visibility)
      - [List All Members](#list-all-members)
      - [List Owners](#list-owners)
      - [List User Devices](#list-user-devices)
      - [Remove Group](#remove-group)
      - [Rename Group](#rename-group)
  - [Mail](#group-mail)
      - [Enable Or Disable External Mail](#enable-or-disable-external-mail)
      - [Show Or Hide In Address Book](#show-or-hide-in-address-book)
  - [Teams](#group-teams)
      - [Archive Team](#archive-team)
- [Org](#org)
  - [Agent Identity](#org-agent-identity)
      - [Add Or Remove Sponsor Owner](#add-or-remove-sponsor-owner)
      - [Create Blueprint](#create-blueprint)
      - [Create Identity](#create-identity)
      - [Report CA Targets (Scheduled)](#report-ca-targets-(scheduled))
      - [Report Inventory (Scheduled)](#report-inventory-(scheduled))
      - [Report Signins (Scheduled)](#report-signins-(scheduled))
      - [Report Sponsors (Scheduled)](#report-sponsors-(scheduled))
      - [Transfer Sponsorships](#transfer-sponsorships)
  - [Applications](#org-applications)
      - [Add Application Registration](#add-application-registration)
      - [Add GSA Application Registration](#add-gsa-application-registration)
      - [Delete Application Registration](#delete-application-registration)
      - [Delete GSA Application Registration](#delete-gsa-application-registration)
      - [Export Enterprise Application Users](#export-enterprise-application-users)
      - [List Inactive Applications (Scheduled)](#list-inactive-applications-(scheduled))
      - [List Inactive Enterprise Applications](#list-inactive-enterprise-applications)
      - [Report Application Registration](#report-application-registration)
      - [Report Expiring Application Credentials (Scheduled)](#report-expiring-application-credentials-(scheduled))
      - [Update Application Registration](#update-application-registration)
  - [Collab](#org-collab)
      - [Add Or Remove SharePoint SiteCollection App Permission](#add-or-remove-sharepoint-sitecollection-app-permission)
      - [Check OneDrive Status](#check-onedrive-status)
      - [Fix SharePoint User Id Mismatch](#fix-sharepoint-user-id-mismatch)
      - [Get SharePoint SiteCollection Settings](#get-sharepoint-sitecollection-settings)
      - [Get SharePoint Tenant Settings](#get-sharepoint-tenant-settings)
      - [List SharePoint SiteCollection App Permission](#list-sharepoint-sitecollection-app-permission)
      - [List SharePoint SiteCollection Permission](#list-sharepoint-sitecollection-permission)
      - [List SharePoint SiteCollections](#list-sharepoint-sitecollections)
      - [Remove Inactive Guests From SharePoint (Scheduled)](#remove-inactive-guests-from-sharepoint-(scheduled))
      - [Report Shared Channel Members (Scheduled)](#report-shared-channel-members-(scheduled))
      - [Report SharePoint Retention Storage (Scheduled)](#report-sharepoint-retention-storage-(scheduled))
      - [Report SharePoint Tenant Storage (Scheduled)](#report-sharepoint-tenant-storage-(scheduled))
      - [Report Teams Channels (Scheduled)](#report-teams-channels-(scheduled))
      - [Set SharePoint SiteCollection Settings](#set-sharepoint-sitecollection-settings)
  - [Devices](#org-devices)
      - [Add Autopilot Device](#add-autopilot-device)
      - [Add Device Via Corporate Identifier](#add-device-via-corporate-identifier)
      - [Auto Approve Driver Updates (Scheduled)](#auto-approve-driver-updates-(scheduled))
      - [Cleanup Autopilot Devices (Scheduled)](#cleanup-autopilot-devices-(scheduled))
      - [Cleanup Duplicate Intune Devices (Scheduled)](#cleanup-duplicate-intune-devices-(scheduled))
      - [Create Endpoint Analytics Baseline](#create-endpoint-analytics-baseline)
      - [Dedup Device Names (Scheduled)](#dedup-device-names-(scheduled))
      - [Delete Stale Devices (Scheduled)](#delete-stale-devices-(scheduled))
      - [Get Bitlocker Recovery Key](#get-bitlocker-recovery-key)
      - [List Mobile Devices](#list-mobile-devices)
      - [Notify Users About Low Diskspace (Scheduled)](#notify-users-about-low-diskspace-(scheduled))
      - [Notify Users About Stale Devices (Scheduled)](#notify-users-about-stale-devices-(scheduled))
      - [Outphase Devices](#outphase-devices)
      - [Rename Devices By Group Tag (Scheduled)](#rename-devices-by-group-tag-(scheduled))
      - [Report Devices Low Diskspace (Scheduled)](#report-devices-low-diskspace-(scheduled))
      - [Report Devices Without Primary User (Scheduled)](#report-devices-without-primary-user-(scheduled))
      - [Report Primary User Mismatch (Scheduled)](#report-primary-user-mismatch-(scheduled))
      - [Report Realmjoin Agent Contact (Scheduled)](#report-realmjoin-agent-contact-(scheduled))
      - [Report Stale Devices (Scheduled)](#report-stale-devices-(scheduled))
      - [Report Users With More Than 5-Devices (Scheduled)](#report-users-with-more-than-5-devices-(scheduled))
      - [Report Windows Devices Without Autopilot (Scheduled)](#report-windows-devices-without-autopilot-(scheduled))
      - [Sync Device Serialnumbers To Entraid (Scheduled)](#sync-device-serialnumbers-to-entraid-(scheduled))
  - [General](#org-general)
      - [Add Devices Of Users To Group (Scheduled)](#add-devices-of-users-to-group-(scheduled))
      - [Add Management Partner](#add-management-partner)
      - [Add Microsoft Store App Logos](#add-microsoft-store-app-logos)
      - [Add Office365 Group](#add-office365-group)
      - [Add Or Remove SafeLinks Exclusion](#add-or-remove-safelinks-exclusion)
      - [Add Or Remove Smartscreen Exclusion](#add-or-remove-smartscreen-exclusion)
      - [Add Or Remove Trusted Site](#add-or-remove-trusted-site)
      - [Add Primary Users Of Devices To Group (Scheduled)](#add-primary-users-of-devices-to-group-(scheduled))
      - [Add Security Group](#add-security-group)
      - [Add User](#add-user)
      - [Add Viva Engange Community](#add-viva-engange-community)
      - [Assign Groups By Template (Scheduled)](#assign-groups-by-template-(scheduled))
      - [Bulk Delete Devices From Autopilot](#bulk-delete-devices-from-autopilot)
      - [Bulk Retire Devices From Intune](#bulk-retire-devices-from-intune)
      - [Check Aad Sync Status (Scheduled)](#check-aad-sync-status-(scheduled))
      - [Check Assignments Of Devices](#check-assignments-of-devices)
      - [Check Assignments Of Groups](#check-assignments-of-groups)
      - [Check Assignments Of Users](#check-assignments-of-users)
      - [Check Autopilot Serialnumbers](#check-autopilot-serialnumbers)
      - [Check Device Onboarding Exclusion (Scheduled)](#check-device-onboarding-exclusion-(scheduled))
      - [Enrolled Devices Report (Scheduled)](#enrolled-devices-report-(scheduled))
      - [Export All Autopilot Devices](#export-all-autopilot-devices)
      - [Export All Intune Devices](#export-all-intune-devices)
      - [Export Cloudpc Usage (Scheduled)](#export-cloudpc-usage-(scheduled))
      - [Export Non Compliant Devices](#export-non-compliant-devices)
      - [Export Policy Report](#export-policy-report)
      - [Invite External Guest Users](#invite-external-guest-users)
      - [List All Administrative Template Policies](#list-all-administrative-template-policies)
      - [List Group License Assignment Errors](#list-group-license-assignment-errors)
      - [Monitor Service Health (Scheduled)](#monitor-service-health-(scheduled))
      - [Office365 License Report](#office365-license-report)
      - [Report Apple MDM Cert Expiry (Scheduled)](#report-apple-mdm-cert-expiry-(scheduled))
      - [Report Intune Enrollment Readiness](#report-intune-enrollment-readiness)
      - [Report License Assignment (Scheduled)](#report-license-assignment-(scheduled))
      - [Report Pim Activations (Scheduled)](#report-pim-activations-(scheduled))
      - [Sync All Devices](#sync-all-devices)
      - [Sync Apple Tokens](#sync-apple-tokens)
      - [Sync Channel Or Group Members (Scheduled)](#sync-channel-or-group-members-(scheduled))
      - [Sync Shared Channel Owners (Scheduled)](#sync-shared-channel-owners-(scheduled))
  - [Mail](#org-mail)
      - [Add Distribution List](#add-distribution-list)
      - [Add Equipment Mailbox](#add-equipment-mailbox)
      - [Add Mail Contact](#add-mail-contact)
      - [Add Or Remove Public Folder](#add-or-remove-public-folder)
      - [Add Or Remove Teams MailContact](#add-or-remove-teams-mailcontact)
      - [Add Or Remove Tenant Allow Block List](#add-or-remove-tenant-allow-block-list)
      - [Add Room Mailbox](#add-room-mailbox)
      - [Add Shared Mailbox](#add-shared-mailbox)
      - [Hide Mailboxes (Scheduled)](#hide-mailboxes-(scheduled))
      - [Set Booking Config](#set-booking-config)
  - [Phone](#org-phone)
      - [Add Or Remove Auto Attendant Authorized Users](#add-or-remove-auto-attendant-authorized-users)
      - [Add Or Remove Call Queue Agents](#add-or-remove-call-queue-agents)
      - [Add Or Remove Call Queue Authorized Users](#add-or-remove-call-queue-authorized-users)
      - [Get Teams Phone Number Assignment](#get-teams-phone-number-assignment)
  - [Security](#org-security)
      - [Add Defender Indicator](#add-defender-indicator)
      - [Backup Conditional Access Policies](#backup-conditional-access-policies)
      - [Cleanup Inactive Guests (Scheduled)](#cleanup-inactive-guests-(scheduled))
      - [Find SMS Auth Phone Number](#find-sms-auth-phone-number)
      - [List Admin Users](#list-admin-users)
      - [List Expiring Role Assignments](#list-expiring-role-assignments)
      - [List Inactive Devices](#list-inactive-devices)
      - [List Inactive Users](#list-inactive-users)
      - [List Information Protection Labels](#list-information-protection-labels)
      - [List Pim Rolegroups Without Owners (Scheduled)](#list-pim-rolegroups-without-owners-(scheduled))
      - [List Users By MFA Methods Count](#list-users-by-mfa-methods-count)
      - [List Vulnerable App Regs](#list-vulnerable-app-regs)
      - [Monitor Pending EPM Requests (Scheduled)](#monitor-pending-epm-requests-(scheduled))
      - [Notify Changed CA Policies](#notify-changed-ca-policies)
      - [Notify Users About Expiring Passwords (Scheduled)](#notify-users-about-expiring-passwords-(scheduled))
      - [Report Access Package Assignments (Scheduled)](#report-access-package-assignments-(scheduled))
      - [Report CA Excluded Users (Scheduled)](#report-ca-excluded-users-(scheduled))
      - [Report EPM Elevation Requests (Scheduled)](#report-epm-elevation-requests-(scheduled))
      - [Sync MFA Secure Users To Group (Scheduled)](#sync-mfa-secure-users-to-group-(scheduled))
- [User](#user)
  - [AVD](#user-avd)
      - [User Signout](#user-signout)
  - [Collab](#user-collab)
      - [Pre Provision OneDrive](#pre-provision-onedrive)
  - [General](#user-general)
      - [Assign Groups By Template](#assign-groups-by-template)
      - [Assign Or Unassign License](#assign-or-unassign-license)
      - [Assign Windows365](#assign-windows365)
      - [Check Intune Enrollment Readiness](#check-intune-enrollment-readiness)
      - [List Group Memberships](#list-group-memberships)
      - [List Group Ownerships](#list-group-ownerships)
      - [List Manager](#list-manager)
      - [Offboard User Permanently](#offboard-user-permanently)
      - [Offboard User Temporarily](#offboard-user-temporarily)
      - [Reprovision Windows365](#reprovision-windows365)
      - [Resize Windows365](#resize-windows365)
      - [Unassign Windows365](#unassign-windows365)
  - [Mail](#user-mail)
      - [Add Or Remove Email Address](#add-or-remove-email-address)
      - [Add Or Remove Shared Mailbox Access](#add-or-remove-shared-mailbox-access)
      - [Assign Owa Mailbox Policy](#assign-owa-mailbox-policy)
      - [Convert To Shared Mailbox](#convert-to-shared-mailbox)
      - [Delegate Full Access](#delegate-full-access)
      - [Delegate Send As](#delegate-send-as)
      - [Delegate Send On Behalf](#delegate-send-on-behalf)
      - [Hide Or Unhide In Addressbook](#hide-or-unhide-in-addressbook)
      - [List Mailbox Permissions](#list-mailbox-permissions)
      - [List Room Mailbox Configuration](#list-room-mailbox-configuration)
      - [Manage Archive Mailbox](#manage-archive-mailbox)
      - [Remove Mailbox](#remove-mailbox)
      - [Set Out Of Office](#set-out-of-office)
      - [Set Room Mailbox Configuration](#set-room-mailbox-configuration)
  - [Phone](#user-phone)
      - [Disable Teams Phone](#disable-teams-phone)
      - [Get Teams User Info](#get-teams-user-info)
      - [Grant Teams User Policies](#grant-teams-user-policies)
      - [Set Teams Permanent Call Forwarding](#set-teams-permanent-call-forwarding)
      - [Set Teams Phone](#set-teams-phone)
  - [Privileged](#user-privileged)
      - [Create Temporary Access Pass](#create-temporary-access-pass)
  - [Security](#user-security)
      - [Confirm Or Dismiss Risky User](#confirm-or-dismiss-risky-user)
      - [Create Temporary Access Pass](#create-temporary-access-pass)
      - [Enable Or Disable Password Expiration](#enable-or-disable-password-expiration)
      - [List MFA Methods](#list-mfa-methods)
      - [List Signin Events](#list-signin-events)
      - [Reset MFA](#reset-mfa)
      - [Reset Password](#reset-password)
      - [Revoke Or Restore Access](#revoke-or-restore-access)
      - [Set Or Remove Mobile Phone MFA](#set-or-remove-mobile-phone-mfa)
  - [Userinfo](#user-userinfo)
      - [Rename User](#rename-user)
      - [Set Photo](#set-photo)
      - [Update User](#update-user)

<a name='device'></a>

# Device
<a name='device-avd'></a>

## AVD
<a name='device-avd-restart-host'></a>

### Restart Host
#### Restart this AVD session host and return it to service

#### Description

Restarts this Azure Virtual Desktop session host. Signed-in users are disconnected. Drain mode is switched on first so no new sessions land on the host. A stopped host is started instead of rebooted. Once the host runs again, drain mode is switched off.

#### Where to find

Device \ AVD \ Restart Host


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-avd-toggle-drain-mode'></a>

### Toggle Drain Mode
#### Enable or disable drain mode on this AVD session host

#### Description

Switches drain mode for this Azure Virtual Desktop session host, whichever host pool of the tenant it belongs to. With drain mode on, the host accepts no new sessions, for example before maintenance; existing sessions stay connected. With drain mode off, the host takes new sessions again.

#### Where to find

Device \ AVD \ Toggle Drain Mode


[Back to Table of Content](#table-of-contents)

 
 

<a name='device'></a>

# Device
<a name='device-general'></a>

## General
<a name='device-general-assign-groups-by-template'></a>

### Assign Groups By Template
#### Add this device to a predefined set of groups

#### Description

Adds this device to one or more Entra ID groups. The groups come from a template that an administrator defines in the runbook customization, so the person running it picks a template instead of individual groups.

#### Where to find

Device \ General \ Assign Groups By Template


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-change-grouptag'></a>

### Change GroupTag
#### Assign a new Autopilot group tag to this device

#### Description

Sets a new Windows Autopilot group tag on this device. The group tag decides which Autopilot profile and, through dynamic groups, which policies and apps the device gets, so changing it prepares the device for a different deployment. Nothing else on the device is changed.

#### Where to find

Device \ General \ Change GroupTag


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-check-device-compliance'></a>

### Check Device Compliance
#### Check the Intune compliance status of this device

#### Description

Shows whether this device is compliant in Intune. The simple view lists the overall state and the names of the non-compliant policies; the detailed view also shows which settings fail and why. Nothing is changed on the device. The report can be sent by email.

#### Where to find

Device \ General \ Check Device Compliance

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-check-updatable-assets'></a>

### Check Updatable Assets
#### Check whether this device is enrolled in Windows Update for Business

#### Description

Shows whether this device is registered as an updatable asset in the Windows Update for Business deployment service. Nothing is changed on the device.

#### Where to find

Device \ General \ Check Updatable Assets


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-enroll-updatable-assets'></a>

### Enroll Updatable Assets
#### Enroll this device in Windows Update for Business

#### Description

Registers this device as an updatable asset in Windows Update for Business for the chosen update category, so Intune can manage driver, feature or quality updates for it. All enrolls it in driver, feature and quality updates.

#### Where to find

Device \ General \ Enroll Updatable Assets


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-outphase-device'></a>

### Outphase Device
#### Wipe this Windows device and clean up Intune, Autopilot and Entra ID

#### Description

Takes this Windows device out of service. You choose whether the device is wiped or only deleted from Intune, and whether it leaves the Autopilot database. Its Entra ID object can be deleted, disabled or kept. Optionally the device is tagged in Microsoft Defender for Endpoint so rules that use the tag can exclude it from automated remediation. A wipe removes all user and enrollment data from the device and cannot be undone.

#### Where to find

Device \ General \ Outphase Device

## Microsoft Defender for Endpoint exclusion tag

Microsoft Defender for Endpoint has a native **Exclusion state** (shown in the Device Inventory filter as *Excluded* / *Not Excluded*). This state can only be set through the Defender portal — there is **no API** to set a device's native exclusion state programmatically.

Because the native exclusion state cannot be automated, this runbook instead applies a custom device tag (default `ExcludeFromRemediation`) when *Exclude device from Defender for Endpoint* is enabled. The device is looked up by its Entra ID device ID and tagged via `POST /api/machines/{id}/tags`, providing a marker that can be used to filter and target excluded devices.

### One-time setup: make the tag filterable

The portal's **Tags** filter unfortunately only lists tags that were created through the portal. A tag set purely via the API is attached to the device and visible on the device page, but it does **not** appear in the Tags filter on its own.

To make the exclusion tag visible and usable for filtering in the [Defender Device Inventory](https://security.microsoft.com/machines), one client must be tagged manually once through the portal (select a device > **Manage tags** > "Create new tag", using the exact same tag value). After this one-time step the tag becomes a known, filterable tag, and this runbook can apply it to devices at scale.

> **Note:** This tag is only a label — it does not set the device's native Exclusion state and has no remediation effect on its own. It takes effect only if a Defender device group or automation rule is explicitly configured to match this tag value. Such rules match the tag value directly, independently of the portal **Tags** filter, so the one-time manual step only affects whether the tag is selectable for filtering in the portal UI.

See [Create and manage device tags](https://learn.microsoft.com/defender-endpoint/machine-tags#create-tags) for details.

## Wipe status

Intune only queues a wipe: the device runs it at its next contact with Intune, and Intune shows the result in the device's action status (pending, done or failed). The runbook reports the wipe as sent as soon as Intune accepts it. When the Entra ID device is deleted or disabled in the same run, that happens before the wipe has run, so a wipe that fails on the device, for example because its recovery environment is missing, is only visible in Intune. Check the action status of outphased devices that have not reset.



[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-remove-primary-user'></a>

### Remove Primary User
#### Remove the primary user from this device

#### Description

Clears the primary user of this device in Intune. The device then has no assigned user, which is useful for shared devices or before handing the device to someone else. The user account itself is not changed.

#### Where to find

Device \ General \ Remove Primary User


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-rename-device'></a>

### Rename Device
#### Rename this device in Intune and Autopilot

#### Description

Gives this device a new name in Intune and in its Windows Autopilot record. Before anything is changed, the name is checked against the Windows computer name rules. It may have up to 15 letters, digits and hyphens, must start and end with a letter or digit, and cannot be digits only.

#### Where to find

Device \ General \ Rename Device


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-set-primary-user'></a>

### Set Primary User
#### Set a new primary user on this device

#### Description

Assigns the chosen user as the new primary user of this device in Intune and replaces the current one. The output shows the previous and the new assignment.

#### Where to find

Device \ General \ Set Primary User


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-sync-device'></a>

### Sync Device
#### Trigger an Intune sync on this device

#### Description

Asks this device to check in with Intune, so pending policies, apps and configuration are applied without waiting for the next regular check-in. The device name, operating system, primary user and last check-in are shown first. If this device is offline, it syncs when it comes back online. The device must be enrolled in Intune.

#### Where to find

Device \ General \ Sync Device

## How it works

The runbook looks up this device in Intune by its Entra ID device ID, shows its current state and sends the same sync request as **Sync** in the Intune admin center. Intune wakes the device through the push service of its platform; the device then checks in, applies pending policies, apps and configuration and reports its state back. An offline device receives the request when it comes back online. The last check-in time in Intune changes only after the check-in has completed.

If an earlier enrollment left more than one Intune record with the same Entra ID device ID, the sync request goes to the record that checked in last and the run shows a warning. Remove the stale records in the Intune admin center.

## Sync without the RealmJoin app permission

The **Sync** button in the [device details](https://docs.realmjoin.com/ugd-management/user-list/device-details) of the RealmJoin Portal asks Intune through the RealmJoin app, which then needs the Intune permission for remote actions on devices. This runbook sends the request with the managed identity of the Automation account instead. Use it when the RealmJoin app does not hold that permission but help desk staff should still be able to sync a device. Who may start the runbook is controlled by the runbook permissions in RealmJoin.



[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-unenroll-updatable-assets'></a>

### Unenroll Updatable Assets
#### Unenroll this device from Windows Update for Business

#### Description

Removes this device from Windows Update for Business for the chosen update category. Choosing all removes the device as an updatable asset altogether, so Intune no longer manages driver, feature or quality updates for it through the deployment service.

#### Where to find

Device \ General \ Unenroll Updatable Assets


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-wipe-device'></a>

### Wipe Device
#### Wipe this Windows or macOS device and clean up its records

#### Description

Wipes this Windows or macOS device. Optionally it also cleans up what is left of it: the Intune record, the Autopilot registration and the Entra ID object can be deleted or disabled. For Windows you can choose a protected wipe and a longer compliance grace period after re-enrollment, for macOS a recovery code and how the OS is erased. A wipe removes all data on the device and cannot be undone. The wipe can be skipped when Defender for Endpoint rates the device as medium or high risk.

#### Where to find

Device \ General \ Wipe Device

## Only wipe if the device is not at risk

When *Only wipe if device is not at risk* (`skipWipeIfAtRisk`) is enabled, the runbook checks the device's risk score in Microsoft Defender for Endpoint before any device object is touched. The lookup uses the Entra device ID and is the same query the **Check Defender Status** runbook performs. The check is off by default and only runs when a wipe is requested; it is skipped when *Do not wipe device* is selected.

Possible outcomes:

- **No elevated risk** (risk score `None`, `Informational` or `Low`): the wipe and the selected clean-up actions run as usual.
- **Risk score `Medium` or `High`**: the runbook stops with a warning before the wipe, the exclusion-group membership, the Entra changes and the Intune/Autopilot deletions. A device with an elevated risk score may be involved in a security incident, and wiping it could destroy forensic data (e.g. logs). Align with your security team first; to wipe the device anyway, run the runbook with the option disabled.
- **Device not found in Defender for Endpoint**: the risk score cannot be determined. The runbook notes this and proceeds with the wipe, so devices that are not onboarded to Defender are not blocked.
- **Defender query fails**: the runbook stops without wiping, so a temporary API problem never bypasses the protection.

### Enable the check by default

To enforce the check for every wipe, preset the parameter and hide it, so it cannot be switched off from the portal.

The json configuration for this is as follows:

```json
"rjgit-device_general_wipe-device": {
    "parameters": {
        "skipWipeIfAtRisk": {
            "Default": true,
            "Hide": true
        }
    }
}
```

## Add the device to a compliance exclusion group

When *Add device to compliance exclusion group* (`addToExclusionGroup`) is enabled, the wiped Windows device is added to a compliance exclusion group. Devices in that group receive a longer compliance grace period after they are re-enrolled via Autopilot (this mirrors the **Check Device Onboarding Exclusion** runbook).

By default the group is identified by its **display name** (`exclusionGroupName`). Because display names are not guaranteed to be unique, you can instead pin the group by its **Object ID** (`exclusionGroupId`). When an Object ID is provided, it **always overrides** the display name, so name conflicts can never lead to the wrong group being used. `exclusionGroupId` is hidden by default and is meant to be set via runbook customization.

The group is resolved and validated in an upfront preflight check. If the configured group does not exist, the runbook aborts **before** any wipe/delete/disable action, so no half-applied state is left behind. Adding to the group is skipped for non-Windows devices and when the device is deleted from EntraID (`removeAADDevice`).

### Pin the group by Object ID (recommended)

Preset the group's Object ID and enable the switch, keeping the fields hidden. This avoids any ambiguity from duplicate display names.

The json configuration for this is as follows:

```json
"rjgit-device_general_wipe-device": {
    "parameters": {
        "addToExclusionGroup": {
            "Default": true
        },
        "exclusionGroupId": {
            "Default": "00000000-0000-0000-0000-000000000000",
            "Hide": true
        },
        "exclusionGroupName": {
            "Hide": true
        }
    }
}
```

Replace `00000000-0000-0000-0000-000000000000` with the Object ID of your group (EntraID > Groups > *your group* > **Object Id**).

### Pin the group by display name

If you prefer to work with the display name (and it is unique in your tenant), preset `exclusionGroupName` and leave `exclusionGroupId` empty so the name is used.

The json configuration for this is as follows:

```json
"rjgit-device_general_wipe-device": {
    "parameters": {
        "addToExclusionGroup": {
            "Default": true
        },
        "exclusionGroupName": {
            "Default": "cfg - Intune - Windows - Compliance for unenrolled Autopilot devices (devices)",
            "Hide": true
        }
    }
}
```

## macOS wipe options

macOS devices are wiped through Intune's erase action. Two options only apply to them:

- **Recovery code (macOS)** (`macOsRecoveryCode`): older Macs need a six-digit recovery code to accept the wipe; newer devices ignore it. The parameter is hidden in the portal and can be preset via runbook customization.
- **Obliteration behavior (macOS)** (`macOsObliterationBehavior`): decides what happens when *Erase All Content and Settings* (EACS) is not possible. `default` erases the user data and falls back to erasing the whole OS, `doNotObliterate` never erases the OS, `obliterateWithWarning` warns and then erases the OS, `always` erases the OS in any case.

Windows-only options (*protected wipe*, *Autopilot database*, *compliance exclusion group*) are ignored for macOS devices.

## Wipe status

Intune only queues a wipe: the device runs it at its next contact with Intune, and Intune shows the result in the device's action status (pending, done or failed). The runbook reports the wipe as sent as soon as Intune accepts it. When the Entra ID device is deleted or disabled in the same run, that happens before the wipe has run, so a wipe that fails on the device, for example because its recovery environment is missing, is only visible in Intune. Check the action status of wiped devices that have not reset.



[Back to Table of Content](#table-of-contents)

 
 

<a name='device-general-wipe-managed-app-data'></a>

### Wipe Managed App Data
#### Remove company app data from this MAM-managed device

#### Description

Removes company data from apps protected by app protection policies on this device, without wiping the whole device. This is the app selective wipe known from the Intune portal, typically used for lost or stolen devices that are managed by app protection only and not enrolled in Intune. The data is removed the next time each protected app checks in, so the wipe is not instant. Pending requests can be monitored and cancelled in the Intune portal.

#### Where to find

Device \ General \ Wipe Managed App Data

## Device matching

MAM app registrations belong to a user, not to a device object. The runbook therefore resolves the
users registered on the device and matches their app registrations against the device's EntraID
device id (`azureADDeviceId`). Registrations without an EntraID device id are matched by the
device's display name as fallback; the runbook output indicates when this fallback was used.

## Wipe behavior

- The company app data is removed the next time each protected app checks in on the device; the
  wipe is not instantaneous.
- Pending wipe requests can be monitored and cancelled in the Intune portal under
  *Apps > App selective wipe*.
- Only app data protected by app protection policies (MAM) is affected. The device object itself
  is not touched: it remains in EntraID (and in Intune/Autopilot, if it is additionally
  MDM-enrolled). To disable or remove the device there as well, run the **Outphase Device**
  runbook (Device \ General) afterwards; for a full wipe of MDM-enrolled devices use
  **Wipe Device**.



[Back to Table of Content](#table-of-contents)

 
 

<a name='device'></a>

# Device
<a name='device-security'></a>

## Security
<a name='device-security-check-defender-status'></a>

### Check Defender Status
#### Check this device in Entra ID and Defender for Endpoint

#### Description

Looks up this device in Entra ID and in Microsoft Defender for Endpoint. It shows whether the device exists in each, its onboarding and health state in Defender, and its Defender risk score. A medium or high risk score is flagged. Nothing is changed.

#### Where to find

Device \ Security \ Check Defender Status


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-security-enable-or-disable-device'></a>

### Enable Or Disable Device
#### Enable or disable this device in Entra ID

#### Description

Disables or re-enables the Entra ID object of this device. A disabled device can no longer be used to sign in, which blocks a lost or compromised device; enabling it again lifts the block. Nothing on the device itself is changed.

#### Where to find

Device \ Security \ Enable Or Disable Device


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-security-enable-or-disable-lost-mode'></a>

### Enable Or Disable Lost Mode
#### Enable or disable Lost Mode on this supervised iOS or iPadOS device

#### Description

Locks this supervised iPhone or iPad with Apple Lost Mode, showing a message and callback number on the lock screen, or lifts Lost Mode once the device is back. Optionally the device is asked for its position after it is locked. Only supervised iOS and iPadOS devices are accepted. The command reaches the device with its next check-in; if it is offline, it is locked as soon as it connects again.

#### Where to find

Device \ Security \ Enable Or Disable Lost Mode

## Prerequisites

Lost Mode is an Apple feature for **supervised** iOS and iPadOS devices. A device is supervised when it was enrolled through Apple Business Manager or Apple School Manager (Automated Device Enrollment) or prepared with Apple Configurator. Devices enrolled by the user themselves, personal devices and devices managed by app protection only are not supervised and cannot be locked this way.

Before anything is changed, the runbook checks that the device is enrolled in Intune, runs iOS or iPadOS and is reported as supervised. If one of these checks fails, the run stops with a message that names the reason instead of the raw Intune error.

## What the finder sees

While Lost Mode is active the device is locked and shows the lock screen message, the callback phone number and the footer. The phone number can be called from the lock screen without unlocking the device. Nothing else on the device is usable. The texts are visible to anyone who holds the device, so they should name a contact but no internal details.

At least one of the message and the phone number has to be filled in. A device locked without either gives the finder no way to return it, so the runbook refuses that combination.

Enabling Lost Mode again on a device that is already locked updates the lock screen texts.

## Lifting Lost Mode

Choose *Disable Lost Mode* once the device is back. The device unlocks with its usual passcode after the command has arrived. The request is sent even when Intune already reports Lost Mode as disabled, because the reported state can lag behind the device. If Intune then rejects it because Lost Mode is not active, the run ends without a change.

## Locating the device

With *Locate the device after locking?* set to yes, the runbook asks the device for its position right after Lost Mode was requested. The device answers with its next check-in. The runbook waits for about a minute and shows latitude, longitude, the horizontal accuracy in meters and a map link when the position arrives in time. A device that is offline reports its position later; it is then shown in the Intune admin center on the device's page under **Hardware** and in the device action results.

The location request needs the optional permission listed for the *Locate device* feature. Without it Lost Mode is still enabled and the runbook only warns that the position could not be requested.

## Delays and offline devices

Lost Mode and the location request are device actions that Intune queues. A device that is online receives them within seconds; a device that is switched off or has no network receives them as soon as it connects again. The **Current Lost Mode state** shown at the start of the run and the state in the Intune admin center can lag behind by a few minutes.

## Preset the lock screen texts

To give the helpdesk a tenant-wide default, preset the message and the footer in the runbook customization. The phone number is best left to the person running the runbook, unless one central number is used.

```json
"rjgit-device_security_enable-or-disable-lost-mode": {
    "parameters": {
        "Message": {
            "Default": "This device belongs to Contoso and has been reported lost. Please call the number below to return it."
        },
        "Footer": {
            "Default": "Thank you for your help."
        }
    }
}
```

To always request the position after locking, add `"LocateDevice": { "Default": true, "Hide": true }` to the same block.

## Related runbooks

- **Enable Or Disable Device** (Device/Security) blocks sign-ins with the device in Entra ID. For a lost or stolen device, run it in addition to Lost Mode so tokens on the device cannot be used any more.
- **Reset Mobile Device Pin** (Device/Security) resets the passcode of a corporate iOS device.
- **Wipe Managed App Data** (Device/General) removes company data from devices that are managed by app protection only and cannot be locked with Lost Mode.
- **Wipe Device** (Device/General) is the last resort when the device is not expected to come back.

## Android

Intune also offers a lost mode for Android Enterprise devices that are corporate-owned and fully managed or dedicated. This runbook does not cover Android; the operating system check stops the run for Android devices. Support can be added later without changing the parameters.



[Back to Table of Content](#table-of-contents)

 
 

<a name='device-security-isolate-or-release-device'></a>

### Isolate Or Release Device
#### Isolate this device from the network or release it

#### Description

Isolates this device in Microsoft Defender for Endpoint so that, with full isolation, it can only talk to the Defender service. That limits lateral movement and data theft during an incident. It can also release a previously isolated device. Give a short reason; it is recorded with the action in Defender.

#### Where to find

Device \ Security \ Isolate Or Release Device


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-security-reset-mobile-device-pin'></a>

### Reset Mobile Device Pin
#### Reset the passcode of this mobile device

#### Description

Triggers an Intune passcode reset for this mobile device. Intune supports this only for certain corporate-owned device types and rejects it for personal or unsupported devices. Optionally the reset is skipped when Microsoft Defender for Endpoint rates the device as medium or high risk.

#### Where to find

Device \ Security \ Reset Mobile Device Pin

## Only reset the passcode if the device is not at risk

When *Only reset passcode if device is not at risk* (`skipIfAtRisk`) is enabled, the runbook checks the device's risk score in Microsoft Defender for Endpoint before the Intune device is looked up and the reset is triggered. The lookup uses the Entra device ID and is the same query the **Check Defender Status** runbook performs. The check is off by default.

Possible outcomes:

- **No elevated risk** (risk score `None`, `Informational` or `Low`): the passcode is reset as usual.
- **Risk score `Medium` or `High`**: the runbook stops with a warning before anything is changed. A device with an elevated risk score may be involved in a security incident; resetting its passcode could grant access to the device or interfere with the investigation. Align with your security team first; to reset the passcode anyway, run the runbook with the option disabled.
- **Device not found in Defender for Endpoint**: the risk score cannot be determined. The runbook notes this and proceeds with the reset. Mobile devices only appear in Defender for Endpoint when the Defender app is deployed and onboarded on them, so devices without Defender are not blocked by the check.
- **Device found, but without a risk score** (e.g. freshly onboarded): the runbook notes this and proceeds as well.
- **Defender query fails**: the runbook stops without resetting the passcode, so a temporary API problem never bypasses the protection.

### Enable the check by default

To enforce the check for every request, preset the parameter and hide it, so it cannot be switched off from the portal.

The json configuration for this is as follows:

```json
"rjgit-device_security_reset-mobile-device-pin": {
    "parameters": {
        "skipIfAtRisk": {
            "Default": true,
            "Hide": true
        }
    }
}
```



[Back to Table of Content](#table-of-contents)

 
 

<a name='device-security-restrict-or-release-code-execution'></a>

### Restrict Or Release Code Execution
#### Restrict this device to Microsoft-signed code or lift the restriction

#### Description

Restricts this device through Microsoft Defender for Endpoint so that only Microsoft-signed code can run, which blocks unsigned tools an attacker may have placed on it. It can also lift an existing restriction. Give a short reason; it is recorded with the action in Defender.

#### Where to find

Device \ Security \ Restrict Or Release Code Execution


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-security-show-bitlocker-recovery-key'></a>

### Show Bitlocker Recovery Key
#### Show the BitLocker recovery keys of this device

#### Description

Lists all BitLocker recovery keys backed up for this device, newest first, for disk recovery. Nothing is changed. Optionally the keys are withheld when Microsoft Defender for Endpoint rates the device as medium or high risk. That way the keys are not handed out before the security team has been involved, in case the device is under investigation.

#### Where to find

Device \ Security \ Show Bitlocker Recovery Key

## Only show keys if the device is not at risk

When *Only show keys if device is not at risk* (`skipIfAtRisk`) is enabled, the runbook checks the device's risk score in Microsoft Defender for Endpoint before any recovery key is retrieved. The lookup uses the Entra device ID and is the same query the **Check Defender Status** runbook performs. The check is off by default.

Possible outcomes:

- **No elevated risk** (risk score `None`, `Informational` or `Low`): the recovery keys are shown as usual.
- **Risk score `Medium` or `High`**: the runbook stops with a warning before any key is read. A device with an elevated risk score may be involved in a security incident, and disclosing its recovery key could expose the encrypted data to an attacker. Align with your security team first; to show the keys anyway, run the runbook with the option disabled.
- **Device not found in Defender for Endpoint**: the risk score cannot be determined. The runbook notes this and proceeds with the key retrieval, so devices that are not onboarded to Defender are not blocked.
- **Device found, but without a risk score** (e.g. freshly onboarded): the runbook notes this and proceeds as well.
- **Defender query fails**: the runbook stops without showing any key, so a temporary API problem never bypasses the protection.

### Enable the check by default

To enforce the check for every request, preset the parameter and hide it, so it cannot be switched off from the portal.

The json configuration for this is as follows:

```json
"rjgit-device_security_show-bitlocker-recovery-key": {
    "parameters": {
        "skipIfAtRisk": {
            "Default": true,
            "Hide": true
        }
    }
}
```



[Back to Table of Content](#table-of-contents)

 
 

<a name='device-security-show-filevault-recovery-key'></a>

### Show Filevault Recovery Key
#### Show the FileVault recovery key of this Mac

#### Description

Shows the FileVault recovery key that Intune has stored for this macOS device. Use it to unlock the Mac when the user has forgotten the password or the device is locked. Nothing is changed.

#### Where to find

Device \ Security \ Show Filevault Recovery Key


[Back to Table of Content](#table-of-contents)

 
 

<a name='device-security-show-laps-password'></a>

### Show Laps Password
#### Show the local admin password of this device

#### Description

Shows the most recent Windows LAPS password of the local administrator account that is backed up for this device. Use it for break-glass troubleshooting and rotate the password afterwards. Looking it up changes nothing on the device.

#### Where to find

Device \ Security \ Show Laps Password


[Back to Table of Content](#table-of-contents)

 
 

<a name='group'></a>

# Group
<a name='group-devices'></a>

## Devices
<a name='group-devices-check-updatable-assets'></a>

### Check Updatable Assets
#### Check Windows Update for Business enrollment of this group's devices

#### Description

Checks every device in this group for registration as an updatable asset in Windows Update for Business. The result is written to Output Data as a summary line, then one table with a row per device. Each row shows the enrollment state for the feature, quality and driver update categories and any error Windows Update returns. Nothing is changed on the devices or in the group.

#### Where to find

Group \ Devices \ Check Updatable Assets


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-devices-unenroll-updatable-assets-(scheduled)'></a>

### Unenroll Updatable Assets (Scheduled)
#### Unenroll this group's devices from Windows Update for Business

#### Description

Removes every device in this group from Windows Update for Business, either for one update category or by deleting the updatable asset registration entirely. Optionally the devices owned by the group's user members are included. Use it to offboard devices from Windows Update for Business reporting or to reset their enrollment.

#### Where to find

Group \ Devices \ Unenroll Updatable Assets_Scheduled


[Back to Table of Content](#table-of-contents)

 
 

<a name='group'></a>

# Group
<a name='group-general'></a>

## General
<a name='group-general-add-or-remove-multiple-users'></a>

### Add Or Remove Multiple Users
#### Add several users to this group or remove them in one run

#### Description

Adds all selected users as members of this group or removes them. Works for security groups and Microsoft 365 groups in Entra ID as well as for distribution groups and mail-enabled security groups in Exchange Online. Users who are already in the desired state stay as they are. If a single user cannot be changed, the others are still processed and the run ends as failed with the reasons.

#### Where to find

Group \ General \ Add Or Remove Multiple Users


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-general-add-or-remove-nested-group'></a>

### Add Or Remove Nested Group
#### Add a nested group to this group or remove it

#### Description

Adds another group as a member of this group, or removes that nesting again. Works for Microsoft Entra ID groups as well as Exchange Online distribution and mail-enabled security groups.

#### Where to find

Group \ General \ Add Or Remove Nested Group


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-general-add-or-remove-owner'></a>

### Add Or Remove Owner
#### Add an owner to this group or remove one

#### Description

Makes a user an owner of this group or removes an existing owner. For Microsoft 365 groups a new owner is also made a member.

#### Where to find

Group \ General \ Add Or Remove Owner


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-general-add-or-remove-user'></a>

### Add Or Remove User
#### Add a user to this group or remove one

#### Description

Adds a user as a member of this group or removes an existing member. Works for Microsoft Entra ID groups as well as Exchange Online distribution and mail-enabled security groups.

#### Where to find

Group \ General \ Add Or Remove User


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-general-change-visibility'></a>

### Change Visibility
#### Make this group public or private

#### Description

Switches this Microsoft 365 group between public and private. Public groups can be found and joined by anyone in the organization, private groups only by their members. Membership, owners and email addresses stay as they are.

#### Where to find

Group \ General \ Change Visibility


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-general-list-all-members'></a>

### List All Members
#### List all members of this group, nested groups included

#### Description

Lists every member of this Entra ID group, both direct members and those who belong through nested groups. The result is a CSV-formatted list with the user principal name, whether the membership is direct, and the group path. A path like "Primary, Secondary" means the user is in Primary through the nested group Secondary.

#### Where to find

Group \ General \ List All Members


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-general-list-owners'></a>

### List Owners
#### List the owners of this group

#### Description

Shows the owners of this group as a table. Nothing is changed.

#### Where to find

Group \ General \ List Owners


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-general-list-user-devices'></a>

### List User Devices
#### List the devices registered to this group's members

#### Description

Lists the devices registered to the users in this group. Optionally the found devices are added to a device group of your choice. Devices are only added to that group, never removed.

#### Where to find

Group \ General \ List User Devices


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-general-remove-group'></a>

### Remove Group
#### Delete this group and its Microsoft 365 resources

#### Description

Deletes this group. For a Microsoft 365 group this also removes the Teams team and the SharePoint site that belong to it, including their content. The group and its content can be restored from the deleted groups for 30 days, after that they are gone.

#### Where to find

Group \ General \ Remove Group


[Back to Table of Content](#table-of-contents)

 
 

<a name='group-general-rename-group'></a>

### Rename Group
#### Rename this group or change its description

#### Description

Updates the display name, the mail nickname and the description of this group. Fill in only the fields you want to change; empty fields are left as they are. The group's email addresses do not change.

#### Where to find

Group \ General \ Rename Group


[Back to Table of Content](#table-of-contents)

 
 

<a name='group'></a>

# Group
<a name='group-mail'></a>

## Mail
<a name='group-mail-enable-or-disable-external-mail'></a>

### Enable Or Disable External Mail
#### Allow or block external senders for this Microsoft 365 group

#### Description

Controls whether people outside the organization can send email to this Microsoft 365 group. The current setting can also be shown without changing it.

#### Where to find

Group \ Mail \ Enable Or Disable External Mail

## Implementation notes

The setting is changed through Exchange Online (`RequireSenderAuthenticationEnabled`), not through Microsoft Graph. Writing the corresponding `allowExternalSenders` property of the group via Microsoft Graph is a documented known issue (as of 2021-06-28), see [Setting the allowExternalSenders property](https://docs.microsoft.com/en-us/graph/known-issues#setting-the-allowexternalsenders-property).



[Back to Table of Content](#table-of-contents)

 
 

<a name='group-mail-show-or-hide-in-address-book'></a>

### Show Or Hide In Address Book
#### Show or hide this group in the address book

#### Description

Shows this Microsoft 365 or distribution group in the address lists or hides it from them. A hidden group still receives email at its address; it just does not appear in the address book. Query only shows the current state without changing anything.

#### Where to find

Group \ Mail \ Show Or Hide In Address Book


[Back to Table of Content](#table-of-contents)

 
 

<a name='group'></a>

# Group
<a name='group-teams'></a>

## Teams
<a name='group-teams-archive-team'></a>

### Archive Team
#### Archive the team of this group

#### Description

Archives the Microsoft Teams team that belongs to this Microsoft 365 group. Members can still read the team's content, but nobody can post in its channels until the team is unarchived; files in the SharePoint site stay editable. Use it to retire an inactive team without losing its content. The group must be provisioned as a team.

#### Where to find

Group \ Teams \ Archive Team


[Back to Table of Content](#table-of-contents)

 
 

<a name='org'></a>

# Org
<a name='org-agent-identity'></a>

## Agent Identity
<a name='org-agent-identity-add-or-remove-sponsor-owner'></a>

### Add Or Remove Sponsor Owner
#### Add or remove sponsors or owners on agent identities and blueprints

#### Description

Revalidates the typed target and every directory object, enforces owner and sponsor object-type restrictions, checks sponsor-group eligibility, and changes the selected relationship through the current v1.0 typed cast endpoint.

#### Where to find

Org \ Agent Identity \ Add Or Remove Sponsor Owner

## Usage guidance

Changes sponsor or owner relationships on an Agent Identity or blueprint.

## How it works

Select the target kind, relationship, action, and directory object IDs. The target is revalidated through its v1.0 typed cast. Owners may be users or service principals but never groups. Sponsors may be users or eligible groups; group eligibility is checked before a relationship is changed. Removing the final sponsor is refused.

Already-applied additions and already-absent removals return `NoChange`.

## Access requirements

- `AgentIdentity.ReadWrite.All`
- `AgentIdentityBlueprint.Read.All`
- `Application.ReadWrite.All`
- `Directory.Read.All`

Microsoft Graph currently documents `Application.ReadWrite.All` for Agent Identity Blueprint sponsor and owner relationship writes. The narrower blueprint permission is used for typed blueprint reads. `AgentIdentity.CreateAsManager` is listed by Learn only as a scoped alternative for first-party manager applications and isn't requested.

Microsoft Learn documents that an Agent Identity or Blueprint may have up to 100 sponsors, of which no more than 5 may be groups; the runbook relies on Graph to enforce these limits and surfaces the resulting error.

## RealmJoin output and operator guidance

- The **Output Data** tab receives raw objects in named tables, with full identifiers and exportable columns; console formatting is not used for report data.
- Reports include a structured summary even when no detail rows match. Unknown, partial, and blocked states are not evidence of a clean assessment.
- Parameter information tooltips describe expected inputs and safety requirements. Context and centrally configured settings stay hidden; supported choices use dropdowns.
- Action runbooks retain their runtime validation and confirmation checks. Selecting an action in the portal does not bypass those checks.
- Output Data applies to new live jobs, not previously completed or archived jobs. Existing console output and email/file delivery remain available.

See [RealmJoin Output Data](https://docs.realmjoin.com/dev-reference/runbook-output-data) and [runbook customization](https://docs.realmjoin.com/automation/runbooks/runbook-customization).


## Additional operational guidance

Owners can't be groups. Sponsors can be users or eligible groups; group sponsors must be Microsoft 365 or dynamic groups and can't be role-assignable. Removal never removes the final sponsor.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-agent-identity-create-blueprint'></a>

### Create Blueprint
#### Create an Entra agent identity blueprint and its principal

#### Description

Creates an agent identity blueprint through the v1.0 typed application endpoint, waits for directory propagation, and creates the associated blueprint principal through the typed service principal endpoint. Sponsors are mandatory. Optional owners, manager applications, tags, and description are validated and added when supplied.

#### Where to find

Org \ Agent Identity \ Create Blueprint

## Usage guidance

Principal creation POSTs are not replayed after ambiguous server or transport failures. If the
blueprint application was created before principal creation failed, its IDs are reported and the
application is retained. Inspect and reconcile that partial result before starting another creation run.

Creates a Microsoft Entra Agent ID blueprint and its required blueprint principal in the current Microsoft Learn sequence.

## How it works

The runbook validates mandatory user or eligible-group sponsors, optional user/service-principal owners, and optional manager applications supplied by application (client) ID. It posts the blueprint to `/applications/microsoft.graph.agentIdentityBlueprint`, then creates its principal at `/servicePrincipals/microsoft.graph.agentIdentityBlueprintPrincipal`. Principal creation uses bounded exponential retry because the application can take time to propagate.

`description`, `tags`, and the `managerApplications` GUID collection are sent only when supplied. Groups can't be owners. Sponsor groups must be Microsoft 365 or dynamic groups and can't be role assignable. Microsoft Learn documents a maximum of 100 sponsors per blueprint, of which no more than 5 may be groups; Graph enforces these limits.

## Output and safety

Output contains both object IDs, the blueprint app ID, and relationship counts. If principal creation exhausts retries, the error clearly reports a partially created blueprint; rerun only after checking whether the principal now exists.

## Access requirements

- `AgentIdentityBlueprint.Create`
- `AgentIdentityBlueprint.ReadWrite.All`
- `AgentIdentityBlueprintPrincipal.Create`
- `Directory.Read.All`

The specific blueprint permissions are used instead of `Application.ReadWrite.All`. Manager application values are validated as GUIDs, while the typed blueprint API authoritatively enforces the Microsoft first-party application restriction.

## RealmJoin output and operator guidance

- The **Output Data** tab receives raw objects in named tables, with full identifiers and exportable columns; console formatting is not used for report data.
- Reports include a structured summary even when no detail rows match. Unknown, partial, and blocked states are not evidence of a clean assessment.
- Parameter information tooltips describe expected inputs and safety requirements. Context and centrally configured settings stay hidden; supported choices use dropdowns.
- Action runbooks retain their runtime validation and confirmation checks. Selecting an action in the portal does not bypass those checks.
- Output Data applies to new live jobs, not previously completed or archived jobs. Existing console output and email/file delivery remain available.

See [RealmJoin Output Data](https://docs.realmjoin.com/dev-reference/runbook-output-data) and [runbook customization](https://docs.realmjoin.com/automation/runbooks/runbook-customization).


## Additional operational guidance

Uses the current v1.0 typed Agent ID creation sequence: blueprint first, then blueprint principal. A partial result is reported if principal creation still fails after bounded retries.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-agent-identity-create-identity'></a>

### Create Identity
#### Create an Entra agent identity from a blueprint

#### Description

Validates the selected blueprint, its principal, mandatory sponsors and optional owners. Creates an agent identity through the typed v1.0 endpoint, retrying only throttling and recognized propagation failures.

#### Where to find

Org \ Agent Identity \ Create Identity

## Usage guidance

Creation POSTs are not idempotent. Throttling and recognized propagation failures can be retried,
but an ambiguous server or transport error stops without replaying the POST. Inspect the blueprint's
identities before trying again; the first request may already have created an identity.

Creates an Agent Identity from a selected existing blueprint.

## How it works

Supply the blueprint application ID, mandatory sponsors, and optional owners, display name, and tags. The runbook verifies the typed blueprint and its required blueprint principal, enforces current sponsor-group restrictions (Microsoft 365 or dynamic groups only, not role assignable; Learn documents at most 100 sponsors with no more than 5 groups, enforced by Graph), then posts to `/servicePrincipals/microsoft.graph.agentIdentity`. When `DisplayName` is omitted, the runbook explicitly uses the validated blueprint display name because the create API requires a display name. Bounded retry handles directory eventual consistency.

Credentials are never added to the identity; they belong on the blueprint.

## Output

Returns the new identity object ID, app ID, display name, blueprint app ID, and sponsor/owner counts.

## Access requirements

- `AgentIdentity.Create.All`
- `AgentIdentityBlueprint.Read.All`
- `AgentIdentityBlueprintPrincipal.Read.All`
- `Directory.Read.All`

## RealmJoin output and operator guidance

- The **Output Data** tab receives raw objects in named tables, with full identifiers and exportable columns; console formatting is not used for report data.
- Reports include a structured summary even when no detail rows match. Unknown, partial, and blocked states are not evidence of a clean assessment.
- Parameter information tooltips describe expected inputs and safety requirements. Context and centrally configured settings stay hidden; supported choices use dropdowns.
- Action runbooks retain their runtime validation and confirmation checks. Selecting an action in the portal does not bypass those checks.
- Output Data applies to new live jobs, not previously completed or archived jobs. Existing console output and email/file delivery remain available.

See [RealmJoin Output Data](https://docs.realmjoin.com/dev-reference/runbook-output-data) and [runbook customization](https://docs.realmjoin.com/automation/runbooks/runbook-customization).


## Additional operational guidance

The blueprint principal must already exist. Credentials belong on the blueprint, never on an agent identity.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-agent-identity-report-ca-targets-(scheduled)'></a>

### Report CA Targets (Scheduled)
#### Report Conditional Access targeting of Entra agent identities

#### Description

Compares agent identity and blueprint principal service-principal object IDs with Conditional Access
clientApplications includeServicePrincipals and excludeServicePrincipals. This assesses autonomous,
app-only workload-identity targeting. OBO access is governed through the signed-in user and cannot be
inferred as agent coverage from this report.

#### Where to find

Org \ Agent Identity \ Report CA Targets_Scheduled

## Usage guidance

Reports Conditional Access target selectors for agent and blueprint principals, not effective protection.

## Output

Per-principal inclusion/exclusion, target kind, policy state, and unknown selectors. Enabled,
report-only and disabled policies remain distinct. A selector match does not prove that the policy
applies to a particular sign-in or that its grant controls enforce protection.

## API and safety notes

Uses the beta Conditional Access policy surface to read `includeAgentIdServicePrincipals`,
`excludeAgentIdServicePrincipals` and `agentIdServicePrincipalFilter`. Ordinary
`includeServicePrincipals` / `excludeServicePrincipals` selectors are reported separately as
`WorkloadIdentity`, not silently treated as agent-specific coverage.

Explicit exclusions take precedence. Filters and unrecognized symbolic selectors produce **Unknown**;
they are not evaluated locally. Other conditions, grant controls and OBO coverage are not inferred.
See the [Graph client application conditions](https://learn.microsoft.com/graph/api/resources/conditionalaccessclientapplications?view=graph-rest-beta).

Unknown lookup or revalidation states are reported and fail closed. Microsoft Graph pagination is followed, and HTTP 429/5xx responses are retried with backoff.

## Email delivery

Email is optional. Set `EmailTo` to enable it. The sender is read from `RJReport.EmailSender` and the runbook uses `Send-RjRbReportEmail`.

## Access requirements

### Required Graph access

- `AgentIdentity.Read.All`
- `AgentIdentityBlueprintPrincipal.Read.All`
- `Policy.Read.All`
- `Mail.Send (optional)`

`Mail.Send` is optional and is needed only for email delivery.

## Parameter behavior

### IncludeDisabledPolicies

Include disabled policy targeting as informational, non-enforced coverage.

### EmailTo

Optional comma- or semicolon-separated report recipients.

### EmailFrom

Hidden sender setting sourced from `RJReport.EmailSender`.


## RealmJoin output and operator guidance

- The **Output Data** tab receives raw objects in named tables, with full identifiers and exportable columns; console formatting is not used for report data.
- Reports include a structured summary even when no detail rows match. Unknown, partial, and blocked states are not evidence of a clean assessment.
- Parameter information tooltips describe expected inputs and safety requirements. Context and centrally configured settings stay hidden; supported choices use dropdowns.
- Action runbooks retain their runtime validation and confirmation checks. Selecting an action in the portal does not bypass those checks.
- Output Data applies to new live jobs, not previously completed or archived jobs. Existing console output and email/file delivery remain available.

See [RealmJoin Output Data](https://docs.realmjoin.com/dev-reference/runbook-output-data) and [runbook customization](https://docs.realmjoin.com/automation/runbooks/runbook-customization).

## Email branding

Report emails use the optional RJReport.Branding settings for header/footer images, footer links and colors. Configure RJReport.EmailSender and grant Mail.Send before enabling email delivery. See the [report settings](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-agent-identity-report-inventory-(scheduled)'></a>

### Report Inventory (Scheduled)
#### Inventory Entra agent identities, blueprints and agent users

#### Description

Inventories v1.0 agent identities, blueprints, blueprint principals, and agent users. For every
agent identity it records enablement, Microsoft disablement, sponsors, owners, creation, tags,
manager applications, custom security attributes, and blueprint population. Relationship failures
remain Unknown. It warns when app-only creation approaches the documented 250 identities per
blueprint constraint; it does not describe this as a tenant-wide quota.

#### Where to find

Org \ Agent Identity \ Report Inventory_Scheduled

## Usage guidance

Reports a complete Microsoft Entra Agent ID inventory and posture view.

## Output

The summary includes the UTC collection start and counts for each object type in both job output
and email. All returned objects are included, including disposable test objects still present at
collection time. Counts describe an inventory snapshot, not health or completed test coverage.

A structured row per agent identity and related Agent ID object, including relationship state and per-blueprint counts.

## API and safety notes

Core resources and sponsor/owner relationships use Microsoft Graph v1.0. The 250 constraint applies to agent identities created for a blueprint by an app-only caller; it is not a general tenant quota.

Unknown lookup or revalidation states are reported and fail closed. Microsoft Graph pagination is followed, and HTTP 429/5xx responses are retried with backoff.

## Email delivery

Email is optional. Set `EmailTo` to enable it. The sender is read from `RJReport.EmailSender` and the runbook uses `Send-RjRbReportEmail`.

## Access requirements

### Required Graph access

- `AgentIdentity.Read.All`
- `AgentIdentity.ReadWrite.All` (Learn exposes no read-only application permission for the Agent Identity `sponsors` relationship)
- `AgentIdentityBlueprint.Read.All`
- `AgentIdentityBlueprintPrincipal.Read.All`
- `User.Read.All`
- `CustomSecAttributeAssignment.Read.All (optional)`
- `Mail.Send (optional)`

`Mail.Send` is optional and is needed only for email delivery.

## Parameter behavior

### IncludeCustomSecurityAttributes

Request custom security attributes. Their permission is optional.

### BlueprintQuotaWarningPercent

Warn at this percentage of the documented app-only 250-agent-identities-per-blueprint constraint.

### EmailTo

Optional comma- or semicolon-separated report recipients.

### EmailFrom

Hidden sender setting sourced from `RJReport.EmailSender`.


## RealmJoin output and operator guidance

- The **Output Data** tab receives raw objects in named tables, with full identifiers and exportable columns; console formatting is not used for report data.
- Reports include a structured summary even when no detail rows match. Unknown, partial, and blocked states are not evidence of a clean assessment.
- Parameter information tooltips describe expected inputs and safety requirements. Context and centrally configured settings stay hidden; supported choices use dropdowns.
- Action runbooks retain their runtime validation and confirmation checks. Selecting an action in the portal does not bypass those checks.
- Output Data applies to new live jobs, not previously completed or archived jobs. Existing console output and email/file delivery remain available.

See [RealmJoin Output Data](https://docs.realmjoin.com/dev-reference/runbook-output-data) and [runbook customization](https://docs.realmjoin.com/automation/runbooks/runbook-customization).

## Email branding

Report emails use the optional RJReport.Branding settings for header/footer images, footer links and colors. Configure RJReport.EmailSender and grant Mail.Send before enabling email delivery. See the [report settings](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-agent-identity-report-signins-(scheduled)'></a>

### Report Signins (Scheduled)
#### Report retained Entra agent identity sign-in events

#### Description

Uses the documented Microsoft Graph beta auditLogs/signIns query for service-principal events whose
agent/agentType is agenticAppInstance. Applies an explicit UTC time window, follows pagination, summarizes
success, failure, resources, and identities, and optionally emails the result.

#### Where to find

Org \ Agent Identity \ Report Signins_Scheduled

## Usage guidance

Reports autonomous Agent ID sign-ins over a bounded UTC window.

## Output

Per-event status plus summary counts by success/failure, identity, and target resource.

The same assessment summary appears in job output and email. `NoRetainedEvents` is not proof of
inactivity or absence of risk: check the time window, retention, licensing, and ingestion delay.
Missing event status is `Unknown`, not success. `Truncated` explicitly identifies an exceeded
`MaxEvents` cap; its counts describe only the retained subset.

## API and safety notes

Microsoft Learn documents agent sign-in filtering on the beta /auditLogs/signIns endpoint. The query explicitly requests servicePrincipal events and filters agent/agentType to agenticAppInstance.

Unknown lookup or revalidation states are reported and fail closed. Microsoft Graph pagination is followed, and HTTP 429/5xx responses are retried with backoff.

## Email delivery

Email is optional. Set `EmailTo` to enable it. The sender is read from `RJReport.EmailSender` and the runbook uses `Send-RjRbReportEmail`.

## Access requirements

### Required Graph access

- `AuditLog.Read.All`
- `Mail.Send (optional)`

`Mail.Send` is optional and is needed only for email delivery.

## Parameter behavior

### MaxEvents

Bounds report size. The report explicitly states when this cap truncates results.

### LookbackHours

UTC time window, from now minus this value through now.

### EmailTo

Optional comma- or semicolon-separated report recipients.

### EmailFrom

Hidden sender setting sourced from `RJReport.EmailSender`.


## RealmJoin output and operator guidance

- The **Output Data** tab receives raw objects in named tables, with full identifiers and exportable columns; console formatting is not used for report data.
- Reports include a structured summary even when no detail rows match. Unknown, partial, and blocked states are not evidence of a clean assessment.
- Parameter information tooltips describe expected inputs and safety requirements. Context and centrally configured settings stay hidden; supported choices use dropdowns.
- Action runbooks retain their runtime validation and confirmation checks. Selecting an action in the portal does not bypass those checks.
- Output Data applies to new live jobs, not previously completed or archived jobs. Existing console output and email/file delivery remain available.

See [RealmJoin Output Data](https://docs.realmjoin.com/dev-reference/runbook-output-data) and [runbook customization](https://docs.realmjoin.com/automation/runbooks/runbook-customization).

## Email branding

Report emails use the optional RJReport.Branding settings for header/footer images, footer links and colors. Configure RJReport.EmailSender and grant Mail.Send before enabling email delivery. See the [report settings](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-agent-identity-report-sponsors-(scheduled)'></a>

### Report Sponsors (Scheduled)
#### Report missing, disabled or guest sponsors of agent identities

#### Description

Checks v1.0 sponsors for agent identities and blueprints. It reports missing sponsors and sponsors
that are disabled, soft-deleted, or guest users. A lookup failure is Unknown and is never relabeled
as missing. This runbook does not assign fallback sponsors; that remediation belongs to an interactive
runbook.

#### Where to find

Org \ Agent Identity \ Report Sponsors_Scheduled

## Usage guidance

Reports missing, disabled, deleted, guest, and unknown sponsor states.

## Output

Actionable sponsor findings and unknown lookup counts are reported separately. Unknown lookups
make the assessment partial; they are not healthy sponsors. Findings on existing tenant objects
remain visible and are not remediated automatically by this report.

One row per sponsor relationship, or a missing/unknown row per target.

## API and safety notes

Uses v1.0 typed sponsor relationships. Lookup failures are Unknown. Fallback sponsor assignment is intentionally out of scope; use the interactive sponsor/owner runbook.

Unknown lookup or revalidation states are reported and fail closed. Microsoft Graph pagination is followed, and HTTP 429/5xx responses are retried with backoff.

## Email delivery

Email is optional. Set `EmailTo` to enable it. The sender is read from `RJReport.EmailSender` and the runbook uses `Send-RjRbReportEmail`.

## Access requirements

### Required Graph access

- `AgentIdentity.Read.All`
- `AgentIdentity.ReadWrite.All` (Learn exposes no read-only application permission for the Agent Identity `sponsors` relationship)
- `AgentIdentityBlueprint.Read.All`
- `Application.Read.All` (blueprint sponsors)
- `User.Read.All`
- `Directory.Read.All`
- `Mail.Send (optional)`

`Mail.Send` is optional and is needed only for email delivery.

## Parameter behavior

### IncludeBlueprints

Include blueprint sponsors in addition to agent identity sponsors.

### EmailTo

Optional comma- or semicolon-separated report recipients.

### EmailFrom

Hidden sender setting sourced from `RJReport.EmailSender`.


## RealmJoin output and operator guidance

- The **Output Data** tab receives raw objects in named tables, with full identifiers and exportable columns; console formatting is not used for report data.
- Reports include a structured summary even when no detail rows match. Unknown, partial, and blocked states are not evidence of a clean assessment.
- Parameter information tooltips describe expected inputs and safety requirements. Context and centrally configured settings stay hidden; supported choices use dropdowns.
- Action runbooks retain their runtime validation and confirmation checks. Selecting an action in the portal does not bypass those checks.
- Output Data applies to new live jobs, not previously completed or archived jobs. Existing console output and email/file delivery remain available.

See [RealmJoin Output Data](https://docs.realmjoin.com/dev-reference/runbook-output-data) and [runbook customization](https://docs.realmjoin.com/automation/runbooks/runbook-customization).

## Email branding

Report emails use the optional RJReport.Branding settings for header/footer images, footer links and colors. Configure RJReport.EmailSender and grant Mail.Send before enabling email delivery. See the [report settings](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-agent-identity-transfer-sponsorships'></a>

### Transfer Sponsorships
#### Transfer direct agent identity and blueprint sponsorships

#### Description

Enumerates Agent Identities and blueprints with pagination, finds sponsorship references held by the source user, and reports them by default. Execute mode requires explicit confirmation, revalidates each typed object and both users, adds the target first, removes the source second, enforces a cap, and is idempotent.

#### Where to find

Org \ Agent Identity \ Transfer Sponsorships

## Usage guidance

Reports or transfers sponsorship references from one user to another across Agent Identities and blueprints.

## How it works

Report-only is the default. The runbook paginates both typed collections, discovers references held by the source user, and can be narrowed to selected target object IDs. Execute mode requires a second confirmation and is capped by `MaxChanges`.

Each change revalidates both users and the typed object. It adds the target before removing the source and re-reads the sponsor list to confirm the target is present before the source reference is deleted, so accountability overlaps. If the target is already assigned, only the source is removed. Completed or externally changed objects are handled idempotently.

Candidates are processed independently: a Graph rejection for one object (for example the documented limit of 100 sponsors and 5 groups per object) is reported as `Failed safely` for that object and the remaining transfers continue. Objects whose sponsor list could not be read are reported as `Unknown (sponsor lookup failed)` and are never changed.

## Access requirements

- `AgentIdentity.ReadWrite.All`
- `AgentIdentityBlueprint.Read.All`
- `Application.ReadWrite.All`
- `User.Read.All`

Microsoft Graph currently documents `Application.ReadWrite.All` for Agent Identity Blueprint sponsor relationship writes. The narrower blueprint permission is retained for typed blueprint reads.

## RealmJoin output and operator guidance

- The **Output Data** tab receives raw objects in named tables, with full identifiers and exportable columns; console formatting is not used for report data.
- Reports include a structured summary even when no detail rows match. Unknown, partial, and blocked states are not evidence of a clean assessment.
- Parameter information tooltips describe expected inputs and safety requirements. Context and centrally configured settings stay hidden; supported choices use dropdowns.
- Action runbooks retain their runtime validation and confirmation checks. Selecting an action in the portal does not bypass those checks.
- Output Data applies to new live jobs, not previously completed or archived jobs. Existing console output and email/file delivery remain available.

See [RealmJoin Output Data](https://docs.realmjoin.com/dev-reference/runbook-output-data) and [runbook customization](https://docs.realmjoin.com/automation/runbooks/runbook-customization).


## Additional operational guidance

The target sponsor is added before the source is removed. Already-complete transfers are reported as NoChange.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org'></a>

# Org
<a name='org-applications'></a>

## Applications
<a name='org-applications-add-application-registration'></a>

### Add Application Registration
#### Create an application registration in Entra ID

#### Description

Creates a new application registration in Entra ID. Optionally it also configures redirect URIs for web, SPA or public clients, SAML sign-in, visibility in My Apps, user assignment with an access group, and implicit grant. Duplicate names are refused and the inputs are checked before anything is created.

#### Where to find

Org \ Applications \ Add Application Registration


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-applications-add-gsa-application-registration'></a>

### Add GSA Application Registration
#### Create a Global Secure Access application with its access group

#### Description

Creates a Global Secure Access (GSA) application in Entra ID with its application segment (destination, ports, protocol) and connector group, plus a security group that controls who may use it. If the application already exists, only the segment, group and assignment are updated. Everything is validated before anything is created, and objects created in a failed run are removed again.

#### Where to find

Org \ Applications \ Add GSA Application Registration


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-applications-delete-application-registration'></a>

### Delete Application Registration
#### Delete an application registration and its service principal

#### Description

Deletes an application registration from Entra ID together with its service principal. Groups assigned to the application are listed and kept; on request, groups that are assigned to no other application and assign no licenses are deleted as well. Applications that still sign users in stop working immediately.

#### Where to find

Org \ Applications \ Delete Application Registration


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-applications-delete-gsa-application-registration'></a>

### Delete GSA Application Registration
#### Delete a Global Secure Access application and its access group

#### Description

Deletes a Global Secure Access application that was created with the Add GSA Application Registration runbook. Its service principal, application segments, connector group assignment and the access group that follows the naming scheme go with it. Before deleting anything it checks that the application really is a GSA or App Proxy application. Other groups assigned to the application are only listed, unless you choose to delete them too.

#### Where to find

Org \ Applications \ Delete GSA Application Registration


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-applications-export-enterprise-application-users'></a>

### Export Enterprise Application Users
#### Export the owners and users of all enterprise applications

#### Description

Lists all enterprise applications, or all service principals, with their owners and the users and groups assigned to them, for reviews and audits. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Applications \ Export Enterprise Application Users

## How owners and assignments are shown

Each row is one owner (`PrincipalRole` `Owner`) or one assignment (`PrincipalRole` `Member`) of an application. An application without an owner gets one owner row with an empty `PrincipalId`.

- Owners can be users or service principals, told apart by `PrincipalType`. A user is shown with its user principal name, a service principal with its display name and its application ID in brackets.
- Assigned users are shown with their user principal name, assigned groups with their mail nickname and display name, assigned service principals with their object ID.
- When a lookup fails, for example because of a missing permission, `PrincipalId` shows `(lookup failed)`, after the object ID where it is known, and the run writes a warning. Such a row does not mean that the application has no owner or assignment.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-applications-list-inactive-applications-(scheduled)'></a>

### List Inactive Applications (Scheduled)
#### List unused or ownerless applications, optionally critical ones only

#### Description

Lists applications that nobody has signed in to for a given number of days, or that have no enabled user as owner. The check can be limited to own, third-party or Microsoft apps and to apps holding critical API permissions or Entra ID roles. Nothing is changed. Usage data needs a Microsoft Entra ID P1 or P2 license. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Applications \ List Inactive Applications_Scheduled

## How it works

The runbook evaluates the service principals (enterprise applications) of the tenant, because they hold the granted permissions and the sign-in activity of an application. Managed identities are not included. An app registration of this tenant that has no service principal here cannot sign in or hold granted permissions in this tenant and is not listed.

Every application gets an origin:

- **Own** - registered in this tenant
- **Microsoft** - registered in one of Microsoft's own tenants, or `P2P Server`, which Entra ID creates in every tenant for the device registration and manages itself
- **Third-party** - registered in any other organization

The filters are applied in the order of the dialog and combined, so an application is only listed when it passes all of them:

1. **Applications to check** - own apps only, own and third-party apps, or all apps including Microsoft
2. **Permissions and roles** - optionally only applications that hold at least one critical API permission or Entra ID role
3. **Owner filter** - *Ignore owner* lists inactive applications, *Only apps without owner* lists own applications without an owner whatever their usage, *Inactive or without owner* lists inactive applications and own applications without an owner
4. **Days without sign-in** - applications without a sign-in for at least this many days, including applications that were never used; `0` turns the usage check off. The field is hidden with *Only apps without owner*, which does not check the usage

The runbook only reads data. It does not change or remove any application.

### Critical permissions and roles

With **Only apps with critical permissions or roles**, two lists decide which applications are checked:

- **Critical API permissions** - granted application permissions (app roles). A name without an API refers to Microsoft Graph, for example `RoleManagement.ReadWrite.Directory`. For other APIs write the API name, a slash and the permission, for example `Office 365 Exchange Online/full_access_as_app`. Delegated permissions are not checked.
- **Critical Entra ID roles** - Entra ID roles assigned directly to the application for the whole tenant, by display name or template ID. Assignments scoped to a single application or an administrative unit do not count.

Separate the entries with commas. Enter `none` to skip one kind of check; an empty field falls back to the default list. Entries that do not exist in the tenant are skipped and named in the run output and in the summary table.

The default lists cover the permissions and roles that let an application take over the tenant:

- API permissions (Microsoft Graph): `Application.ReadWrite.All`, `AppRoleAssignment.ReadWrite.All`, `Directory.ReadWrite.All`, `Domain.ReadWrite.All`, `Policy.ReadWrite.PermissionGrant`, `PrivilegedAccess.ReadWrite.AzureADGroup`, `PrivilegedAssignmentSchedule.ReadWrite.AzureADGroup`, `PrivilegedEligibilitySchedule.ReadWrite.AzureADGroup`, `RoleAssignmentSchedule.ReadWrite.Directory`, `RoleEligibilitySchedule.ReadWrite.Directory`, `RoleManagement.ReadWrite.Directory`, `UserAuthenticationMethod.ReadWrite.All`
- Entra ID roles: Global Administrator, Privileged Role Administrator, Privileged Authentication Administrator, Application Administrator, Cloud Application Administrator, Hybrid Identity Administrator

To use different lists in a tenant, set the tenant settings `CriticalAppAccess.ApiPermissions` and `CriticalAppAccess.EntraRoles` in the runbook customization, as a comma separated text or as a JSON array. They then prefill the fields in the dialog and can still be changed per run or schedule:

```json
{
    "Settings": {
        "CriticalAppAccess": {
            "ApiPermissions": "RoleManagement.ReadWrite.Directory, AppRoleAssignment.ReadWrite.All, Application.ReadWrite.All",
            "EntraRoles": [ "Global Administrator", "Privileged Role Administrator" ]
        }
    }
}
```

To change the lists for this runbook only, put the same `Settings` block into the runbook's own entry under `Runbooks`, keyed `rjgit-org_applications_list-inactive-applications_scheduled`; it takes precedence over the global `Settings`. See the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization) for where to add these blocks.

A schedule keeps the lists that were in the dialog when it was saved. After changing the settings, open and save existing schedules again to use the new lists. Schedules saved without a tenant setting and without a change in the fields use the default lists of the current runbook version.

### Owners

Owners are checked for own applications only:

- An own application counts the owners of its app registration and of its enterprise application. Only enabled users count.
- Disabled users and applications (service principals) set as owner do not count. The report still names them, marked with `(disabled)` or `(app)`.
- Deleted users are no longer returned as owners and therefore do not count either.
- Third-party and Microsoft applications show the owner state `Not checked`. They get no owner in your tenant when they are consented, and the owners of their app registration belong to the publisher's tenant, so almost all of them would count as without owner. The owner filter never lists them; they appear only through their usage.

When the owners of an application cannot be read, the application shows the owner state `Unknown` and is never treated as an application without owner. The run output and the summary table name the number of such applications.

### Usage data

The last sign-in comes from the Microsoft Entra **service principal sign-in activity** report. It keeps the last activity per application - delegated and app-only, as client and as resource - independent of the retention period of the sign-in logs, so a threshold of 180 days is as reliable as one of 7 days. The report needs a **Microsoft Entra ID P1 or P2** license. Without it the runbook stops, unless **Days without sign-in** is `0` or the owner filter is *Only apps without owner*; it then lists the applications by the other filters and shows no usage data.

## Scheduling

Typical schedules:

- **Monthly review of critical applications** - *Only apps with critical permissions or roles*, 90 days, *Inactive or without owner*
- **Overview of all critical applications** - *Only apps with critical permissions or roles*, 0 days, *Ignore owner*: every critical application with its last sign-in and its owners
- **Own applications without an owner** - *Own apps only*, *Only apps without owner*
- **General clean-up list** - *Any permissions*, 90 days, *Ignore owner*

Azure Automation links a schedule only once to the same runbook. For a second run with the same frequency, for example a second monthly run with other filters, create another schedule in the RealmJoin portal first (Runbook Logs, tab **Schedules**).

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal: a summary table plus one table per result list (*Inactive applications*, *No sign-in recorded*, *Active without owner*, *Own apps without owner* with *Only apps without owner*, or *Applications* when the usage check is off), each of which can also be exported to Excel. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

When no application matches the filters, no file is created. If email delivery is selected, the email is still sent, without attachments, and states that no application matches.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as **Report delivery**; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Notes and limitations

- The runbook replaces **List Inactive Enterprise Applications**. Schedules, customizations and runbook permissions of that runbook do not carry over; create them again for this runbook.
- Owners are read only for the own applications the other filters leave in the report, in Graph batch requests, so large tenants with many applications are handled without one request per application. With *Inactive or without owner* every application in scope is checked for owners, which takes longer in large tenants.
- Microsoft applications are recognized by the tenant they are registered in. A Microsoft application registered in another Microsoft tenant is shown as third-party.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-applications-list-inactive-enterprise-applications'></a>

### List Inactive Enterprise Applications
#### Deprecated - use List Inactive Applications (Scheduled) instead

#### Description

Replaced by List Inactive Applications (Scheduled), which also checks owners and critical permissions, and removed in a later release. Finds enterprise applications that nobody has signed in to for a given number of days, plus those that were never used. Nothing is changed. Needs a Microsoft Entra ID P1 or P2 license. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Applications \ List Inactive Enterprise Applications

## Replaced by List Inactive Applications (Scheduled)

This runbook is replaced by **List Inactive Applications (Scheduled)** and will be removed in a later release. The new runbook runs the same sign-in check and can also filter by own, third-party and Microsoft applications, by owners and by critical permissions or Entra ID roles. It can be scheduled without extra setup.

To move over:

- Create the schedules of this runbook again for the new runbook. With *All apps including Microsoft* and *Any permissions* it lists the same applications as this runbook, except managed identities.
- Move customizations from the `Runbooks` entry `rjgit-org_applications_list-inactive-enterprise-applications` to `rjgit-org_applications_list-inactive-applications_scheduled`.
- Grant the runbook permissions in the RealmJoin portal for the new runbook as well.

## How the sign-in data is determined

The runbook evaluates the Microsoft Entra **service principal sign-in activity** report
(`/beta/reports/servicePrincipalSignInActivities`). The report holds the date of the last sign-in per
service principal - across delegated and app-only flows, both as client and as resource - and is therefore
not limited to the retention period of the sign-in logs, which keep individual sign-in events for only
7 days (Microsoft Entra ID Free) or 30 days (Microsoft Entra ID P1/P2). A threshold of 90 days can
therefore be evaluated as reliably as one of 7 days.

Every enterprise application (service principal) of the tenant is assigned to exactly one of two lists:

- **Inactive applications** - the last sign-in is older than the configured number of days
- **Applications without any sign-in record** - the report contains no sign-in for the application

The report is part of *Usage & insights* in Microsoft Entra ID and needs a **Microsoft Entra ID P1 or P2** license; without it the runbook stops with an error.

The runbook only reads data. It does not modify the listed applications.

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal: a summary table plus one table per list (*Inactive applications*, *No sign-in recorded*), each of which can also be exported to Excel. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

When no application is inactive and every application has a recorded sign-in, no file is created. If email delivery is selected, the email is still sent, without attachments, and states that no inactive applications were found.

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as **Report delivery**; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-applications-report-application-registration'></a>

### Report Application Registration
#### Report all application registrations, including deleted ones

#### Description

Lists every application registration in Entra ID, optionally including registrations deleted within the last 30 days, for inventory, review and audit purposes. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Applications \ Report Application Registration

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal: a summary table, the *Active app registrations* and, when deleted registrations are included, the *Deleted app registrations*, each of which can also be exported to Excel. The report files contain all columns. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as **Report delivery**; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-applications-report-expiring-application-credentials-(scheduled)'></a>

### Report Expiring Application Credentials (Scheduled)
#### Report expiring secrets and certificates of apps, SAML included

#### Description

Lists the client secrets and certificates of app registrations and the active SAML signing certificates of enterprise applications with their expiry dates. The list can be limited to credentials that expire within a chosen number of days and to certain applications. The results also appear as tables in the Output Data tab of the run. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Applications \ Report Expiring Application Credentials_Scheduled

## Credential status

Every credential gets a status from the days left until it expires:

- **Expired** - the end date has passed (only listed when all credentials are listed)
- **Critical** - expires within 7 days
- **Warning** - expires within *Days before expiry* when only expiring credentials are listed, within 30 days when all credentials are listed
- **Valid** - expires later than that (only listed when all credentials are listed)

With *List only credentials about to expire*, already expired credentials are left out. *Days before expiry* is not used when all credentials are listed.

## SAML signing certificates

Enterprise applications with SAML single sign-on sign their tokens with a certificate that is stored on the enterprise application, not on an app registration. When it expires, users can no longer sign in to the application. The report lists these certificates with the credential type *SAML signing certificate*; *AppObjectId* is then the object ID of the enterprise application.

- Only the **active** certificate is listed. A certificate that was replaced but not deleted is left out. When no certificate of an application is marked as active, all of them are listed.
- Disabled enterprise applications are left out, because nobody can sign in to them.
- The application *P2P Server* is left out. Entra ID uses its certificate for Remote Desktop between joined devices, not for single sign-on.
- *Client secrets and certificates* and *Certificates only* include the SAML signing certificates. *SAML signing certificates only* lists nothing else.

Renew the certificate in the Entra admin center under **Enterprise applications** > application > **Single sign-on** > **SAML Certificates**. The application itself usually has to trust the new certificate before it is made active, so coordinate the change with the owner of the application.

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal: a summary table plus one table per status (*Expired credentials*, *Critical credentials*, *Warning credentials*, *Valid credentials*), each of which can also be exported to Excel. The report files contain all columns. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

When no credential matches the filters, no file is created. If email delivery is selected, the email is still sent, without attachments.

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as **Report delivery**; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-applications-update-application-registration'></a>

### Update Application Registration
#### Update redirect URIs, SAML and sign-in settings of an app registration

#### Description

Changes the configuration of an existing application registration in Entra ID: redirect URIs, SAML sign-in, visibility in My Apps, user assignment and implicit grant. Only settings that differ from the current ones are written. The application is selected by its client ID.

#### Where to find

Org \ Applications \ Update Application Registration


[Back to Table of Content](#table-of-contents)

 
 

<a name='org'></a>

# Org
<a name='org-collab'></a>

## Collab
<a name='org-collab-add-or-remove-sharepoint-sitecollection-app-permission'></a>

### Add Or Remove SharePoint SiteCollection App Permission
#### Grant or remove a Sites.Selected app permission on a site collection

#### Description

Grants an Entra ID app Read, Write, Manage or FullControl access to one SharePoint site collection, or removes it again. Apps with the Sites.Selected permission reach only the sites granted this way, with application and delegated access. An existing permission of the app is changed to the selected level, not added a second time. Removing deletes all permissions of the app on the site. The permissions are shown before and after the change.

#### Where to find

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



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-check-onedrive-status'></a>

### Check OneDrive Status
#### Check whether a user's OneDrive is active, locked or deleted

#### Description

Looks up the personal OneDrive site of a user and reports whether it is active or archived, whether it is locked, and whether it sits in the tenant recycle bin. Works for users whose account has already been deleted, as their OneDrive may still be in the recycle bin. Nothing is changed.

#### Where to find

Org \ Collab \ Check OneDrive Status

## Common use cases

- Check whether an active user's OneDrive is provisioned and, if so, whether it is locked or archived.
- Check whether a deleted user's OneDrive still exists in the tenant recycle bin, and when it is scheduled to be purged.

## Parameter behaviour

- `UserPrincipalName` accepts the UPN of an already deleted account, not only of active users. This is intentional: a user picker cannot select a deleted account, so the parameter is free text rather than a picker.
- For a deleted user, the recycle bin lookup matches on the deleted site's `SiteOwnerEmail`. A missing value or a prior UPN rename can cause a false "Not found" result.

The runbook is strictly read-only and makes no changes to the tenant.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-fix-sharepoint-user-id-mismatch'></a>

### Fix SharePoint User Id Mismatch
#### Find and remove SharePoint site user ID mismatches for selected users

#### Description

Finds stale entries of the selected users in the user information lists of SharePoint sites and OneDrives. Such entries remain when an account is deleted and recreated with the same user principal name, and they block access for the new account. Without dry run they are removed, so SharePoint adds the user again with the correct ID on the next access. Permissions and SharePoint group memberships are not restored; the report lists the groups. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Collab \ Fix SharePoint User Id Mismatch

## Why this runbook exists

SharePoint keeps an entry for every user in the user information list of each site collection and OneDrive the user has accessed. The entry stores the account's ID (PUID). When a user account is deleted and recreated with the same user principal name, the new account gets a new PUID, but the sites still hold the old one and access fails with a *site user ID mismatch*. See [Fix site user ID mismatch in SharePoint or OneDrive](https://learn.microsoft.com/en-us/troubleshoot/sharepoint/sharing-and-permissions/fix-site-user-id-mismatch).

For guests this can be prevented in advance with **Remove Inactive Guests From SharePoint**. This runbook fixes the mismatch after it has occurred, for members and guests.

## How it works

1. The current PUID of each selected user is read from the SharePoint user profile (property `SID`). Users without a profile are skipped and listed in the *Users* table.
2. Every site in scope is checked for an entry with the same login name but a different PUID.
3. Without dry run the stale entry is removed with `Remove-PnPUser`. If the entry is a site collection administrator, that role is removed first. SharePoint adds the user again with the correct PUID on the next access.

## What is not restored

- Permissions and SharePoint group memberships of a removed entry are **not** restored. The groups are listed in the *SharePointGroups* column of the report so they can be granted again. Permissions granted directly to the user (outside of a group) are not listed.
- Site collection administrator roles are not restored; the *IsSiteAdmin* column shows where the user was an administrator.

## Entries that are not removed

- The old OneDrive of the deleted account is owned by the same user principal name. The primary owner cannot be removed, so the entry is reported as *Skipped*. The recreated account gets a new OneDrive.
- On read-only sites the mismatch is reported but not removed.
- Sites with lock state *NoAccess*, archived sites and redirect sites are not scanned and are listed in the *Skipped sites* table. Sites whose users cannot be read for other reasons are reported as *ReadFailed*.

## Resource usage

- Every site in scope is visited once. Up to `BulkLoadThreshold` users (default 10) are looked up individually per site; above that, all users of a site are loaded once and matched against all selected users.
- In large tenants a run can take several hours. Azure Automation cloud jobs are limited to three hours; limit the scope (e.g. *OneDrives only*) or use a Hybrid Runbook Worker for tenants with many thousand sites.

## Recommended first run

1. Run with *Dry run* enabled (default) and a download link or email recipient.
2. Review the mismatches and note the SharePoint groups that have to be granted again.
3. Disable the dry run only after the list has been reviewed.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting. See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings, including the optional email branding.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-get-sharepoint-sitecollection-settings'></a>

### Get SharePoint SiteCollection Settings
#### List the settings of a SharePoint site collection

#### Description

Lists all settings of a SharePoint site collection or OneDrive, given by its URL, as returned by Get-PnPTenantSite. The settings are grouped into categories such as general, sharing, access and security, storage and versioning. Nothing is changed.

#### Where to find

Org \ Collab \ Get SharePoint SiteCollection Settings

## Common use cases

- Check the current settings of a single site collection or OneDrive, e.g. before changing them with *Set SharePoint SiteCollection Settings*.
- Find out why sharing, downloads or Copilot behave differently on one site (sharing level, link defaults, Conditional Access, search restrictions).
- Check the lock state, sensitivity label, storage quota and version policy of a site.

## Parameter behaviour

- `SiteUrl` must point at the root of a site collection or OneDrive (for example `https://contoso.sharepoint.com/sites/marketing`), not at a sub-site or library.
- Nothing is changed. The runbook only reads the site with Get-PnPTenantSite.

## Output

The settings are listed grouped by category: General, Sharing, Access and security, Storage and versioning, Pages and display. Settings that are not assigned to a category (e.g. new properties of a newer PnP.PowerShell version) are listed under *Other*, so no setting is left out.

- Setting names are the property names of Get-PnPTenantSite and match the parameters of Set-PnPTenantSite.
- Enum values are shown by name (e.g. `SharingCapability` = `Disabled`), lists are comma-separated and empty values are shown as *(empty)*.
- Storage values (`StorageQuota`, `StorageQuotaWarningLevel`, `StorageUsageCurrent`) are in MB.
- Properties that only exist to add or remove list entries with Set-PnPTenantSite (`...ToAdd`, `...ToRemove`) are not listed, as they are always empty.

The Output Data tab contains all listed settings as one table with the columns Category, Setting and Value.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-get-sharepoint-tenant-settings'></a>

### Get SharePoint Tenant Settings
#### List the SharePoint and OneDrive tenant settings

#### Description

Lists all SharePoint Online and OneDrive tenant settings as returned by Get-PnPTenant. The settings are grouped into categories such as general, sharing, access and security, information protection, storage and versioning, OneDrive and sync, Copilot and AI, and features and display. Nothing is changed.

#### Where to find

Org \ Collab \ Get SharePoint Tenant Settings

## Common use cases

- Check the current SharePoint and OneDrive tenant settings, e.g. during an assessment or before changing them in the SharePoint admin center.
- Find out why sharing, downloads, versioning or Copilot behave a certain way across all sites (tenant sharing level, link defaults, unmanaged device policy, version limits, Copilot search settings).
- Document the tenant configuration by exporting the Output Data table.

## Parameter behaviour

- The runbook has no parameters. All settings are always listed.
- Nothing is changed. The runbook only reads the tenant settings with Get-PnPTenant.

## Output

The settings are listed grouped by category: General, Sharing, Access and security, Information protection, Storage and versioning, OneDrive and sync, Copilot and AI, and Features and display. Settings that are not assigned to a category (e.g. new properties of a newer PnP.PowerShell version or internal flight flags) are listed under *Other*, so no setting is left out.

- Setting names are the property names of Get-PnPTenant and match the parameters of Set-PnPTenant.
- Enum values are shown by name (e.g. `SharingCapability` = `ExternalUserAndGuestSharing`), lists are comma-separated, nested objects (e.g. `DefaultContentCenterSite`) are shown as compact JSON and empty values are shown as *(empty)*.
- Storage quota values (`StorageQuota`, `OneDriveStorageQuota`, `BonusStorageQuotaMB`, `ArchivedFileStorageUsageMB`) are in MB.

The Output Data tab contains all listed settings as one table with the columns Category, Setting and Value.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-list-sharepoint-sitecollection-app-permission'></a>

### List SharePoint SiteCollection App Permission
#### List the apps with Sites.Selected access to a site collection

#### Description

Lists every Entra ID app that was granted access to one SharePoint site collection, as used by apps with the Sites.Selected permission. Each entry shows the display name stored with the permission, the App ID, the permission level and the permission ID. Nothing is changed.

#### Where to find

Org \ Collab \ List SharePoint SiteCollection App Permission

## Parameter behaviour

- `SiteUrl` must point at a site collection root (for example `https://contoso.sharepoint.com/sites/project`), not at a sub-site.
- Lists the permissions that were granted to apps with the permission `Sites.Selected` (application or delegated), for example with the runbook Add Or Remove SharePoint SiteCollection App Permission. Apps with tenant-wide permissions such as `Sites.Read.All` are not listed, because they have no entry on the site.
- The display name is the name stored with the permission when it was granted. It can differ from the app's name in Entra ID.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-list-sharepoint-sitecollection-permission'></a>

### List SharePoint SiteCollection Permission
#### List the administrators and members of a SharePoint site

#### Description

Shows who has access to a SharePoint Online site collection: the site collection administrators and the members of the Owners, Members and Visitors groups. Each entry shows its type, such as user, Entra ID group, security group or SharePoint group. Nothing is changed.

#### Where to find

Org \ Collab \ List SharePoint SiteCollection Permission

## Parameter behaviour

- `SiteUrl` must point at a site collection root (for example `https://contoso.sharepoint.com/sites/marketing`), not at a sub-site. A sub-site URL still returns results, but they describe the parent site collection; the runbook logs a warning when this happens.
- The Owners, Members and Visitors groups are resolved via the site's associated-group properties, not by matching localized group names, so the report is accurate regardless of the tenant language. Any of the three groups may be absent (common on Teams-connected sites) and is then reported as "not configured" instead of causing a failure.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-list-sharepoint-sitecollections'></a>

### List SharePoint SiteCollections
#### List all SharePoint site collections of the tenant

#### Description

Lists all SharePoint site collections of the tenant, as returned by Get-PnPTenantSite. Choose all sites, SharePoint sites only or OneDrives only. The run output shows the most important properties of every site, grouped into general, sharing, access and security, and storage. All properties of every site are offered as a CSV download link. Storage values are converted to GB. Owner email, sensitivity label and subsite count are only read when every site is read individually, which is optional because it takes much longer. Nothing is changed.

#### Where to find

Org \ Collab \ List SharePoint SiteCollections

## Common use cases

- Get an inventory of all SharePoint site collections and OneDrives of the tenant, or of only one of them.
- Find sites by template, owner, sharing level, sensitivity label, hub or Teams connection.
- Compare the storage use and quota of all sites, including files archived with Microsoft 365 Archive.

## Parameter behaviour

- `Scope` selects the sites to list: SharePoint sites and OneDrives (default), SharePoint sites only, or OneDrives only.
- When all sites are listed, Get-PnPTenantSite leaves `OwnerEmail`, `OwnerName`, `OwnerLoginName` and `SensitivityLabel` empty and returns `0` for `WebsCount`, also with `-Detailed`. Choose *Read every site individually* to fill them. This calls Get-PnPTenantSite once per site and takes much longer in large tenants. Sites that cannot be read individually keep the values of the overview and are listed in a separate table.
- Nothing is changed. The runbook only reads the sites with Get-PnPTenantSite.
- A download link requires the `RJReport.StorageAccount.*` tenant settings.

## Output

The run output shows the number of sites, the total storage used and the number of sites per template.

The Output Data tab shows the most important properties of every site in four tables, grouped like in *Get SharePoint SiteCollection Settings*: General, Sharing, Access and security, and Storage and versioning. Every table starts with Title and Url.

- `Owner` holds the user principal name for OneDrives and classic sites. For group-connected sites it is empty; `GroupId` names the Microsoft 365 group that owns the site.
- `OwnerEmail`, `WebsCount` and `SensitivityLabel` are only shown when every site is read individually. Otherwise they are empty and only part of the CSV file.

The download link points to a CSV file with all properties returned by Get-PnPTenantSite for every site. The columns are ordered by the same categories; properties without a category follow at the end, so no property is left out.

- All storage values are in GB: `StorageQuotaGB`, `StorageQuotaWarningLevelGB`, `StorageUsageCurrentGB` (converted from MB) and `ArchivedFileDiskUsedGB` (converted from bytes).
- Enum values are shown by name (e.g. `SharingCapability` = `Disabled`), lists are separated by semicolons.
- Properties that only exist to add or remove list entries with Set-PnPTenantSite (`...ToAdd`, `...ToRemove`) are not included, as they are always empty.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-remove-inactive-guests-from-sharepoint-(scheduled)'></a>

### Remove Inactive Guests From SharePoint (Scheduled)
#### Remove disabled inactive guests from SharePoint sites and OneDrives

#### Description

Removes disabled guests without a sign-in for the chosen number of days from the user information list of every SharePoint site collection and OneDrive. This prevents the site user ID mismatch when such a guest is invited again later. Members of the ignore groups and the guest accounts themselves are not changed, and locked, archived and redirect sites are skipped. A dry run lists the removals without changing anything. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Collab \ Remove Inactive Guests From SharePoint_Scheduled

## Why this runbook exists

SharePoint keeps an entry for every user in the user information list of each site collection and OneDrive. When a guest account is deleted in Entra ID and the same person is invited again later, the new account no longer matches the stored entry and access fails with a *site user ID mismatch*. Removing the guest from all sites before the account is deleted prevents this. See [Fix site user ID mismatch in SharePoint or OneDrive](https://learn.microsoft.com/en-us/troubleshoot/sharepoint/sharing-and-permissions/fix-site-user-id-mismatch).

The removal is equivalent to `Remove-SPOUser -Site <url> -LoginName <upn>` and is done with PnP PowerShell (`Remove-PnPUser`) for every site collection including OneDrives.

## Interaction with Cleanup Inactive Guests

- **Cleanup Inactive Guests** (Org/Security) disables inactive guests and later deletes them.
- This runbook processes guests that are **disabled** and have no sign-in for `RemoveAfterDays` days.
- The two runbooks do not exchange any state and nothing is written to the guest account. The order follows only from the configured days: keep `RemoveAfterDays` well below `DeleteAfterDays` of Cleanup Inactive Guests, so the guest is removed from SharePoint before the account is deleted.
- A disabled guest is processed in every run until Cleanup Inactive Guests deletes it. Sites from which it was already removed simply no longer list it.
- Use the same `IgnoreGroupIds` in both runbooks.

## Resource usage

- All guests are determined first via Microsoft Graph. When no guest needs to be removed, SharePoint is not contacted at all.
- Otherwise every site collection and OneDrive is visited exactly once. The user information list of each site is read once and matched against all guests together, so the run time depends on the number of sites, not on the number of guests.
- In large tenants a run can take several hours. Azure Automation cloud jobs are limited to three hours; use a Hybrid Runbook Worker for tenants with many thousand sites.
- A weekly schedule is usually sufficient.

## Skipped sites

- Sites with lock state *ReadOnly* or *NoAccess*, archived sites and redirect sites are skipped, because they are not writable. They are listed in the *Skipped sites* table and CSV.
- Sites whose users cannot be read for other reasons are reported as *ReadFailed* and should be checked manually.
- If the removal from a site fails, the next run tries again.

## Recommended first run

1. Run with *Dry run* enabled (default) and a download link or email recipient.
2. Review the CSV reports (guests, site removals, skipped sites).
3. Disable the dry run only after the list has been reviewed.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting. See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings, including the optional email branding.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-report-shared-channel-members-(scheduled)'></a>

### Report Shared Channel Members (Scheduled)
#### List shared channels of all teams with direct and indirect members

#### Description

Lists the shared channels hosted by the teams of the tenant with everyone who can open them. This includes owners, guests, people from other tenants and members of teams the channel is shared with. The report covers every team or selected teams, with the members in one table, in one table per channel or for channels given by name. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Collab \ Report Shared Channel Members_Scheduled

## How it works

The runbook lists every team of the tenant, or only the selected teams, and reads the shared channels each team hosts. The team list comes from the Teams service itself, so old teams whose group is not marked as a team are included as well. For every shared channel it reads the direct members, the complete member list including people who reach the channel through another team, and the teams the channel is shared with.

Every member row names the team and the channel, the member with email address, the role in the channel, how the person reaches the channel, the user type and the organization the account belongs to. The *Shared channels* table adds one row per channel with the number of members, owners, guests, external members and members who only come through a team, the teams the channel is shared with, whether it is archived and when it was created.

### Channels and table layout

- **All shared channels, one table** - every member of every shared channel in one table *Shared channel members*, with team and channel as columns.
- **All shared channels, one table per channel** - one table per shared channel in the Output Data tab and one worksheet per channel in the Excel workbook. The CSV file still holds all members in one file with team and channel as columns.
- **Shared channels by name, one table** - only the channels entered in *Shared channel names (comma-separated)*, for example `Project X, Partner Hub`. Each name is compared in full, upper and lower case do not matter. The members of all named channels appear in one table with team and channel as columns.

Names without a matching channel are listed in the console output, in the *Channel names not found* row of the summary and in the report email; the run continues with the channels it found. When none of the names matches, the run fails and lists the shared channels it found. A channel whose name contains a comma cannot be selected by name; use one of the other options for it.

### Limit to these teams

*Limit to these teams* is offered with every option and accepts several teams. Leave it empty to read all teams of the tenant. With teams selected, only the shared channels hosted by those teams are read and reported, for example all shared channels of two teams with one table per channel, or channels given by name searched only in those teams. Reading a few teams is also much faster than reading all teams.

A selected group that is not a team or cannot be read is listed in the *Teams not readable* table and skipped; the run fails only when none of the selected groups is a readable team.

### Direct and indirect members

A shared channel can be shared with teams, in the same tenant or in another one, and also with the team that hosts it. All members of such a team can open the channel without being added to it. The *SharedWithTeams* column lists these teams and marks the host team with *(host team)*. The *Membership* column shows the way a person reaches the channel:

- **Direct** - added to the channel itself.
- **Via team** - only through a team the channel is shared with; *ViaTeams* names that team.
- **Direct and via team** - both.

Channel owners are always direct members. People who only come through a team are listed with the role *Member* (or *Guest*), whatever role they hold in their own team.

### Guests and external members

- **Internal** - an account of the home tenant.
- **Guest** - a guest account in the home tenant (B2B collaboration). Teams does not let guests join shared channels, so this value only appears when Graph reports a member with the guest role.
- **External** - a person from another tenant who joined the channel directly or through a team of their organization (B2B direct connect). The *Organization* column shows the name of that organization; without the optional `CrossTenantInformation.ReadBasic.All` permission it shows the tenant ID.

### Table and worksheet names

With *All channels, one table each*, the channel name becomes the table and worksheet name. Excel allows at most 31 characters and none of `\ / ? * [ ] :`, so longer names are shortened and channels with the same name get a counter such as `Project (2)`. The *Table* column of the *Shared channels* table shows which table belongs to which team and channel.

### Gaps in the report

The runbook never shortens a list silently. Whatever it cannot read is named, and the run continues with the rest:

- **Team not readable** - a team whose channel list cannot be read, or whose list is cut off because a further page fails, is listed in the *Teams not readable* table with the reason. Selected groups that are not teams are listed there as well.
- **Members not readable** - a channel whose member lists cannot be read at all keeps its row in *Shared channels* with the reason in the *Note* column and is counted in *Channels not readable*.
- **Incomplete member list** - when the members who come through a team cannot be read, or the complete member list is cut off, the reason is in the *Note* column and the channel is counted in *Incomplete member lists*. Direct members are still listed.
- **No response** - a request that Graph does not answer is treated like a failed one.

When any of these counters is above zero, the job log shows a warning that the report is incomplete.

### Members of teams from other organizations

Graph returns the complete member list of a shared channel page by page, the members of teams from other organizations last. In some tenants it refuses those later pages (HTTP 400), so the people who reach a channel through a partner organization's team would be missing. In that case, and when the complete list cannot be read at all, the runbook reads the members of each affected shared team on its own and adds them as *Via team*. The *Note* column then says that the members were read per team; the channel is not counted as incomplete. Only when a shared team cannot be read this way either, the note names that team and the channel counts in *Incomplete member lists*.

### Runtime

Channels and members are read through Graph batch requests, twenty at a time: one request per team and three per shared channel. A tenant with several thousand teams still takes a while; the job log shows the progress. Use *Limit to these teams* to read only the teams you need.

## Report delivery

The results always appear as named tables in the Output Data tab of the run in the RealmJoin portal. Report files are only generated when the **Report delivery** option includes an email and/or a download link; *Output Data only* creates no report files. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Notes and limitations

- The report lists the shared channels hosted in this tenant. Shared channels that another organization hosts and shares with a team of this tenant are not listed, so people of this tenant who reach a channel of another organization do not appear.
- People who were invited to a shared channel but have not accepted yet are not members and do not appear; Graph does not list pending invitations.
- Deleted shared channels (restorable for 30 days) are not listed. Archiving a team removes the sharing with other teams, so the members who came through those teams no longer appear.
- *Limit to these teams* only offers groups that are marked as teams. An old team without this mark is still part of the report when the field is left empty.
- The report is read-only. Members of shared channels are changed in Teams or in the Teams admin center; the runbooks **Sync Channel Or Group Members (Scheduled)** and **Sync Shared Channel Owners (Scheduled)** cover the automated cases.
- For an overview of private and shared channels with their owners, use **Report Teams Channels (Scheduled)**.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-report-sharepoint-retention-storage-(scheduled)'></a>

### Report SharePoint Retention Storage (Scheduled)
#### Report retention storage of SharePoint sites and OneDrives

#### Description

Measures the hidden Preservation Hold library of SharePoint site collections and OneDrives and compares it with the total storage of each site. Retention policies, retention labels and holds keep deleted and edited content in this library, so it grows over time. One site can be analyzed ad hoc, or all sites, only SharePoint sites or only OneDrives on a schedule. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Collab \ Report SharePoint Retention Storage_Scheduled

## Why this runbook exists

When a Microsoft Purview retention policy, a retention label or an eDiscovery hold applies to a SharePoint site or OneDrive, SharePoint creates the hidden **Preservation Hold library** in that site. Every deleted file and the original version of every edited file is kept there until the retention period ends. The library counts towards the storage of the site and of the tenant, and in sites with a lot of activity it can grow to a considerable share of the total storage without anyone noticing. This runbook makes that storage visible.

## Common use cases

- Scheduled weekly or monthly analysis of how much tenant storage is used by retention.
- Ad hoc analysis of a single site collection or OneDrive, for example when a site runs out of quota.
- Finding the sites where retention uses the most storage before reviewing the retention policies that apply to them.

## Ad hoc and scheduled analysis

- **Ad hoc:** enter the URL of one site collection or OneDrive in `SiteUrl`. Only that site is analyzed; `Scope` is ignored.
- **Scheduled:** leave `SiteUrl` empty and choose the `Scope`: all sites, SharePoint sites only or OneDrives only. In large tenants where a full scan exceeds the runtime limit, schedule one run for SharePoint sites and one for OneDrives.

## Output

- **Summary** - the totals of all sites in scope (the title names the scope, for example "Summary - Tenant"): retention storage, total site storage, the share of retention in percent, the number of retained files and how many sites have a Preservation Hold library. With `Scope` set to all sites this is the retention storage of the whole tenant.
- **Retention storage by site type** - the same totals for SharePoint sites and OneDrives.
- **Top sites by retention storage** - the sites with the most retention storage (10 by default, see `TopSiteCount`), each compared with the total storage of the site.
- **Sites that could not be read** and **Skipped sites** - listed whenever they occur; their retention storage is missing from the totals.
- **Download link** - the complete data set with one row per site in scope as CSV (enabled by default). The link expires after the number of days configured in `RJReport.StorageAccount.LinkExpiryDays`.
- **Email** - optional; sent with the CSV attached when `EmailTo` is set.

## How the values are measured

- The retention storage of a site is the size of its Preservation Hold library as shown on the *Storage Metrics* page of the site, including all versions of the retained files.
- The total storage of a site is the storage usage reported by the SharePoint admin center. This value is updated by SharePoint with a delay of up to a day, while the size of the Preservation Hold library is current. Right after large deletions the share can therefore briefly look too high.
- Sites without a Preservation Hold library have never been under retention and report 0.
- Only the Preservation Hold library of the root site of each site collection is measured.

## Resource usage

- In scheduled mode, sites that use no storage are not contacted at all, because they cannot hold retained content. This keeps runs over many unused OneDrives short.
- Every other site is contacted once. In large tenants a run can take several hours. Azure Automation cloud jobs are limited to three hours; split the run by `Scope` or use a Hybrid Runbook Worker for tenants with many thousand sites.
- A weekly or monthly schedule is usually sufficient, because retention storage changes slowly.

## Skipped sites

- Archived sites, sites locked with *NoAccess*, redirect sites and sites that are not active cannot be read and are listed as skipped.
- Sites locked as *ReadOnly* are still measured.

## Setup regarding the download link and email

- The download link needs the `RJReport.StorageAccount.*` tenant settings and the *Reader and Data Access* role for the managed identity on the storage account. Start the runbook without a download link if no storage account is configured.
- Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings, including the optional email branding.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-report-sharepoint-tenant-storage-(scheduled)'></a>

### Report SharePoint Tenant Storage (Scheduled)
#### Monitor SharePoint storage and alert when limits are exceeded

#### Description

Checks the storage of the SharePoint Online tenant on every run: the quota, how much is used, and the site collections that use the most. Active and archived (Microsoft 365 Archive) site collections are listed separately, because archived sites do not count against the tenant storage quota. The full inventory is written to the run output. An alert email is sent only when the free storage drops below the low-storage limit or the licensed but unused storage exceeds the reclaimable limit.

#### Where to find

Org \ Collab \ Report SharePoint Tenant Storage_Scheduled

## Common use cases

- Scheduled daily health check of the SharePoint Online tenant storage that alerts only when a threshold is breached.
- Spotting a tenant that approaches its storage quota before users are blocked from saving files.
- Spotting a large amount of unused, potentially reclaimable licensed storage.

## Scheduling and output

A daily schedule is recommended. The storage summary, the result of both threshold checks and the top site collections are written to the **Output Data** tab of the job on every run, regardless of whether a threshold is breached, so the job history stays useful on days without an alert. No report files are created.

## Parameter interactions

- `AlertLowStorageLimitInGB` alerts when the free tenant storage drops below the configured value.
- `AlertUnusedStorageLimitInGB` alerts when the free tenant storage rises above the configured value, an indicator of reclaimable licensed storage. Set it to `0` to disable this check.
- Both checks can fire in the same run only when `AlertLowStorageLimitInGB` is configured higher than `AlertUnusedStorageLimitInGB`; review both values together when tuning the thresholds.
- The alert email is only sent when at least one threshold is breached. A run without a breach completes normally and sends nothing.
- The top site collections list covers SharePoint site collections only. OneDrive for Business sites are excluded because their storage does not count against the tenant storage quota this runbook monitors.

## Setup regarding email sending

Sending the alert email only happens when a storage threshold is breached; it goes to the recipient (`AlertEmailTo`). The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Limitations

- Enumerating all site collections can take several minutes in tenants with a large number of sites.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-report-teams-channels-(scheduled)'></a>

### Report Teams Channels (Scheduled)
#### List private and shared channels of all teams with their owners

#### Description

Walks through every team in the tenant and lists its private and shared channels with the team they belong to, their owners and, if wanted, their members. Private channels are not visible in the group view of the RealmJoin Portal, so this report shows who owns and who can access them. Channels without any owner are listed separately. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Collab \ Report Teams Channels_Scheduled

## How it works

The runbook lists every Microsoft 365 group that is provisioned as a team, optionally narrowed by *Team name prefix*. For each team it reads the channels of the selected types and, for each channel, the member list.

- **Private channels** belong to one team; only their members see them, and they do not appear in the group view of the RealmJoin Portal or in the group membership of the team. This report is the way to see them at a glance.
- **Shared channels** are hosted by one team and can be shared with other teams and with people from other tenants. The report lists the shared channels a team hosts; channels shared into a team from elsewhere are not repeated under that team.

Every row names the team and its visibility, the channel, its type, whether it is archived, the creation date, the number of owners, members and external members, and the owners by name and email. With *List the members too?* set to yes, the members are listed by name as well; leave it off in large tenants to keep the report short.

Channels without any owner are listed in their own table and worksheet. A private or shared channel keeps working without an owner, but nobody can manage its membership from inside Teams, so such channels are the first candidates for cleanup.

### External members

A member whose tenant differs from the home tenant is marked *(external)* and counted in the *ExternalCount* column. Guest accounts of the home tenant are not marked, as they are members of the tenant directory.

### Teams and channels that cannot be read

A team whose channels cannot be read, for example because it was deleted while the report ran or because the team is archived and inaccessible, is listed in the *Teams not readable* table with the reason and does not stop the run. A channel whose member list cannot be read keeps its row with the reason in the *Note* column and is not counted as a channel without owner.

### Runtime

Channels and members are read through Graph batch requests, twenty at a time. A tenant with several thousand teams still takes a while; the job log shows the progress. Use *Team name prefix* to report on a subset.

## Report delivery

The results always appear as named tables in the Output Data tab of the run in the RealmJoin portal. Report files are only generated when the **Report delivery** option includes an email and/or a download link; *Output Data only* creates no report files. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Notes and limitations

- The report is read-only. Owners and members of private and shared channels are changed in the Teams admin center or in Teams itself; the runbooks **Sync Channel Or Group Members (Scheduled)** and **Sync Shared Channel Owners (Scheduled)** cover the automated cases for shared channels.
- Standard channels are not listed; their membership equals the team membership, which the RealmJoin Portal shows.
- The member list of a shared channel contains its direct members. People who reach a shared channel through another team that the channel is shared with are not listed; **Report Shared Channel Members (Scheduled)** lists them with one row per member.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-collab-set-sharepoint-sitecollection-settings'></a>

### Set SharePoint SiteCollection Settings
#### Change settings of a SharePoint site collection

#### Description

Changes one or more settings of a SharePoint site collection or OneDrive, given by its URL, with Set-PnPTenantSite. Only the settings that are filled in are changed; all other settings keep their current value. The current and the new value of every changed setting are shown in the output.

#### Where to find

Org \ Collab \ Set SharePoint SiteCollection Settings

## Common use cases

- Lock a site collection (read-only or no access) or unlock it again.
- Change the external sharing level, the storage quota or the title of a single site.
- Replace the primary site collection administrator or add further administrators.
- Set or remove the sensitivity label of a site.
- Exclude a site from organization-wide search and Copilot.
- Remove the Microsoft 365 group ID of a site whose group was permanently deleted.

## Parameter behaviour

- Only the settings that are filled in are changed. A single setting or any combination of settings can be changed in one run; all other settings keep their current value.
- Settings with a selection keep the current value on *Keep current value*. Number settings keep the current value at `-1`. Text settings keep the current value when left empty.
- `AnonymousLinkExpirationInDays` and `ExternalUserExpirationInDays` only apply when the tenant policy is overridden on the site. The runbook therefore also sets `OverrideTenantAnonymousLinkExpirationPolicy` or `OverrideTenantExternalUserExpirationPolicy` to true.
- `Owners` adds site collection administrators; existing administrators stay. `PrimarySiteCollectionAdmin` replaces the primary administrator.
- `SensitivityLabel` expects the ID (GUID) of the label.
- The following combinations are rejected before anything is changed: `SensitivityLabel` with `RemoveLabel`, `StorageQuotaReset` with `StorageQuota` or `StorageQuotaWarningLevel`, and a `StorageQuotaWarningLevel` above `StorageQuota`.

## Lock state

`LockState` is set with a separate call, because Set-PnPTenantSite does not accept it together with other settings. When the site is unlocked, the lock is removed first and the other settings are changed afterwards. When the site is locked, the other settings are changed first and the lock is set last.

## Output

For every changed setting the requested value and the value before and after the change are shown. Some settings (e.g. `MediaTranscription`, `IsAuthoritative`) are not returned by Get-PnPTenantSite and are shown as *(not readable)*.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org'></a>

# Org
<a name='org-devices'></a>

## Devices
<a name='org-devices-add-autopilot-device'></a>

### Add Autopilot Device
#### Register a Windows device in Windows Autopilot

#### Description

Registers a Windows device in Windows Autopilot from its serial number and hardware hash, as collected with Get-WindowsAutopilotInfo. Optionally a group tag is set during the import and the runbook waits until the import has finished.

#### Where to find

Org \ Devices \ Add Autopilot Device


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-add-device-via-corporate-identifier'></a>

### Add Device Via Corporate Identifier
#### Register a device in Intune by its corporate identifier

#### Description

Adds a device to Intune's list of corporate identifiers, such as a serial number or IMEI, so it counts as corporate-owned when it enrolls. An existing entry for the same identifier can be overwritten, and a description can be stored with it.

#### Where to find

Org \ Devices \ Add Device Via Corporate Identifier


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-auto-approve-driver-updates-(scheduled)'></a>

### Auto Approve Driver Updates (Scheduled)
#### Approve pending driver updates in Intune driver update policies

#### Description

Approves driver updates that are waiting for review in Intune driver update policies, so drivers roll out without manual approval. The scope can be narrowed to recommended or other drivers, certain policies, driver names, classes, manufacturers or a minimum and maximum driver age. A dry run shows what would be approved. The report of all approvals can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Auto Approve Driver Updates_Scheduled

## Common use cases

- Test the filters first: use the `WhatIf` parameter to preview which drivers would be approved.
- Auto-approve all drivers: run without any filter parameter.
- Approve specific manufacturers: use `DriverManufacturer` to target vendors such as "Intel" or "AMD".
- Hold new drivers back: use `MinimumDriverAge` (for example 14) so a driver is only approved once it has been released for that many days, giving time for problems to surface first.
- Approve an age window: combine `MinimumDriverAge` and `MaximumDriverAge`, for example 14 and 90, to approve drivers that are at least two weeks but no more than three months old.
- Target specific policies: use `PolicyNames` or `PolicyIds` to scope the run to test policies first.
- Monitor the approvals: configure `EmailTo` to receive a detailed report after each run.

## Parameter interactions

- Without a policy filter, all driver update policies are processed.
- Without a driver filter, all pending drivers of the selected policies are approved.
- `PolicyNames` and `PolicyIds` can be combined; both filters apply independently.
- `MinimumDriverAge` and `MaximumDriverAge` are measured from the driver's release date. When either is set, drivers without a release date are skipped. A minimum larger than the maximum stops the run before anything is approved.
- `WhatIf` simulates the approvals without making changes, which is useful for testing the filters.

## Prerequisites

The driver update endpoints are only available on the Microsoft Graph beta API, which this runbook uses.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-cleanup-autopilot-devices-(scheduled)'></a>

### Cleanup Autopilot Devices (Scheduled)
#### Remove orphaned and never-enrolled Autopilot registrations

#### Description

Cleans up Windows Autopilot registrations: devices whose serial number no longer matches any Intune device (orphaned) and, optionally, devices that never enrolled and are older than a given age. By default it only reports what it would delete; deletion has to be switched on explicitly and can include the matching Entra ID device objects. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Cleanup Autopilot Devices_Scheduled

## Deletion is irreversible

- Removing an Autopilot device identity permanently deletes it from Windows Autopilot. There is no soft delete or recycle bin for Autopilot records.
- The physical device cannot re-enter Autopilot until its hardware hash is uploaded again.
- Deleting the Entra device object is likewise permanent; only do so for records that are genuinely dead, meaning the device will never enroll again.

## Recommended first run

1. Run with the delete mode *WhatIf (report only)*, which is the default, and review the output or the emailed CSV.
2. Confirm that the identified devices are genuinely orphaned or never enrolled.
3. Switch to a deletion mode only after the candidate list has been reviewed.

## Parameter interactions

- `DeleteMode` defaults to *WhatIf (report only)*; no deletions occur in that mode.
- *Delete Autopilot device* removes only the Autopilot identity. *Delete Autopilot and Entra device* additionally removes the matching Entra device object, which would otherwise be left behind as a stale record once the Autopilot identity is gone. The second mode requires the `Device.ReadWrite.All` permission.
- `CleanupOrphanedDevices` and `CleanupNeverEnrolledDevices` are independent; either or both can be enabled. `NeverEnrolledAgeDays` applies only to the never-enrolled check.
- `GroupTagFilter`, `ManufacturerFilter` and `ModelFilter` are optional; leave a filter empty to evaluate all values for that dimension. When more than one filter is set, they are combined with AND, so a device must match every populated filter to remain in scope. `GroupTagFilter` matches the group tag exactly (case-insensitive); `ManufacturerFilter` and `ModelFilter` match as case-insensitive substrings, so "Dell" matches "Dell Inc." and "Surface" matches "Surface Laptop 3".
- `ExcludeSerialNumbers` is applied after the AND filters as an exclusion: a device whose serial number is in the list (exact, case-insensitive) is removed from scope regardless of the other filters. Leave it empty to exclude nothing.

## Devices that could not be evaluated

Whether a non-enrolled device ever contacted Intune is read with a separate lookup per device. When that lookup fails, for example because Microsoft Graph throttles the requests or returns an error, the device is not classified and never deleted. It is listed as not evaluated with its serial number and the error, in the output and in the Output Data table "Not evaluated", and the other devices are processed as usual. The job then ends as failed after the report has been delivered; run the runbook again later.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-cleanup-duplicate-intune-devices-(scheduled)'></a>

### Cleanup Duplicate Intune Devices (Scheduled)
#### Remove duplicate Intune devices, keeping the most recently synced

#### Description

Finds Intune devices that share a serial number and deletes the older records, keeping the one that synced most recently. Only the Intune record is deleted; the Entra ID device and the Autopilot registration stay. A deleted record cannot be restored. A preview mode lists the records without deleting anything. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Cleanup Duplicate Intune Devices_Scheduled

## How it works

The runbook lists the Intune managed devices of the tenant and looks for records that share the same serial number. Such duplicates typically appear when a device is re-enrolled or reinstalled and the old record stays behind. For each serial number it keeps the most recent record and removes the older ones.

### Scope and filters

- Platform toggles (`IncludeWindows`, `IncludeMacOS`, `IncludeIOS`, `IncludeAndroid`) limit the check to the selected operating systems.
- `DeviceNamePrefix` restricts the check to devices whose name starts with the given prefix.
- `IncludeSerialNumbers` and `ExcludeSerialNumbers` accept comma-separated serial numbers to restrict the check to, or to leave out, specific devices.
- Serial numbers are normalized before they are compared: upper and lower case and whitespace are ignored. Empty serial numbers and placeholder values such as `0`, `Default string`, `System Serial Number` or `To Be Filled By O.E.M.` (with or without spaces) are ignored, because they do not identify a device.

### Which record is kept

- Within a group of records with the same serial number, the record with the newest last sync time (`lastSyncDateTime`) is kept. A record that never synced is ranked by its enrollment time (`enrolledDateTime`) instead. The enrollment time also breaks ties.
- An older record is removed only when its own last sync is at least `MinimumDaysSinceLastSync` days ago, counted in whole days. For a record that never synced, the enrollment time is used. The kept record is not checked against this value.
- A device name that is empty is shown as `Unknown` in the output.

### When nothing is removed

The runbook removes a record only when the data clearly shows that it is the older one. All other duplicates are left alone and listed in the **Skipped duplicates** table together with the reason.

No record of a serial number is removed when:

- the two newest records have identical timestamps,
- the newest record has not synced yet, for example a fresh enrollment that has not checked in. The older records are removed by a later run, once the new record has synced,
- the records report different manufacturers, models or platforms. Different machines that share a serial number are not duplicates of one device. iOS and iPadOS count as one platform.

A single older record is skipped when:

- its last sync, or its enrollment if it never synced, is more recent than `MinimumDaysSinceLastSync` days,
- it was enrolled after the kept record, because last sync and enrollment time then disagree about which record is the newer one,
- it has neither a last sync nor an enrollment time.

### Safety measures

- **WhatIf mode is on by default.** In this mode (`WhatIfMode`) the runbook only lists what it would delete.
- `MaxDevicesToRemove` caps the number of deletions per run. The cap is checked before WhatIf: when more records qualify than the cap allows, nothing is deleted, and a WhatIf preview shows exactly the same outcome. The affected rows are marked `Would not be deleted (limit exceeded)` in WhatIf mode and `Not deleted (limit exceeded)` in a live run. Review the list and raise the cap deliberately if the number is correct.
- Only the Intune managed device record is deleted. The Entra ID device object and the Autopilot registration are not touched.
- A failed deletion does not stop the run. The record is marked `Failed`, the reason is shown in the `Details` column, and the runbook continues with the next one.

Recommended rollout:

1. Run the runbook with `WhatIfMode` enabled and review the output tables and the report.
2. Adjust filters, `MinimumDaysSinceLastSync` and `MaxDevicesToRemove` until the list matches your expectations.
3. Schedule the runbook with `WhatIfMode` disabled.

## Setup regarding download link

The optional download link uploads the report files to an Azure storage account and returns a time-limited link. It requires the storage account settings of the tenant (`RJReport.StorageAccount.*`) to be configured. The link expires after the number of days set in `RJReport.StorageAccount.LinkExpiryDays`. If the upload fails, the email report is still sent and the run ends as failed afterwards.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

## Setup regarding email sending

Sending an email report is optional and only happens when the `SendEmailReport` option is enabled; a recipient (`EmailTo`) is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting. An email is sent whenever at least one record qualified for removal. This includes WhatIf runs, runs in which deletions failed and runs in which the `MaxDevicesToRemove` limit stopped the deletion; the result column and a note in the email show what actually happened. No email is sent when no record qualified.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

The email contains a summary and the first 10 devices. The full list is attached as CSV and/or Excel file, depending on the selected report file format.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Interpreting the results

- The Output Data table **Duplicate devices** lists every record that qualified for removal together with the device that is kept. The result column shows `Deleted`, `Would be deleted`, `Failed` (with the reason in the `Details` column), or the limit-exceeded values described above. The removed and the kept record usually carry the same device name; their enrollment times, last sync times and Intune device IDs tell them apart.
- The Output Data table **Skipped duplicates** lists duplicates that were not removed and the reason, for example ambiguous timestamps or a last sync that is too recent.

## Scheduling

Run the runbook regularly, for example weekly, with `WhatIfMode` disabled once the results have been reviewed. Keep `MinimumDaysSinceLastSync` high enough that devices which are only temporarily offline are not affected.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-create-endpoint-analytics-baseline'></a>

### Create Endpoint Analytics Baseline
#### Create an Endpoint Analytics baseline with a naming schema

#### Description

Creates a new Endpoint Analytics baseline in Intune, named after a schema with placeholders such as the current date, so baselines can be created regularly and compared over time. Intune allows at most 20 baselines; the oldest can be removed automatically when the limit is reached.

#### Where to find

Org \ Devices \ Create Endpoint Analytics Baseline


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-dedup-device-names-(scheduled)'></a>

### Dedup Device Names (Scheduled)
#### List or rename Intune devices that share a display name

#### Description

Finds Intune devices that share the same display name and either lists them or renames the most recently enrolled one of each set. A new name is a fixed prefix followed by random digits up to the chosen total length and is also written to the matching Windows Autopilot record. Sets whose records all have the same serial number are stale records of one re-enrolled device and are only listed. An OS filter limits which platforms are checked.

#### Where to find

Org \ Devices \ Dedup Device Names_Scheduled

## Common use cases

- Run it once with "Only list duplicate devices" to see which devices share a name and which ones a rename would change. This mode changes nothing in Intune or Windows Autopilot and lists every record of a duplicate name with its result in the Output Data table "Duplicate device names".
- Schedule the runbook weekly with "Rename duplicate devices" to resolve duplicate device names automatically, for example when cloning workflows give different devices the same name.
- The Autopilot sync path is idempotent, so unique devices are normalized in Autopilot as well, also on the first run. The list mode only counts the Autopilot names that differ.

## Re-enrolled devices

When a device is re-enrolled or reimaged, its old Intune record stays behind with the same name and the same serial number. The newest record is the live device, so renaming it would not resolve anything. The runbook therefore leaves a duplicate name unchanged when all of its records have the same serial number, lists it in the output and counts it in the summary. Remove the stale records with the [Cleanup Duplicate Intune Devices](https://docs.realmjoin.com/automation/runbooks/runbook-references/org/devices/cleanup-duplicate-intune-devices_scheduled) runbook; the name is then unique.

Empty and placeholder serial numbers, such as "Default string", "To be filled by O.E.M." or "0", do not count as the same serial number. A duplicate name whose records have such serial numbers or different serial numbers is renamed.

## Devices that are not renamed

Intune renames only corporate-owned Windows and macOS devices. When the newest record of a duplicate name is personally owned or runs another platform, or when an earlier run already sent a rename, the runbook changes nothing: neither the Intune device nor its Windows Autopilot record gets a new name, so both keep the same name. The summary counts these names separately. A personally owned device or one of another platform keeps its duplicate name and is counted again in the next run.

### Renames wait for a restart

Intune reports a rename as done as soon as the device has accepted it, usually within minutes. Windows applies the new name only at the next restart, and until then the device keeps reporting the duplicate name to Intune. The runbook therefore does not rename a device again while Intune reports a rename as pending or in progress, or as done within the last 14 days, and lists it as waiting for a restart instead. Its Autopilot record already got the new name in the run that sent the rename. A device that has not restarted 14 days after the rename gets a new name in the next run.

## Parameter interactions

- "Device name prefix" and "Total name length" are needed only for "Rename duplicate devices"; the portal hides them for "Only list duplicate devices". Schedules created before the "Action" choice existed keep renaming.
- "Total name length" must be greater than the length of the prefix. The difference determines how many random digits are appended; for example, the prefix "CORP" with a total length of 8 produces names like "CORP4271". At most 18 random digits are supported.
- With three or fewer random digits the runbook picks one of the names that are still free, and stops with an error only when every name of the prefix is in use.
- Windows device names have at most 15 characters, contain only letters, digits and hyphens, and must not consist of digits only. When a Windows device would be renamed and the prefix or the length breaks one of these rules, the runbook stops before it changes anything. For macOS devices with longer names, set the operating system filter to macOS only.

## Behaviour

Autopilot display name changes made via `updateDeviceProperties` take effect at the next device sync and may not be reflected in the portal immediately.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-delete-stale-devices-(scheduled)'></a>

### Delete Stale Devices (Scheduled)
#### Delete Intune devices that have been inactive for too long

#### Description

Finds Intune devices that have not checked in for a given number of days, filtered by platform and optionally by group membership. An include group limits the run to devices of its users; an exclude group protects devices of its users and devices that are members themselves. By default it only lists what it would delete; deletion has to be switched on explicitly. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Delete Stale Devices_Scheduled

## Common use cases

This runbook deletes managed devices from Intune based on inactivity, so use it with care.

- Regular cleanup of stale device records in Intune
- Simulation runs (report-only mode) before enabling the actual deletion
- Scheduled lifecycle management with an audit trail via the email report

## Inactivity threshold

*Days without activity* accepts 1 to 3650 days. A device counts as stale when its last check-in is at least that many days ago. A device that never checked in, which Intune shows with the last check-in 0001-01-01, counts from its enrollment date: a device enrolled less than that many days ago is not deleted and is counted as skipped.

## User scope filtering

The runbook supports optional group filtering as an additional safety net when deletion is enabled. Members of nested groups count as well.

- **Include group** - only devices whose primary user is a member are in scope. Devices without a primary user, and devices whose primary user was deleted from Entra ID, are left out.
- **Exclude group** - devices whose primary user is a member are skipped, and so are devices whose Entra ID device object is a member of the group itself. A device group such as "Intune - do not delete" therefore protects its devices. Devices of deleted users stay in scope.

Group membership is checked against the primary user's object ID as recorded by Intune, so a changed user principal name does not affect the filter.

A group applies whenever it is set, also when the runbook is started through the API or by a schedule without the *Filter by primary user group?* choice. Choosing *Yes, filter by group membership* without selecting a group stops the run before anything is deleted.

The filter fails closed:

- If a selected group cannot be read, or the include group contains no users, the run stops with an error and no device is deleted.
- If Intune records a primary user for a device but no user object ID, the device is not deleted. It is listed with the status *Skipped: primary user could not be resolved* for manual review.

## Download link

If the upload for the download link fails, the email report and the Output Data are still delivered, so the list of deleted devices is not lost. The job then ends as failed.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-get-bitlocker-recovery-key'></a>

### Get Bitlocker Recovery Key
#### Look up a BitLocker recovery key by its key ID

#### Description

Finds the BitLocker recovery key that belongs to the key ID shown on a device's recovery screen and returns the key together with the device it belongs to. Use it when a user is locked out at the BitLocker prompt.

#### Where to find

Org \ Devices \ Get Bitlocker Recovery Key


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-list-mobile-devices'></a>

### List Mobile Devices
#### List managed mobile devices with inventory and network details

#### Description

Lists all Intune managed Android, iOS and iPadOS devices with their inventory: IMEI, serial number, phone number, carrier, ownership, compliance and enrollment. Optionally the last reported IP address and subnet, ICCID, eSIM identifier, cellular technology, UDID, battery health and Shared iPad state are added. That shows in which networks the devices were last active. The list can be limited by platform, a device group or a group of the primary users. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ List Mobile Devices

## Common use cases

- Inventory of all mobile devices including IMEI, serial number, phone number and carrier
- Identifying in which (Wi-Fi) networks mobile devices were last active, for example handheld scanners across warehouse locations
- Reviewing the compliance, supervision and encryption state of the mobile fleet
- SIM/eSIM inventory via ICCID and eSIM identifier
- Handing the full mobile inventory to asset management as an Excel workbook or CSV file

## Output columns

Every run writes a **Summary** table (device counts per platform, non-compliant and personally owned devices and - with network details enabled - the number of devices without a reported IP address) and up to three device tables to the Output Data tab of the RealmJoin portal. The console output shows the same counts plus the breakdown by compliance state and ownership and the applied filters. The same data can also be delivered as report files by email and/or as a download link, see the section on report delivery below.

### Inventory (always shown)

| Column | Source and meaning |
| --- | --- |
| DeviceName | Device name as reported by Intune |
| PrimaryUser | User principal name of the primary user |
| OperatingSystem / OSVersion | Operating system (Android, iOS, iPadOS) and version |
| Manufacturer / Model | Hardware manufacturer and model |
| SerialNumber | Hardware serial number |
| IMEI | International Mobile Equipment Identity of the device |
| PhoneNumber | Phone number of the SIM - only present when `IncludePhoneNumber` is enabled, otherwise the column is omitted entirely |
| Carrier | Subscriber carrier of the SIM |
| Ownership | `company` or `personal` |
| Compliance | Intune compliance state |
| LastSync | Timestamp of the last successful Intune check-in |

### Security and enrollment (always shown)

| Column | Source and meaning |
| --- | --- |
| Supervised | iOS/iPadOS supervised mode |
| Encrypted | Device encryption state |
| Jailbroken | Whether the device is jailbroken or rooted |
| ThreatState | Threat state reported by a Mobile Threat Defense partner (only meaningful when an MTD partner is connected) |
| PatchLevel | Android security patch level (empty on iOS/iPadOS) |
| EnrollmentType / EnrollmentProfile | How the device was enrolled and the enrollment profile used |
| Category | Intune device category |
| FreeGB / TotalGB | Free and total storage (empty when the device reports no usable storage inventory, common for Android Enterprise work profiles) |
| Enrolled | Enrollment date |

### Network and SIM (only with `IncludeNetworkDetails` enabled - off by default)

| Column | Source and meaning |
| --- | --- |
| IPv4 / Subnet | Last IP address and subnet reported by the device - the closest indicator for the (Wi-Fi) network the device was last active in |
| WiFiMAC | Wi-Fi MAC address of the device |
| ICCID | Unique identification number of the SIM card |
| ESIM | eSIM identifier, when an eSIM is provisioned |
| Cellular | Cellular technology of the device |
| UDID | Unique device identifier (iOS/iPadOS) |
| BatteryHealth | Battery health percentage, where reported |
| Shared | Whether the device is a Shared iPad |
| LastSync | Timestamp of the last successful Intune check-in - tells how old the IP information is |

This table is sorted by subnet, so devices group visually by the network they were last seen in.

## Data freshness and limitations

All values describe the state of the last successful Intune device check-in, not necessarily the current state - always interpret them together with the LastSync column. Intune does not report the Wi-Fi SSID of a device; the last IP address and subnet are the closest network indicator. Note that the reported IP address can also stem from a cellular connection when the device last checked in over mobile data. Intune partially masks the phone number of personally owned devices regardless of the `IncludePhoneNumber` setting.

## Performance considerations

The network/SIM details are disabled by default and should be enabled with care on large tenants or with many mobile devices: Microsoft Graph returns these values only on a single-device request, not in the device list response. The runbook always sends these requests through the Graph batch endpoint in chunks of up to 20, but the runtime still grows linearly with the number of devices - thousands of mobile devices mean correspondingly long runs and an increased risk of Graph throttling (throttled requests are retried automatically with the wait time reported by Graph). On large environments, combine `IncludeNetworkDetails` with the group scope filters.

## Scope filtering

The scope can be limited to the members of an Entra device group (`IncludeDeviceGroup`) and/or to devices whose primary user is a member of a user group (`IncludeUserGroup`). When both filters are set, a device must match both. Transitive memberships are resolved, so members of nested groups are included.

## Report delivery

Report files are only generated when the **Report delivery** option includes an email or a download link. With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal, where each table can also be exported to Excel. Email delivery and download link generation are independent and can be combined; the *Report file format* defaults to the Excel workbook only.

- **Email**: sends a summary email with the complete inventory attached as CSV and/or Excel workbook. When the CSV attachment exceeds the email size limit and *CSV & XLSX* is selected, the email falls back to the Excel workbook alone. When no mobile device matches, the email states that no device was found and carries no attachment.
- **Download link**: uploads the report file(s) to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings (container `list-mobile-devices` by default) and prints time-limited SAS download links in the job output. Suitable when the inventory is too large for an email attachment or should be handed to asset management directly. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

The report files contain all columns of the tables above, including the `DeviceId`. The `PhoneNumber` and the network/SIM columns are only part of the files when the corresponding options are enabled. Non-compliant devices are highlighted in the Excel workbook. No files are created when no mobile device matches the selected platforms and filters.

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

## Setup regarding email sending

Sending an email report is optional and only happens when the **Report delivery** option includes an email; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-notify-users-about-low-diskspace-(scheduled)'></a>

### Notify Users About Low Diskspace (Scheduled)
#### Email users whose devices are running out of disk space

#### Description

Finds Windows and macOS devices in Intune whose free disk space is below a limit, either a fixed number of gigabytes or a percentage of the disk. Each primary user gets one email listing their affected devices with practical steps to free up space. Devices are rated Warning or Critical. The run can be limited to critical devices, to devices with a fresh inventory, to a device group and to certain users. A simulation mode only lists who would be notified, and an override recipient redirects all emails to a test mailbox.

#### Where to find

Org \ Devices \ Notify Users About Low Diskspace_Scheduled

## Common use cases

- Recurring reminders to users whose devices are about to run out of disk space, before updates and app installations start to fail
- Two-stage campaigns: report all devices below the threshold to administrators with **Report Devices Low Diskspace**, and notify only the users with critical devices via `NotifyOnSeverity`
- Staged rollouts per department or pilot group via the user and device group scope options
- Excluding service or shared accounts via the exclude group

## Data freshness and limitations

The free and total disk space values are read from the Intune hardware inventory of each managed device. This inventory is refreshed with the regular device check-in, so the runbook sees the state of the last successful inventory rather than the current state of the device. To avoid notifying users based on outdated numbers, devices whose last Intune sync is older than `MaxInventoryAgeDays` (default 14 days) are skipped and counted separately. Devices without a last sync date are treated as outdated as well. Set the parameter to `0` to disable this check.

The companion **Report Devices Low Diskspace** runbook deliberately does not apply this filter, so it lists devices with a stale inventory as well and can show more devices than are notified here. Both runbooks apply the same threshold and the same Critical/Warning rating, so a device is rated identically in both; the difference in the device count is exactly the devices skipped for an outdated inventory, which this runbook reports as a separate number in its output.

Devices that report a total disk size of zero bytes have no usable storage inventory, for example devices that have not completed an inventory yet. Such devices are excluded from the evaluation instead of being treated as "0 GB free", and their number is shown in the console output.

Only Windows and macOS devices are evaluated. The storage inventory of mobile devices is less reliable, the default threshold in gigabytes is dimensioned for desktop disks, and the cleanup guidance in the email is specific to desktop operating systems.

This runbook is the user-facing counterpart of **Report Devices Low Diskspace**. Both use the same threshold settings and the same Critical/Warning rating. Use the report for the administrative overview, including devices without a primary user, and this runbook to ask the affected users to free up space themselves.

## Threshold and severity

`ThresholdType` selects whether a device is considered based on a fixed amount of free space (`FreeSpaceThresholdGB`) or based on the share of free space relative to its disk size (`FreeSpacePercentThreshold`). Only the field belonging to the selected type is shown in the portal.

Every device below the threshold is rated: devices below half of the configured threshold are marked as **Critical**, all other devices below the threshold as **Warning**. The rating is shown per device in the email, and with the built-in English and German templates the subject line and introduction switch to an urgent wording as soon as one of the user's devices is Critical. The `Custom` template has a single subject and a single introduction, both taken verbatim from the runbook customization, so a Critical and a Warning notification read identically there - phrase the custom text so it works for both.

`NotifyOnSeverity` controls which devices trigger a notification. By default every device below the threshold does (*Warning and Critical*). With *Critical only*, users are contacted only when a device is below half of the threshold. This allows a two-stage approach: report all devices below the threshold to administrators via the report runbook, and notify only the users whose devices are critical.

## Notification behaviour

The runbook sends **one email per primary user** that lists all affected devices of that user with operating system, model, free and total disk space, rating and the date of the last inventory. The email contains practical cleanup steps for the platforms of the listed devices: the Windows section is included for Windows devices, the macOS section for macOS devices, and both when the user has affected devices of both kinds.

Recipients are resolved via Microsoft Graph: the primary user of a device is looked up by the Entra object id that Intune reports in `userId`, so guest accounts and users whose current UPN differs from the address recorded at enrollment resolve correctly; devices without a `userId` fall back to a lookup by user principal name. Devices are grouped by the account that Graph returns, so a user whose devices report the object id on some and only the UPN on others still gets a single email. The email is then sent to the user's `mail` attribute, with the user principal name as fallback when no mail attribute is set. Disabled accounts and users that cannot be resolved are skipped; they are listed in the console output and, with the reason, in the Output Data table "Notifications". If not a single affected user can be resolved and at least one lookup failed for another reason than a deleted user, for example because the managed identity lacks `User.Read.All` or Graph throttles the lookups, nobody is notified and the job ends as failed after writing its Output Data. A run whose failed lookups all concern deleted users (not found) completes with a warning, and a simulation run always completes. Devices without a primary user cannot be notified; they appear in the Output Data table "Low disk space devices" with the reason "No primary user" for central follow-up (the report runbook covers them as well).

`SimulationMode` lists the affected users, their devices and the intended recipients in the console output and the Output Data tables without sending any email. Use it to validate thresholds and scope filters before the first productive run.

`OverrideEmailRecipient` redirects **ALL** notifications to the given address (comma-separated for multiple recipients) instead of the end users. A warning is logged on every run while the override is active, and each redirected email states the affected user in the subject and body. Use this for testing the email content or for routing everything to a shared mailbox.

Keep in mind that the override mailbox then receives one email per affected user, all sent within a few seconds and with urgent subject lines. Mail filters may classify such a burst of similar emails as bulk or spam and move it to the junk folder or the quarantine, in particular when the override mailbox belongs to another tenant. The runbook only sees that Microsoft Graph accepted each email and reports it as sent; what the receiving side does afterwards is not visible in the job output. If the emails do not arrive, check the junk folder and the quarantine of the override mailbox and run a message trace for the sender address. A mailbox in the same tenant is the more reliable test target.

## Scoping options

- **User scope:** With `UseUserScope` enabled, `IncludeUserGroup` limits the notifications to users who are members of that group, and `ExcludeUserGroup` suppresses notifications for members of that group. Both use the transitive membership, so nested groups are resolved, and both are read once at the start of the run.
- **Device scope:** `IncludeDeviceGroup` limits the evaluation to devices that are (transitive) members of the given Entra device group. Devices are matched via their Entra device ID.

When a user scope and a device scope are configured, a device has to match both. A failing group lookup stops the runbook with an error instead of silently notifying every user.

## Setup regarding email sending

The notification emails are sent to the affected users; the sender address is taken from the `RJReport.EmailSender` tenant setting and is required.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The notification email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

### Service Desk contact information

The optional `RJReport.ServiceDesk_DisplayName`, `RJReport.ServiceDesk_EMail`, `RJReport.ServiceDesk_Phone` and `RJReport.ServiceDesk_PortalUrl` tenant settings add a contact block to the end of every email. `ServiceDeskTicketUrl` can additionally link to a ticket.

## Mail Template Language Selection

This runbook supports three email template options:

1. **EN (English - Default)**: Uses the built-in English template
2. **DE (German)**: Uses the built-in German template
3. **Custom**: Uses a custom template from Runbook Customizations

### Using Custom Mail Templates

To use a custom mail template (e.g., in Dutch, Spanish, or any other language), you need to configure the template text in the Runbook Customizations. If any custom template parameter is missing, the runbook will automatically fall back to the English template.

The custom template consists of a subject, a text before the device list and a text after the device list. The built-in cleanup steps, the "Why is this important" section and the "Questions" section are **not** rendered with the custom template, so the text after the device list should contain your own cleanup guidance.

#### Example: Custom Template

```json
{
    "Runbooks": {
        "rjgit-org_devices_notify-users-about-low-diskspace_scheduled": {
            "Parameters": {
                "CustomMailTemplateSubject": {
                    "Default": "This is a custom subject - Action Required: Low Disk Space"
                },
                "CustomMailTemplateBeforeDeviceDetails": {
                    "Default": "**This is above the Device Details.** \n\nDear user, the following devices are running out of disk space:"
                },
                "CustomMailTemplateAfterDeviceDetails": {
                    "Default": "**This is below the Device Details.** \n\n## What you can do now\n\n1. Empty the Recycle Bin\n2. ..."
                }
            }
        }
    }
}
```

**Important Notes:**
- Use `\n` for line breaks in the JSON configuration
- Markdown formatting (##, ###, **, -) is supported in the template text
- All three custom template parameters (Subject, BeforeDeviceDetails, AfterDeviceDetails) should be configured
- If any parameter is missing, the runbook automatically falls back to the English (EN) template
- When using the custom template, select "Custom template from runbook customization" in the "Mail template" field
- The device list labels are rendered in English for the custom template



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-notify-users-about-stale-devices-(scheduled)'></a>

### Notify Users About Stale Devices (Scheduled)
#### Email users about devices they have not used for a while

#### Description

Finds Intune devices that have not been active for a given number of days. Each primary user gets an email listing their stale devices and what to do about them. Users can be included or excluded by group. Emails can be redirected: all of them to an override address for tests, or those of accounts matching a name pattern to a dedicated recipient. Stale devices without a primary user can be collected into one combined email.

#### Where to find

Org \ Devices \ Notify Users About Stale Devices_Scheduled

## Common use cases

- Automated user reminders about inactive devices to encourage regular device check-ins
- Proactive device lifecycle management by alerting users before devices are retired
- Security and compliance by ensuring users are aware of all devices registered to them
- Staged notifications via the `MaxDays` parameter, for example a first reminder at 30 days and a final notice at 60 days
- User scope filtering to target specific departments or to exclude service accounts
- Central handling of devices without a primary user or owned by Device Enrollment Manager accounts (for example `DEM-*`) via dedicated recipients

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

### Service Desk contact information

The optional `RJReport.ServiceDesk_DisplayName`, `RJReport.ServiceDesk_EMail`, `RJReport.ServiceDesk_Phone` and `RJReport.ServiceDesk_PortalUrl` tenant settings add a contact block to the end of every notification email. `ServiceDeskTicketUrl` can additionally link to a ticket.

## Mail Template Language Selection

This runbook supports three email template options:

1. **EN (English - Default)**: Uses the built-in English template
2. **DE (German)**: Uses the built-in German template
3. **Custom**: Uses a custom template from Runbook Customizations

### Using Custom Mail Templates

To use a custom mail template (e.g., in Dutch, Spanish, or any other language), you need to configure the template text in the Runbook Customizations. If any custom template parameter is missing, the runbook will automatically fall back to the English template.

#### Example: Custom Template

```json
{
    "Runbooks": {
        "rjgit-org_devices_notify-users-about-stale-devices_scheduled": {
            "Parameters": {
                "CustomMailTemplateSubject": {
                    "Default": "This is a custom subject - Action Required: Inactive Devices"
                },
                "CustomMailTemplateBeforeDeviceDetails": {
                    "Default": "**This is above the Device Details.** \n\nDear user ..."
                },
                "CustomMailTemplateAfterDeviceDetails": {
                    "Default": "**This is below the Device Details.** \n\n## What you should do..."
                }
            }
        }
    }
}
```

**Important Notes:**
- Use `\n` for line breaks in the JSON configuration
- Markdown formatting (##, ###, **, -) is supported in the template text
- All three custom template parameters (Subject, BeforeDeviceDetails, AfterDeviceDetails) should be configured
- If any parameter is missing, the runbook automatically falls back to the English (EN) template
- When using the custom template, select "Custom - Use Template from Runbook Customizations" in the Mail Template dropdown

## Email Routing

The runbook knows three independent routing targets, checked in this order of precedence:

1. **Global override (testing):** A filled `OverrideEmailRecipient` redirects **ALL** emails - user notifications, pattern-routed notifications and the combined email for devices without a primary user - to that address. No end user receives an email. Use this for testing, piloting, or routing everything to a shared mailbox or ticket system. A warning is logged on every run while the override is active.
2. **Pattern-matched users:** When `OverrideUserNamePattern` is set, notifications of users whose UPN matches the pattern are sent to `UserNamePatternEmailRecipient` instead of the user. All other users receive their notification directly. Typical use: Device Enrollment Manager or kiosk accounts (`DEM-*`, `KIOSK-*`) whose mailboxes nobody reads.
3. **Devices without a primary user:** When `SendNoPrimaryUserDevicesToOverride` is enabled, stale devices without a primary user are collected into **one** combined email to `NoPrimaryUserEmailRecipient`. Otherwise these devices are skipped. This setting never changes how user notifications are routed.

Incomplete configurations stop the runbook with an error instead of silently mailing end users:

- `SendNoPrimaryUserDevicesToOverride` enabled without `NoPrimaryUserEmailRecipient` (and without a global override) - error.
- `OverrideUserNamePattern` set without `UserNamePatternEmailRecipient` (and without a global override) - error.
- A recipient set without its feature (`NoPrimaryUserEmailRecipient` without the toggle, `UserNamePatternEmailRecipient` without a pattern) - warning, the recipient is ignored.

While the global override is active, the dedicated recipients do not need to be set - everything goes to the override recipient anyway.

### User Name Pattern

`OverrideUserNamePattern` accepts one or more wildcard patterns (comma-separated) matched against the primary user's UPN, e.g. `DEM-*` for Device Enrollment Manager accounts or `DEM-*,KIOSK-*` for multiple patterns. Matching is case-insensitive and uses PowerShell wildcard syntax (`*`, `?`). When the pattern routing is active, the runbook logs a warning stating which pattern is redirected to which recipient.

**Important Notes:**

- All recipient parameters accept multiple comma-separated addresses
- Devices without a primary user bypass the user scope filtering (they have no user to match against groups)
- User scope filtering uses the users of the include and exclude groups including nested groups; an include group without users means that no user is notified, and a group that cannot be read stops the runbook before any email is sent
- Pattern-matched users are still subject to user scope filtering first; users excluded by scope produce no notification at all
- The combined email for devices without a primary user uses an administrative wording (no end-user action steps), independent of custom templates
- Redirected notifications state the affected user in the email subject and body



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-outphase-devices'></a>

### Outphase Devices
#### Wipe and clean up several devices at once

#### Description

Takes several devices out of service in one go, given as a list of device IDs or serial numbers. You choose whether the devices are wiped or only deleted from Intune, and whether their Autopilot registration is removed. Their Entra ID objects can be deleted, disabled or kept. Optionally the devices are tagged in Microsoft Defender for Endpoint so rules that use the tag can exclude them from automated remediation. A wipe removes all data and cannot be undone.

#### Where to find

Org \ Devices \ Outphase Devices

## Microsoft Defender for Endpoint exclusion tag

Microsoft Defender for Endpoint has a native **Exclusion state** (shown in the Device Inventory filter as *Excluded* / *Not Excluded*). This state can only be set through the Defender portal — there is **no API** to set a device's native exclusion state programmatically.

Because the native exclusion state cannot be automated, this runbook instead applies a custom device tag (default `ExcludeFromRemediation`) when *Exclude devices from Defender for Endpoint* is enabled. Each device in the list is looked up by its Entra ID device ID and tagged via `POST /api/machines/{id}/tags`, providing a marker that can be used to filter and target excluded devices.

### One-time setup: make the tag filterable

The portal's **Tags** filter only lists tags that were created through the portal. A tag set purely via the API is attached to the device and visible on the device page, but it does **not** appear in the Tags filter on its own.

To make the exclusion tag visible and usable for filtering in the [Defender Device Inventory](https://security.microsoft.com/machines), one client must be tagged manually once through the portal (select a device > **Manage tags** > "Create new tag", using the exact same tag value). After this one-time step the tag becomes a known, filterable tag, and this runbook can apply it to devices at scale.

> **Note:** This tag is only a label — it does not set the device's native Exclusion state and has no remediation effect on its own. It takes effect only if a Defender device group or automation rule is explicitly configured to match this tag value. Such rules match the tag value directly, independently of the portal **Tags** filter, so the one-time manual step only affects whether the tag is selectable for filtering in the portal UI.

Devices supplied by serial number that are not found in Intune have no Entra ID device ID and are therefore not tagged in Defender.

See [Create and manage device tags](https://learn.microsoft.com/defender-endpoint/machine-tags#create-tags) for details.

## Wipe status

Intune only queues a wipe: each device runs it at its next contact with Intune, and Intune shows the result in the device's action status (pending, done or failed). The runbook counts a wipe as sent as soon as Intune accepts it. When the Entra ID devices are deleted or disabled in the same run, that happens before the wipes have run, so a wipe that fails on a device, for example because its recovery environment is missing, is only visible in Intune. Check the action status of outphased devices that have not reset.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-rename-devices-by-group-tag-(scheduled)'></a>

### Rename Devices By Group Tag (Scheduled)
#### Name Autopilot devices by group tag and serial number or random digits

#### Description

Builds the computer name of every Autopilot device from a template of group tag and serial number or random digits, for example SITE01-7ABCD12. The new name goes into the Autopilot record for the next deployment, and enrolled devices are renamed through Intune and take it after a restart. Names that fit the template or a keep pattern stay. Hybrid joined and personal devices are only reported. A dry run lists all changes without writing anything.

#### Where to find

Org \ Devices \ Rename Devices By Group Tag_Scheduled

## Common use cases

- Replace Autopilot deployment profiles that only exist to give one location its own device name template. One deployment profile without a location prefix is enough: the location comes from the group tag of each Autopilot device, and this runbook writes the resulting name into the Autopilot record before the device is deployed.
- Give devices that were enrolled before the naming scheme existed, or that were registered with a different group tag, the name that matches their current group tag.
- Schedule the runbook daily so that newly registered Autopilot devices carry the right name before their first deployment and group tag changes are picked up automatically.
- Switch a location to a new scheme with random digits, for example `%GROUPTAG%LTP9%RAND:3%`, while devices that carry a name of the old scheme keep it (see *Keeping existing names* below).

## Name template and placeholders

The name is built from `NameTemplate`. These placeholders are replaced, case-insensitive:

| Placeholder | Replaced by |
|---|---|
| `%GROUPTAG%` (or `%ORDERID%`) | the Autopilot group tag of the device |
| `%GROUPTAG:x%` (or `%ORDERID:x%`) | the first x characters of the group tag, for example `%GROUPTAG:3%` for `BER` from the group tag `BER01`; x is 1 to 14 |
| `%SERIAL%` | the serial number of the Autopilot record |
| `%RAND:x%` | x random digits, for example `%RAND:3%` for three digits (the same syntax as in the naming template of an Autopilot deployment profile) |

Every other character of the template is used as typed, at the start, in the middle or at the end, for example `%GROUPTAG%-%SERIAL%`, `PC-%GROUPTAG%%SERIAL%` or `%GROUPTAG%LTP9%RAND:3%`. `%GROUPTAG%` or `%GROUPTAG:x%` must appear exactly once, because there is nothing else to derive the location from. At least one of `%SERIAL%` and `%RAND:x%` is required and each may appear once: without them all devices of a location would share one name.

### Random digits

The runbook compares the current name of every device with the template on every run. With `%RAND:x%` a current name fits when it matches the template with any digits in the random part, so `BERLTP9518` fits `%GROUPTAG%LTP9%RAND:3%` for a device with group tag `BER`. A device whose Intune name or Autopilot display name already fits keeps it; the Intune name is checked first. New digits are drawn only for a device where neither name fits, and the drawn name is never one that an Intune device or Autopilot record already carries. Because the drawn name is written to the Autopilot record, the next run finds it there and keeps it, also while the Intune rename is still pending.

When two devices fit the template with the same name, for example because a deployment profile with `%RAND:x%` drew the same digits twice, only one of them keeps it: the device that carries the name in Intune, otherwise the first by group tag and serial number. The other devices get newly drawn digits.

A dry run stores nothing, so every dry run shows newly drawn digits for the devices that would change. When all numbers of a location are taken, for example 100 devices with `%RAND:2%`, the remaining devices are skipped with the reason `NoFreeName`; choose enough digits for the number of devices per location.

Group tag and serial number are cleaned before they are inserted: characters other than letters, digits and hyphens are removed, so a group tag `SITE_01` becomes `SITE01` and a serial number `VMware-42 1a 2b` becomes `VMware-421a2b`. Repeated hyphens are collapsed into one, and hyphens at the start or end of a cleaned value or of the shortened serial number are dropped, so the virtual machine serial number `1234-5678-9012-3456-7890-1234-56` with the template `%GROUPTAG%-%SERIAL%` and group tag `SITE01` becomes `SITE01-1234-56` and not `SITE01--1234-56`. `%GROUPTAG:x%` counts the characters of the cleaned group tag; a group tag with x characters or fewer is used whole, and a hyphen at the end of the shortened group tag is dropped, so `%GROUPTAG:4%` turns `BER-SALES` into `BER` and `HH` into `HH`. The finished name must follow the Windows computer name rules: 15 characters at most, letters, digits and hyphens only, starting and ending with a letter or digit, not digits only. A device whose name would break these rules is reported and skipped.

When the assembled name is longer than 15 characters, only the serial number is shortened; the template text, the group tag (as far as `%GROUPTAG:x%` lets it through) and the random digits stay intact. A template without `%SERIAL%` whose name would be longer than 15 characters for a group tag is skipped for those devices with the reason `NameTooLong`. `SerialTruncation` decides which end of the serial number survives:

| Serial number | `%GROUPTAG%-%SERIAL%` with tag `SITE01` | Keep the end | Keep the start |
|---|---|---|---|
| `7ABCD12` (7 characters) | fits | `SITE01-7ABCD12` | `SITE01-7ABCD12` |
| `5CD1234ABC` (10 characters) | 17 characters, two too many | `SITE01-D1234ABC` | `SITE01-5CD1234A` |
| `012345678901` (12 characters) | 19 characters | `SITE01-45678901` | `SITE01-01234567` |

The `%SERIAL%` macro of an Autopilot deployment profile truncates the serial number from the beginning as well, so the default *Keep the end of the serial number* reproduces the names that devices deployed with such a profile already have. Choose *Keep the start of the serial number* only when an existing naming scheme requires it.

## Keeping existing names

*Keep names matching* (`KeepNamePattern`) protects devices that already carry a name of an earlier scheme. Without it, every device whose name does not fit the template is renamed, which after a change from `%GROUPTAG%LTP7%RAND:3%` to `%GROUPTAG%LTP9%RAND:3%` would rename every existing device of the location. The value is a comma-separated list of patterns: `*` stands for any characters, `%GROUPTAG%` (or `%ORDERID%`) for the cleaned group tag of the device and `%GROUPTAG:x%` for its first x characters, with the same rules as in the template. The x of a pattern does not have to match the template, so with group tag `BER01` the pattern `%GROUPTAG:3%LTP*` keeps `BERLTP7234` under any template. A pattern covers the whole name, case-insensitive, so end it with `*` to allow anything after the fixed part.

A device keeps its current name when its Intune name, or else its Autopilot display name, matches one of the patterns and is a valid computer name. This also applies when no valid name can be built from the template for that device, for example because of a placeholder serial number. The device is not renamed in Intune. Its Autopilot record is set to the kept name if it differs, so the device gets the same name again after a reset.

A name protected by a pattern is never taken away. It wins over a device that only fits the template with the same name, and when several protected devices carry the same name, all of them are skipped with the reason `NameCollision` and have to be resolved by hand.

| Name template | Keep names matching | Device with group tag `BER` | Result |
|---|---|---|---|
| `%GROUPTAG%LTP9%RAND:3%` | `%GROUPTAG%LTP*` | Intune name `BERLTP7234` | keeps `BERLTP7234` |
| `%GROUPTAG%LTP9%RAND:3%` | `%GROUPTAG%LTP*` | Intune name `DESKTOP-4F2K9QX` | renamed, for example to `BERLTP9518` |
| `%GROUPTAG%LTP9%RAND:3%` | `%GROUPTAG%LTP*` | not enrolled, no Autopilot name | Autopilot name set, for example to `BERLTP9062` |
| `%GROUPTAG%LTP9%RAND:3%` | `%GROUPTAG%*` | Intune name `BER-PC-0815` | keeps `BER-PC-0815` |
| `%GROUPTAG%LTP9%RAND:3%` | `%GROUPTAG%*` | Intune name `HAMLTP7234` | renamed, the name belongs to another location |

The last row shows why the group tag placeholder is useful: a device that moved to another location no longer matches and gets a name of its new location. The Output Data summary counts the devices that kept their name through a pattern. To use different templates per location, schedule the runbook once per template with a matching *Group tag filter*.

## Which devices are changed and which are skipped

Only Autopilot devices with a group tag are considered; `GroupTagFilter` narrows them further (comma-separated list, exact match, `*` as wildcard, for example `SITE1*` for every location whose tag starts with SITE1). `GroupTagExcludeFilter` removes devices from that scope with the same syntax and is applied after the group tag filter, for example `MTR,SHARED,KIOSK*` to leave meeting room, shared and kiosk devices alone. The expected name of a device in scope is its current Intune name or Autopilot display name when one of them fits the template or a keep pattern, otherwise the name built from the template. The runbook compares the expected name with two places:

- The display name of the Autopilot record. It is updated whenever it differs, also for devices that are not enrolled yet and independent of *Rename enrolled devices*. Autopilot uses this name as the computer name at the next deployment of an Entra joined device. For a device that is already running, the field has no effect until the device is reset, so the Autopilot list may show the target name while Intune still shows the old one.
- The device name in Intune, if the device is enrolled. When it differs and *Rename enrolled devices* is on, the runbook queues the Intune rename action. The device picks the new name up at its next check-in and applies it after a restart.

The Output Data tab of the job shows up to four tables: *Summary* with the counters of the run, *Planned changes (dry run)* or *Applied changes* with every device that gets at least one write (the new name and the action per side), *Skipped devices* with every device in scope that was not changed and the governing reason, and *Devices already named* with the devices where nothing was left to do. A table without rows is left out. The action columns use these values:

| Value | Meaning |
|---|---|
| `AlreadyNamed` | The name already matches; nothing to do. |
| `RenameQueued` / `Updated` | The Intune rename was queued / the Autopilot record was updated. In a dry run the values read `WouldRenameQueue` / `WouldUpdate`. |
| `RenamePending` | An Intune rename is still pending or active from an earlier run; it is not queued again. |
| `NotEnrolled` | The device has no Intune record; only the Autopilot record is maintained. |
| `RenameDisabled` | *Rename enrolled devices* is off; the Intune name is left alone. |
| `NotCompanyOwned` | Intune only renames corporate-owned devices. |
| `NotEntraJoined` | Hybrid joined or Entra registered devices cannot be renamed through Intune; hybrid joined devices get their name from the domain join profile. |
| `NameInUseByOtherDevice` | Another Intune device already carries the expected name; renaming would create a duplicate. This usually resolves itself once the other device has been renamed. |
| `RenameFailed` / `UpdateFailed` | The Graph call failed; the error is in the job log. |
| `MaxChangesReached` | *Maximum changes per run* was reached before this device; it is processed in a later run. |

The `Reason` column of the skipped devices names the problem when no valid name could be built: `GroupTagUnusable` or `SerialUnusable` (nothing left after cleaning), `NameTooLong` (template text and group tag alone already fill 15 characters), `NameInvalid` (the finished name breaks the computer name rules, for example digits only), `NoFreeName` (every number of `%RAND:x%` is taken for this location) and `NameCollision` (two or more Autopilot records would get the same name, for example placeholder serial numbers such as `Default string` or a collision after truncation). None of these devices is changed. For a device with a valid name the column repeats the action that blocked the change, for example `NotEntraJoined` or `MaxChangesReached`.

## Interplay with Dedup Device Names

**Dedup Device Names (Scheduled)** copies the current Intune name of every device with a unique name into its Autopilot record. When both runbooks are scheduled for Windows devices, the Autopilot display name of a device that this runbook cannot rename (hybrid joined, personal, pending rename, name collision, rename disabled) is written back and forth between the two. Run **Dedup Device Names** with the operating system filter *macOS only* or *Other* once this runbook manages the Windows names, or accept the alternating field for those devices. Devices renamed by this runbook never produce duplicates, because a name collision is detected before anything is written.

## Recommended first run

1. Run with *Dry run* on (the default) and *Group tag filter* set to a single location, for example `SITE01`. Put device types that must keep their names into *Exclude group tags*, for example `MTR,SHARED,KIOSK`. Review the tables in the Output Data tab: the planned changes with their new names, the truncation of long serial numbers and the skipped devices with their reasons.
2. Widen the filter, for example to `SITE1*`, still as a dry run, and check that devices deployed with the previous profile templates show `AlreadyNamed`.
3. Switch *Dry run* off with *Maximum changes per run* set to a manageable number such as 50, so that renames of already enrolled devices arrive in waves. Renamed devices need a restart to complete the rename.
4. Remove the limit and the filter and schedule the runbook, for example daily.

## Behaviour

- The Intune rename action does not restart the device. The new name is applied at the next check-in and becomes effective after the next restart; until then Intune still shows the old name and the runbook reports the rename as pending.
- The Autopilot device name applies to Entra joined deployments only. Hybrid joined devices are named by the domain join profile, and Autopilot device preparation does not use Autopilot device identities at all.
- A rename that failed on the device is queued again on the next run.
- Autopilot display name changes made via `updateDeviceProperties` take effect at the next device sync and may not be reflected in the portal immediately.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-report-devices-low-diskspace-(scheduled)'></a>

### Report Devices Low Diskspace (Scheduled)
#### Report devices that are running out of disk space

#### Description

Lists Intune devices whose free disk space is below a limit, either a fixed number of gigabytes or a percentage of the disk. Each device is rated Warning or Critical depending on how far below it is. The list can be narrowed by platform, manufacturer and model. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Report Devices Low Diskspace_Scheduled

## Common use cases

- Recurring disk space monitoring across the managed device fleet
- Finding devices that are likely to fail feature updates or app deployments because of insufficient free space
- Preparing targeted user communication or cleanup campaigns, for example with **Notify Users About Low Diskspace**
- Checking a specific hardware generation via the manufacturer and model filters

## Data freshness and limitations

The free and total disk space values are read from the Intune hardware inventory of each managed device. This inventory is refreshed with the regular device check-in, so the report describes the state of the last successful inventory rather than the current state of the device. Use the **Last Sync** column of the report to judge how up to date an individual row is.

Devices that report a total disk size of zero bytes have no usable storage inventory. This is common for Android Enterprise work profiles and also happens on devices that have not completed an inventory yet. Such devices are excluded from the evaluation instead of being reported as "0 GB free", and their number is shown in the console output and in the email summary.

This report deliberately lists devices regardless of how old their inventory is, so that a device which stopped checking in still shows up. Its user-facing counterpart **Notify Users About Low Diskspace** does the opposite: it skips devices whose last Intune sync is older than its `MaxInventoryAgeDays` setting, so that nobody is asked to free up space based on outdated numbers. Both runbooks apply the same threshold and the same Critical/Warning rating, so a device is rated identically in both - but this report can list more devices than the notification runbook writes to. The difference is exactly the devices with a stale inventory, and the notification runbook reports their number in its own output.

Windows and macOS are included by default, iOS/iPadOS and Android are not. The default threshold of 20 GB is dimensioned for desktop disks and would report a large number of perfectly healthy mobile devices. When you enable the mobile platforms, the percentage based threshold (`ThresholdType` = *Free space below a percentage of the disk size*) usually gives more meaningful results.

## Threshold and severity

`ThresholdType` selects whether a device is reported based on a fixed amount of free space (`FreeSpaceThresholdGB`) or based on the share of free space relative to its disk size (`FreeSpacePercentThreshold`). Only the field belonging to the selected type is shown in the portal.

Every reported device is rated: devices below half of the configured threshold are marked as **Critical**, all other reported devices as **Warning**. In the Output Data tab each rating has its own table (*Critical devices*, *Warning devices*, worst devices first); in the Excel workbook the ratings are highlighted in red and yellow.

## Report delivery

Every run writes a **Summary** table and the device tables per rating to the Output Data tab of the RealmJoin portal, where each table can also be exported to Excel. Report files (CSV and/or Excel workbook) are only generated when the **Report delivery** option includes an email or a download link. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission). A failed upload is reported as a warning and does not stop the email delivery.

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

When no device is below the threshold, no report file is created; a selected email delivery still sends a short confirmation without attachments.

## Setup regarding email sending

Sending an email report is optional and only happens when the **Report delivery** option includes an email; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-report-devices-without-primary-user-(scheduled)'></a>

### Report Devices Without Primary User (Scheduled)
#### Report Intune devices without a primary user

#### Description

Lists all Intune managed devices that have no primary user, with object ID, device ID, name, operating system and last sync, so shared or orphaned devices can be reviewed. The list can be limited by platform. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Report Devices Without Primary User_Scheduled

## Report delivery

Every run lists the devices without a primary user in the Output Data tab of the RealmJoin portal, together with a summary per platform; each table can be exported to Excel there. Report files (CSV and/or Excel workbook) are only generated when the **Report delivery** option includes an email or a download link. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

When no device without a primary user is found, no report file is created; a selected email delivery still sends a short confirmation without attachments.

## Setup regarding email sending

Sending an email report is optional and only happens when the **Report delivery** option includes an email; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-report-primary-user-mismatch-(scheduled)'></a>

### Report Primary User Mismatch (Scheduled)
#### Compare primary users and logons between Intune and RealmJoin

#### Description

Compares, for Windows devices, the primary user recorded in Intune with the one recorded in RealmJoin and lists every device where they differ. It also checks who actually logs on to each device, using the logons Intune and the RealmJoin agent recorded, and lists devices whose primary user no longer does. Which categories are listed is set in the runbook customization. Only devices that synced with Intune recently are considered. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Report Primary User Mismatch_Scheduled

## How it works

The runbook reads two lists and matches them by the Entra device ID (with the Intune device ID as fallback):

- **Intune**: all Windows devices that completed a sync within the last *Intune last sync within (days)*, with their primary user and the logons Intune recorded on the device. Devices that stopped syncing with Intune are left out on purpose; they belong in the **Report Stale Devices (Scheduled)** runbook.
- **RealmJoin**: the device list of the RealmJoin customer API. For every device it carries the users the RealmJoin agent has reported as signed in, each with a *last seen* timestamp, and which of them RealmJoin treats as the primary user.

For every device the runbook answers two questions: do the primary users agree, and does the primary user still log on? Each answer is a category; a device can be in several. Whether the RealmJoin agent itself still reports is a different question and answered by the **Report RealmJoin Agent Contact (Scheduled)** runbook.

## Categories

| Category | Meaning |
| --- | --- |
| `Mismatch` | The Intune primary user and the RealmJoin primary user differ. |
| `PrimaryUserDeleted` | The Intune primary user was deleted from Entra ID. Intune then writes the user's object id in front of the user principal name; the runbook recognizes this and does not count it as a mismatch. |
| `PrimaryUserNotLoggingOn` | Someone else logged on to the device, and the primary user did not within *Primary user must have logged on within (days)*. The device is probably used by a different person than the one recorded. |
| `MissingInRealmJoin` | The device exists in Intune but RealmJoin does not know it, or knows it without a primary user. |
| `MissingInIntune` | RealmJoin knows the device but it did not sync with Intune within the sync window. |

Which categories are listed is set in the runbook customization; by default only `Mismatch` is on. Every category has its own table in the Output Data tab of the run, with the columns that explain the finding. The report files hold one row per device in the enabled categories with all columns, including a `Findings` column that names every category the device is in.

### Where the logons come from

Two sources are combined:

- **Intune** records the most recent logons on a device with the user's object id and a timestamp. The runbook resolves the ids to user principal names; a user that no longer exists is shown as deleted.
- **The RealmJoin agent** runs in the context of the signed-in user and reports to RealmJoin every 15 minutes while someone is signed in. Every report updates the *last seen* of that user on that device, so the RealmJoin users of a device are the people the agent saw signed in, each with their last time.

The primary user counts as logging on when either source saw them within the logon window. `PrimaryUserNotLoggingOn` needs both: someone else was seen, and the primary user was not within the window. A device on which nobody was seen at all is shown as `Unknown` in the `PrimaryUserLogon` column and is never counted as not logging on.

Shared devices where several people log on by design produce this finding for their primary user; exclude them with *Exclude devices from group*.

### Device scope

*Include devices from group* limits the comparison to the devices in that Entra ID group, *Exclude devices from group* skips the devices of a group. Both are optional and can be combined; a filter applies as soon as its group is selected.

## Enabling categories

The category switches are hidden in the portal and set in the runbook customization, so a schedule always reports the same set. A customization that enables the logon check in addition to the mismatches:

```json
"rjgit-org_devices_report-primary-user-mismatch_scheduled": {
    "parameters": {
        "IncludeMismatches": {
            "Default": true
        },
        "IncludePrimaryUserDeleted": {
            "Default": true
        },
        "IncludePrimaryUserNotLoggingOn": {
            "Default": true
        },
        "PrimaryUserLogonDays": {
            "Default": 30
        }
    }
}
```

See the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization) for the syntax.

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal, where each table can also be exported to Excel. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

## Result without findings

No email is sent and no file is created when no device falls into an enabled category. A run without findings completes normally and is not an error; the Output Data tab still shows the summary.

## Setup regarding RealmJoin API credentials

The runbook queries the RealmJoin customer API and needs a dedicated credential stored in the Azure Automation Account. The same credential serves every runbook that uses the API, so this is a one-time setup per Automation Account.

1. **Get API credentials** - If you do not yet have RealmJoin API credentials, request them at support@realmjoin.com. The username has the form `t-<tenant id>`, the password is the API secret. A portal login does not work here.
2. **Ask for the device users feature** - The device list of the customer API is a feature RealmJoin enables per tenant. Ask support to enable it together with the credentials; without it the API answers with HTTP 403 and the runbook stops with that message.
3. **Open the Automation Account** - In the Azure portal, open the Automation Account used for runbooks.
4. **Go to Shared Resources > Credentials** - In the left menu under *Shared Resources*, click *Credentials*.
5. **Add a new credential** - Click *Add a credential*.
6. **Name it exactly `RJAPI`** - The runbook looks up this name; any other name fails the credential lookup.
7. **Enter the API username and secret** - Use the values from step 1.
8. **Save** - Click *Create* and run the runbook again.

The API allows 30 requests per minute per tenant and answers with HTTP 429 beyond that. The runbook needs one request per run and repeats a throttled request after a short delay, up to five times, before it gives up.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

This process is described in detail in the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings).

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Notes and limitations

- Only Windows devices are compared: the RealmJoin agent runs on Windows, so RealmJoin has no primary user or logon data for other platforms.
- The report is a snapshot per run. It does not keep the previous run and therefore does not report that a primary user *changed* between two runs; compare two report files for that.
- The logons Intune records cover the most recent logons only, and the RealmJoin agent only sees users who were signed in while it ran. A user who logs on rarely can therefore show up as not logging on.
- The primary user shown for RealmJoin is the one RealmJoin determined from the agent reports; it is not the Entra ID registered owner of the device.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-report-realmjoin-agent-contact-(scheduled)'></a>

### Report Realmjoin Agent Contact (Scheduled)
#### Report devices whose RealmJoin agent stopped reporting

#### Description

Compares, for Windows devices, when RealmJoin last saw the device with when it last synced with Intune. A device that Intune saw well after RealmJoin last did points to a RealmJoin agent that is missing, blocked or broken. Devices RealmJoin has never seen and devices known to only one side can be listed as well. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Report Realmjoin Agent Contact_Scheduled

## How it works

The runbook reads two lists and matches them by the Entra device ID (with the Intune device ID as fallback):

- **Intune**: all Windows devices that completed a sync within the last *Intune last sync within (days)*. Devices that stopped syncing with Intune are left out on purpose; they belong in the **Report Stale Devices (Scheduled)** runbook.
- **RealmJoin**: the device list of the RealmJoin customer API. For every device it carries the users the RealmJoin agent has reported as signed in, each with a *last seen* timestamp. RealmJoin writes the same timestamp to the user and to the device with every agent report, so the newest of these values is the device's last agent contact.

For each Intune device the runbook calculates the **gap**: how many days Intune kept seeing the device after the RealmJoin agent last reported. Every device gets one status:

| Status | Meaning |
| --- | --- |
| `InSync` | The agent reported recently enough; the gap is below the allowed value. |
| `AgentStale` | Intune saw the device at least *Allowed gap to RealmJoin last seen (days)* after the agent last reported. The device was in use while the agent did not report: the agent is missing, blocked by a proxy or firewall, not running or broken. |
| `NeverSeen` | RealmJoin knows the device but the agent has never reported a signed-in user on it, for example a device that was enrolled and never used, or a kiosk. |
| `MissingInRealmJoin` | The device exists in Intune but not in RealmJoin: the agent never registered it. |
| `MissingInIntune` | The device exists in RealmJoin but did not sync with Intune within the sync window. Not available together with a device name prefix, because RealmJoin devices carry no device name to match. |

`AgentStale` is always part of the report. The other categories are switched on with the *Include ...* choices. The Output Data tab of the run shows a summary and one table per category; the report files hold the same rows.

Whether the primary users of a device agree and who logs on to it are different questions; the **Report Primary User Mismatch (Scheduled)** runbook answers them.

### Why the gap and not the age

Comparing the RealmJoin timestamp with today would list every device that is simply switched off, for example during holidays. The gap compares the two sources with each other: a device that Intune has not seen either is not a problem of the RealmJoin agent. Only a device that keeps talking to Intune while RealmJoin hears nothing points to the agent. The default of 14 days matches the point at which the RealmJoin Portal marks a device as stale.

### What the RealmJoin timestamp means

The RealmJoin agent runs in the context of the signed-in user and reports every 15 minutes while someone is signed in. Every report updates the *last seen* of that user on that device and of the device itself. A device without a signed-in user, for example a kiosk device, a shared device without a signed-in account or a device that is only powered on for updates, does not produce a fresh timestamp and can show up as `AgentStale` although the agent is fine. Exclude such devices with *Exclude devices from group*, or raise the allowed gap.

The *Last Seen* column in the RealmJoin Portal is not the same value: the portal shows the newest of the agent contact, the Intune sync and the Entra ID sign-in activity. This report deliberately uses the agent contact only, because that is what tells whether the agent works.

### Plausibility line

The runbook also reads RealmJoin's own client statistics and prints how many clients RealmJoin counts as active. The threshold behind that count is a RealmJoin tenant setting (90 days by default), so the number is usually higher than the number of devices in sync here; a large difference in the other direction means the sync window or the allowed gap is set too tight for the tenant.

## Setup regarding RealmJoin API credentials

The runbook queries the RealmJoin customer API and needs a dedicated credential stored in the Azure Automation Account. The same credential serves every runbook that uses the API, so this is a one-time setup per Automation Account.

1. **Get API credentials** - If you do not yet have RealmJoin API credentials, request them at support@realmjoin.com. The username has the form `t-<tenant id>`, the password is the API secret. A portal login does not work here.
2. **Ask for the device users feature** - The device list of the customer API is a feature RealmJoin enables per tenant. Ask support to enable it together with the credentials; without it the API answers with HTTP 403 and the runbook stops with that message.
3. **Open the Automation Account** - In the Azure portal, open the Automation Account used for runbooks.
4. **Go to Shared Resources > Credentials** - In the left menu under *Shared Resources*, click *Credentials*.
5. **Add a new credential** - Click *Add a credential*.
6. **Name it exactly `RJAPI`** - The runbook looks up this name; any other name fails the credential lookup.
7. **Enter the API username and secret** - Use the values from step 1.
8. **Save** - Click *Create* and run the runbook again.

The API allows 30 requests per minute per tenant and answers with HTTP 429 beyond that. The runbook needs two requests per run and repeats a throttled request after a short delay, up to five times, before it gives up.

## Report delivery

The results always appear as named tables in the Output Data tab of the run in the RealmJoin portal. Report files are only generated when the **Report delivery** option includes an email and/or a download link; *Output Data only* creates no report files. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Scheduling

Run the report weekly. Start with the default of 14 days for the allowed gap and a sync window of 30 days; lower the gap once the list is clean, or raise it when devices with long idle periods keep showing up.

A customization that fixes both values and delivers the report by email:

```json
"rjgit-org_devices_report-realmjoin-agent-contact_scheduled": {
    "parameters": {
        "SyncThresholdDays": {
            "Default": 30
        },
        "AgentContactThresholdDays": {
            "Default": 14
        },
        "EmailTo": {
            "Default": "endpoint-team@contoso.com"
        }
    }
}
```

See the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization) for the syntax.

## Notes and limitations

- Only Windows devices are compared, as the RealmJoin agent runs on Windows.
- The RealmJoin customer API exposes neither the agent version nor the Intune sync time per device; the comparison rests on the agent contact described above.
- The Intune primary user shown in the tables is the user recorded in Intune, not necessarily the user the agent last saw; both are listed for the `AgentStale` rows.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-report-stale-devices-(scheduled)'></a>

### Report Stale Devices (Scheduled)
#### Report devices that have been inactive for too long

#### Description

Lists Intune devices that have not checked in for a given number of days, optionally within a maximum age. The list can be filtered by platform and by group membership of the primary user; the exclude group also skips devices that are members themselves. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Report Stale Devices_Scheduled

## Common use cases

- Regular device inventory audits and compliance reporting
- Identifying devices for retirement or decommissioning
- Security reviews to find potentially lost devices
- Monitoring device health across the organization
- Staged reporting with a maximum inactivity, for example 30 to 60 days and 60 to 90 days
- User scope filtering to focus on specific departments or to exclude service accounts

## Inactivity range

A *Maximum days without activity* only applies when it is above *Days without activity*. A lower or equal value is ignored with a warning, and the report lists all devices inactive for at least *Days without activity*.

## User scope filtering

The runbook can include or exclude devices based on the group membership of their primary user. The filter applies as soon as a group is selected in *Include users from group* or *Exclude users from group*; both can be combined. Members of nested groups count as well.

With an include group, only devices whose primary user is a member are reported; devices without a primary user are left out. The exclude group skips devices whose primary user is a member, and also devices whose Entra ID device object is a member of the group itself, so a device group can be used to leave devices out of the report. If a selected group cannot be read, the run stops with an error instead of reporting an unfiltered list.

Earlier versions asked *Filter by primary user group?* before the group pickers were shown. That choice is gone; schedules created with it keep working, and the groups stored in them now apply directly.

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal, where each table can also be exported to Excel. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

With email delivery selected, an email is also sent when no device is stale; it lists what was checked.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-report-users-with-more-than-5-devices-(scheduled)'></a>

### Report Users With More Than 5-Devices (Scheduled)
#### Report users with more than five registered devices

#### Description

Finds users who have more than five devices registered in Entra ID. The report has a summary and a detailed list of their devices, including whether each device is managed by Intune and compliant. Useful to spot leftover registrations before device limits are hit. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Report Users With More Than 5-Devices_Scheduled

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal, where each table can also be exported to Excel. Email delivery and download link generation are independent and can be combined.

The Output Data tab shows a *Summary* table, the *Users* with more than five devices and their *Devices*. The Excel workbook holds the same two lists on the worksheets *Users* and *Devices*, the CSV export writes them to a summary file and a details file.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

With email delivery selected, an email is also sent when no user has more than five devices.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-report-windows-devices-without-autopilot-(scheduled)'></a>

### Report Windows Devices Without Autopilot (Scheduled)
#### Report Windows devices in Entra ID without an Autopilot record

#### Description

Lists Windows device objects in Entra ID that no Windows Autopilot registration refers to, with their join type. Entra joined objects in the list are often left over from devices that were reset, re-imaged or replaced without cleanup and can be reviewed for deletion. Hybrid joined and Entra registered devices are listed too, but are usually in use. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Devices \ Report Windows Devices Without Autopilot_Scheduled

## Reporting Windows devices without an Autopilot object

This runbook lists every Windows device object in Entra ID and matches it against the Windows Autopilot device identities in Intune. Devices that have no associated Autopilot object (matched via the Autopilot object's `azureActiveDirectoryDeviceId`) are reported with their join type.

The `JoinType` column, the last column of the report, is derived from the device object's `trustType`:

- **Entra joined** (`AzureAd`) - objects without an Autopilot object are typically left over from devices that were reset, re-imaged or replaced without cleanup. These are the clean-up candidates; review them before you delete them.
- **Hybrid joined** (`ServerAd`) - domain joined devices synchronized to Entra ID. They show up whenever no Autopilot object refers to their device object, but are usually in use and not orphaned.
- **Entra registered** (`Workplace`) - personal or BYOD devices registered by a user. They are usually in use and not orphaned.

Do not delete hybrid joined or Entra registered devices because of this report alone.

Every run writes the result as Output Data tables (`Summary` and `Devices`), which can be sorted, filtered and exported in the RealmJoin portal. The **Report delivery** option adds report files on top:

- **Output Data only** - no report files.
- **Also email the report** - the recipient address field (`EmailTo`) is shown and the report is sent via email with the report file(s) attached.
- **Also create a download link** (default) - the report file(s) are uploaded to an Azure Storage Account and a time-limited download link is returned.
- **Also email & download link** - both.

**Report file format** chooses CSV, XLSX or both for the report files.

## Setup regarding the storage account

The CSV report is uploaded to an Azure Storage Account. The target storage account is taken from the shared **RJReport** tenant settings, so it can be configured once and reused across all report runbooks:

- `RJReport.StorageAccount.ResourceGroup`
- `RJReport.StorageAccount.StorageAccountName`
- `RJReport.StorageAccount.SubscriptionId` (optional, recommended; see [Subscription of the Storage Account](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#subscription-of-the-storage-account))
- `RJReport.StorageAccount.LinkExpiryDays` (optional, defaults to 6)

The container name is configured per runbook (parameter `ContainerName`, default `windows-devices-without-autopilot`) and is intentionally not part of the global RJReport settings.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

The managed identity of the Automation Account needs the `Reader and Data Access` role on the storage account.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-devices-sync-device-serialnumbers-to-entraid-(scheduled)'></a>

### Sync Device Serialnumbers To Entraid (Scheduled)
#### Copy Intune serial numbers into an Entra ID extension attribute

#### Description

Writes the serial number of each Intune managed device into one of the extension attributes of its Entra ID device object. That makes the serial number usable in dynamic groups and filters. By default only devices with a missing or different value are updated. A report can be sent by email.

#### Where to find

Org \ Devices \ Sync Device Serialnumbers To Entraid_Scheduled


[Back to Table of Content](#table-of-contents)

 
 

<a name='org'></a>

# Org
<a name='org-general'></a>

## General
<a name='org-general-add-devices-of-users-to-group-(scheduled)'></a>

### Add Devices Of Users To Group (Scheduled)
#### Add the devices of a user group's members to a device group

#### Description

Adds the devices of all users in a user group to a device group on every run, so device-based policies can follow user membership. Devices already in the group are skipped, and nothing is removed.

#### Where to find

Org \ General \ Add Devices Of Users To Group_Scheduled


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-management-partner'></a>

### Add Management Partner
#### List or add a Partner Admin Link (PAL) for the tenant

#### Description

Shows the Partner Admin Links (PAL) that tie the Azure usage of this tenant to a Microsoft partner, or adds a new one with the partner's ID. The link only credits the partner for the Azure consumption it manages.

#### Where to find

Org \ General \ Add Management Partner


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-microsoft-store-app-logos'></a>

### Add Microsoft Store App Logos
#### Add missing logos to Microsoft Store apps in Intune

#### Description

Fetches the icon from the Microsoft Store for every Microsoft Store app (new) in Intune that has no logo yet and sets it. Apps that already have a logo are skipped, and the result shows how many were updated.

#### Where to find

Org \ General \ Add Microsoft Store App Logos


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-office365-group'></a>

### Add Office365 Group
#### Create a Microsoft 365 group, optionally with a team

#### Description

Creates a Microsoft 365 group with its SharePoint site and, on request, turns it into a Microsoft Teams team. Visibility, mail and security settings and up to two owners can be set. A team without an owner gets the caller as owner.

#### Where to find

Org \ General \ Add Office365 Group


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-or-remove-safelinks-exclusion'></a>

### Add Or Remove SafeLinks Exclusion
#### Allow a URL pattern in a Safe Links policy or remove it

#### Description

Adds a URL pattern to the exclusions of a Microsoft Defender Safe Links policy so links matching it are no longer rewritten, or removes such an exclusion. It can also list the existing policies with their settings, and create a policy with its assignment group when the requested one does not exist.

#### Where to find

Org \ General \ Add Or Remove SafeLinks Exclusion


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-or-remove-smartscreen-exclusion'></a>

### Add Or Remove Smartscreen Exclusion
#### Allow, warn or block a URL in Defender SmartScreen

#### Description

Manages URL indicators in Microsoft Defender for Endpoint, which SmartScreen uses to allow, audit, warn about or block a domain. Lists the existing indicators, adds one for a domain, or removes all indicators for it.

#### Where to find

Org \ General \ Add Or Remove Smartscreen Exclusion


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-or-remove-trusted-site'></a>

### Add Or Remove Trusted Site
#### Add a URL to the Intune trusted sites list or remove it

#### Description

Adds a URL to the site-to-zone assignment list of a Windows configuration policy in Intune, or removes it again. That list puts a URL into an Internet Explorer security zone such as Trusted sites. It can also list all trusted sites policies with their entries.

#### Where to find

Org \ General \ Add Or Remove Trusted Site

## Implementation notes

The runbook decrypts the `omaSettings` of the custom configuration policy using the approach described in [this call4cloud article](https://call4cloud.nl/2021/09/the-isencrypted-with-steve-zissou/). This currently requires the Microsoft Graph beta endpoint.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-primary-users-of-devices-to-group-(scheduled)'></a>

### Add Primary Users Of Devices To Group (Scheduled)
#### Keep a group in sync with the primary users of Intune devices

#### Description

Collects the primary users of all Intune devices of the chosen platforms and keeps an Entra ID group in sync with them. Users without a matching device are removed unless removal is turned off. An include group limits which users are eligible, an exclude group blocks users. A report-only mode previews the changes by email without applying anything.

#### Where to find

Org \ General \ Add Primary Users Of Devices To Group_Scheduled

## Common use cases

- Keeping a distribution or Conditional Access target group aligned with "who currently has a managed device", filtered by platform, by an advanced OData filter or by an include/exclude group scope.
- Validating a new or changed filter or scope before it is allowed to write to a production group.

A daily schedule is recommended.

## Report-only mode for pilots and testing

Enable `ReportOnly` to compute the same add/remove diff a real run would produce, without applying any change to the group. Instead, a Markdown preview email listing the affected users by UPN is sent to `EmailTo`: each list (would be added, would be removed) shows at most 10 users in the mail body, with a "... and N more" pointer when a list is longer, and the complete lists are attached as report file(s) in the format chosen by `ReportFileFormat`. Run once in this mode after changing the platform selection, `AdvancedFilter` or the include/exclude groups, review the preview, then disable `ReportOnly` to let the sync apply.

## Parameter interactions

- `AdvancedFilter`, when set, replaces the Windows/macOS/iOS/Android platform selection entirely rather than combining with it.
- `RemoveUsersWhenNoDeviceMatch` controls both the real run and the `ReportOnly` preview: when disabled, no users are removed in either case, so the preview always reflects what a real run would do.

## Setup regarding email sending

Sending an email report is optional and only happens when the `ReportOnly` option is enabled; a recipient (`EmailTo`) is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-security-group'></a>

### Add Security Group
#### Create a security group in Entra ID

#### Description

Creates a security group in Entra ID with assigned membership, so it can be used for permissions and access assignments. Names that contain a blocked word or are already in use are rejected. An owner can be set right away.

#### Where to find

Org \ General \ Add Security Group


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-user'></a>

### Add User
#### Create a new user account in Entra ID

#### Description

Creates a cloud user in Entra ID with the usual profile details such as name, company, job title, manager, sponsors and address. Sign-in name, alias and display name are derived from the name when left empty, and a start password is generated when none is given. Optionally the user gets a license group, further groups and an Exchange Online archive mailbox.

#### Where to find

Org \ General \ Add User

## Offer locations and companies as templates

Address fields and company are free text by default. With runbook customization templates the operator picks an office location, which fills in and locks the address block, and a company from a list. The example below defines such templates and binds them to the runbook's fields:

```json
{
    "Templates": {
        "Options": [
            {
                "$id": "LocationOptions",
                "$values": [
                    {
                        "Display": "DE-OF",
                        "Customization": {
                            "Default": {
                                "StreetAddress": "Kaiserstraße 39",
                                "PostalCode": "63065",
                                "City": "Offenbach",
                                "Country": "Germany"
                            }
                        }
                    },
                    {
                        "Display": "DE-DEG",
                        "Customization": {
                            "Default": {
                                "StreetAddress": "Lateinschulgassse 24-26",
                                "PostalCode": "94469",
                                "City": "Deggendorf",
                                "Country": "Germany"
                            }
                        }
                    },
                    {
                        "Display": "DE-HH",
                        "Customization": {
                            "Default": {
                                "StreetAddress": "Hans-Henny-Jahnn-Weg 53",
                                "PostalCode": "22085",
                                "City": "Hamburg",
                                "Country": "Germany"
                            }
                        }
                    },
                    {
                        "Display": "FI-HS",
                        "Customization": {
                            "Default": {
                                "StreetAddress": "Somewhere 42",
                                "PostalCode": "12345",
                                "City": "Helsinki",
                                "Country": "Finland"
                            }
                        }
                    }
                ]
            },
            {
                "$id": "CompanyOptions",
                "$values": [
                    {
                        "Id": "gkg",
                        "Display": "glueckkanja-gab",
                        "Value": "glueckkanja-gab AG"
                    },
                    {
                        "Id": "pp",
                        "Display": "PrimePulse",
                        "Value": "PrimePulse AG"
                    }
                ]
            }
        ]
    },
    "Runbooks": {
        "rjgit-org_general_add-user": {
            "ParameterList": [
                {
                    "DisplayName": "Office Location",
                    "DisplayAfter": "CompanyName",
                    "Select": {
                        "Options": {
                            "$ref": "LocationOptions"
                        }
                    }
                },
                {
                    "Name": "CompanyName",
                    "Select": {
                        "Options": {
                            "$ref": "CompanyOptions"
                        },
                        "AllowEdit": false
                    }
                }
            ],
            "ReadOnly": [
                "StreetAddress",
                "PostalCode",
                "City",
                "Country"
            ]
        }
    }
}
```

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-add-viva-engange-community'></a>

### Add Viva Engange Community
#### Create a Viva Engage community with owners

#### Description

Creates a Viva Engage (Yammer) community with the given name, visibility and directory listing, and adds the named owners. The API user that creates the community can be removed from the resulting Microsoft 365 group once another owner exists.

#### Where to find

Org \ General \ Add Viva Engange Community


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-assign-groups-by-template-(scheduled)'></a>

### Assign Groups By Template (Scheduled)
#### Add the users of a group to a predefined set of groups

#### Description

Adds every user of a source group to the target groups of a template, on a schedule, so a whole population gets the same group set. Users in an exclusion group are skipped. The templates are defined in the runbook customization.

#### Where to find

Org \ General \ Assign Groups By Template_Scheduled

## Define the templates via runbook customization

The templates decide which target groups the users of the source group join. Each template presets the group list (`GroupsString`) and whether that list holds object IDs (`UseDisplaynames` = `false`) or display names (`true`).

```json
{
    "Templates": {
        "Options": [
            {
                "$id": "GroupsTemplates",
                "$values": [
                    {
                        "Display": "Template 1 (UseDisplaynames=false)",
                        "Customization": {
                            "Default": {
                                "GroupsString": "c1f8e69f-e6c0-4e7e-b49d-241046958aa3,98c19df0-0bc1-4236-92b9-12559e1127d3",
                                "UseDisplaynames": false
                            }
                        }
                    },
                    {
                        "Display": "Template 2 (UseDisplaynames=true)",
                        "Customization": {
                            "Default": {
                                "GroupsString": "app - Microsoft VC Redistributable 2013,app - VLC Player",
                                "UseDisplaynames": true
                            }
                        }
                    }
                ]
            }
        ]
    },
    "Runbooks": {
        "rjgit-org_general_assign-groups-by-template_scheduled": {
            "ParameterList": [
                {
                    "Name": "GroupsTemplate",
                    "Select": {
                        "Options": {
                            "$ref": "GroupsTemplates"
                        }
                    }
                },
                {
                    "Name": "UseDisplaynames",
                    "Default": false
                }
            ]
        }
    }
}
```

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-bulk-delete-devices-from-autopilot'></a>

### Bulk Delete Devices From Autopilot
#### Delete several Autopilot registrations by serial number

#### Description

Removes the Windows Autopilot registrations of the devices with the given serial numbers, for example before a device is handed to another tenant or disposed of. Serial numbers that are not found are reported and skipped.

#### Where to find

Org \ General \ Bulk Delete Devices From Autopilot


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-bulk-retire-devices-from-intune'></a>

### Bulk Retire Devices From Intune
#### Retire several Intune devices by serial number

#### Description

Retires the Intune devices with the given serial numbers. A retire removes company data and management from each device but leaves personal data in place. Serial numbers that are not found are reported and skipped.

#### Where to find

Org \ General \ Bulk Retire Devices From Intune


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-check-aad-sync-status-(scheduled)'></a>

### Check Aad Sync Status (Scheduled)
#### Check the last Entra Connect sync and alert when it is off

#### Description

Checks whether directory synchronization from on-premises Active Directory is enabled in the tenant. If it is not, an alert email is sent.

#### Where to find

Org \ General \ Check Aad Sync Status_Scheduled


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-check-assignments-of-devices'></a>

### Check Assignments Of Devices
#### Show which Intune policies and apps target given devices

#### Description

Lists the Intune policies, and optionally the apps, that apply to one or more devices by resolving the devices' group memberships and matching them against the assignments. Nothing is changed.

#### Where to find

Org \ General \ Check Assignments Of Devices


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-check-assignments-of-groups'></a>

### Check Assignments Of Groups
#### Show which Intune policies and apps target given groups

#### Description

Lists the Intune policies, and optionally the apps, that are assigned to one or more groups. Nothing is changed.

#### Where to find

Org \ General \ Check Assignments Of Groups


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-check-assignments-of-users'></a>

### Check Assignments Of Users
#### Show which Intune policies and apps target given users

#### Description

Lists the Intune policies, and optionally the apps, that apply to one or more users by resolving their group memberships, nested groups included, and matching them against the assignments. Nothing is changed.

#### Where to find

Org \ General \ Check Assignments Of Users


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-check-autopilot-serialnumbers'></a>

### Check Autopilot Serialnumbers
#### Check which serial numbers are registered in Autopilot

#### Description

Checks for a list of serial numbers whether a Windows Autopilot registration exists and reports which were found and which are missing. Nothing is changed.

#### Where to find

Org \ General \ Check Autopilot Serialnumbers


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-check-device-onboarding-exclusion-(scheduled)'></a>

### Check Device Onboarding Exclusion (Scheduled)
#### Keep unenrolled Autopilot devices in a compliance exclusion group

#### Description

Puts Windows Autopilot devices that are not yet enrolled in Intune, plus devices enrolled only recently, into an exclusion group. Once they are past that grace period, they are taken out again. Devices in the group can get a longer compliance grace period after enrollment.

#### Where to find

Org \ General \ Check Device Onboarding Exclusion_Scheduled


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-enrolled-devices-report-(scheduled)'></a>

### Enrolled Devices Report (Scheduled)
#### Report recent first-time enrollments of Windows Autopilot devices

#### Description

Lists Windows devices registered in Autopilot that enrolled for the first time within the chosen number of weeks. They are grouped by an attribute of your choice, such as country or department, so you can see where new devices show up. iOS, Android and macOS devices and Windows devices enrolled without Autopilot are not included. The report can be exported as CSV to an Azure Storage account and downloaded from there.

#### Where to find

Org \ General \ Enrolled Devices Report_Scheduled

## Which devices are included

The report starts from the Windows Autopilot device identities in Intune, so it lists only Windows devices registered in Autopilot. iOS, Android and macOS devices and Windows devices enrolled without Autopilot are not included, even when they enrolled within the time range.

- **Date of Autopilot profile assignment** counts a device from the day its Autopilot profile was assigned.
- **Date of Intune enrollment** counts a device from the day it enrolled in Intune. An Autopilot device without an Intune object is not listed.

The date column follows the chosen criterion: `APAssignmentDate` for the date of Autopilot profile assignment, `IntuneEnrolledDate` for the date of Intune enrollment. Within each group the devices are sorted by this date.

## Attribute to group by

The attribute is a property of the object chosen under **Group by data from**, for example `country` or `department` of the Entra ID user, `manufacturer` of the Intune device or `groupTag` of the Autopilot device. It must not be empty, and `apDevice`, `intuneDevice`, `APAssignmentDate` and `IntuneEnrolledDate` are names the report uses itself. With one of these values the run stops with an error before it reads any data. An attribute named like one of the fixed columns `Serial`, `User` or `Model`, for example `model` of the Entra ID or Intune device, is shown in a column of its own named `<attribute> (group)`, so the report keeps both values.

## Failed lookups

For every device the runbook reads the Intune device and, depending on the grouping, the Entra ID user or device. A device or user that does not exist counts as not enrolled or leaves the attribute empty. Any other error, such as a missing Graph permission (403 Forbidden) or a service error, is counted: the report is still created, uploaded and shown as Output Data, but it may miss devices or have empty columns, so the run then ends as failed with the number of failed lookups and the first error.

## Configure the storage account for the CSV export

The CSV export uploads the report to an existing Azure Storage account and returns a download link. The runbook creates the container when it is missing, but not the storage account. The managed identity of the Automation Account needs the `Reader and Data Access` role on the storage account.

Configure the storage account in the tenant settings under `RJReport.StorageAccount`, the same settings all report runbooks use (see [Runbook report settings](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings)). `LinkExpiryDays` sets how many days the download link stays valid; without it, the link expires after 6 days. `SubscriptionId` is optional, but recommended: it makes sure the upload uses the subscription that contains the storage account (see [Subscription of the Storage Account](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#subscription-of-the-storage-account)).

```json
{
  "Settings": {
    "RJReport": {
      "StorageAccount": {
        "ResourceGroup": "rj-test-runbooks-01",
        "StorageAccountName": "rjrbexports01",
        "SubscriptionId": "00000000-0000-0000-0000-000000000000",
        "LinkExpiryDays": 6
      }
    }
  }
}
```

The runbook-specific settings `EnrolledDevicesReport.ResourceGroup` and `EnrolledDevicesReport.StorageAccount.Name` are still read and take precedence over `RJReport.StorageAccount`. `EnrolledDevicesReport.StorageAccount.Location` and `EnrolledDevicesReport.StorageAccount.Sku` are no longer needed and are ignored. The container name is taken from `EnrolledDevicesReport.Container`; without it, the runbook uses `enrolled-devices-<weeks>w-<date>`.

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-export-all-autopilot-devices'></a>

### Export All Autopilot Devices
#### List or export all Windows Autopilot devices

#### Description

Lists every Windows Autopilot registration with its details in the Output Data tables of the run. The list can also be exported as a CSV file to an Azure Storage account with a time-limited download link. Nothing is changed.

#### Where to find

Org \ General \ Export All Autopilot Devices


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-export-all-intune-devices'></a>

### Export All Intune Devices
#### Export all Intune devices with their primary users' usage location

#### Description

Exports every Intune managed device together with details of its primary user, such as the usage location, as a CSV file to an Azure Storage account. Optionally only devices whose primary user is in a given group are exported. Nothing is changed.

#### Where to find

Org \ General \ Export All Intune Devices


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-export-cloudpc-usage-(scheduled)'></a>

### Export Cloudpc Usage (Scheduled)
#### Write daily Windows 365 usage data to an Azure table

#### Description

Collects how the Windows 365 Cloud PCs were used, based on the remote connection reports of the chosen number of past days. The figures are written to an Azure Table so they can be tracked over time. The table is created when missing, and records for the same day are updated rather than duplicated.

#### Where to find

Org \ General \ Export Cloudpc Usage_Scheduled


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-export-non-compliant-devices'></a>

### Export Non Compliant Devices
#### Export non-compliant Intune devices with their failing settings

#### Description

Lists the Intune devices that are non-compliant or in a grace period, together with the policies and the individual settings that fail on each of them. The results can be exported as CSV files to an Azure Storage account with time-limited download links. Nothing is changed.

#### Where to find

Org \ General \ Export Non Compliant Devices


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-export-policy-report'></a>

### Export Policy Report
#### Export Intune and Entra ID policies as a Markdown report

#### Description

Collects the configuration policies from Intune and Entra ID and writes them into one Markdown report, for documentation or review. The raw policy definitions can be exported as JSON as well. The files can be uploaded to an Azure Storage account with time-limited download links. Nothing is changed.

#### Where to find

Org \ General \ Export Policy Report


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-invite-external-guest-users'></a>

### Invite External Guest Users
#### Invite an external person as a guest user

#### Description

Sends a Microsoft Entra ID guest invitation to an external email address. Optionally the guest is added to a group, and profile details such as name, company, usage location, manager and sponsor are set on the guest account right away. The invitation email and the landing page can be customized. Without the email, the job output shows the link the guest uses to accept the invitation.

#### Where to find

Org \ General \ Invite External Guest Users

## Common use cases

- Basic guest invite: provide only the email address and the display name; all profile and group parameters can be left blank.
- Full onboarding: supply all optional fields to set profile properties, assign a manager and a sponsor, and add the guest to a group in a single run.

## Parameter interactions

- Profile properties (`givenName`, `surname`, `companyName`, `usageLocation`) are applied only when they are not empty; omitting them skips the update call entirely.
- Manager assignment, sponsor assignment and group membership each require their respective parameters; all of them are skipped silently when not provided.
- The usage location must be a two-letter ISO 3166-1 country code, for example `GB` for the United Kingdom (not `UK`) and `GR` for Greece (not `EL`). An unknown code stops the run before the invitation is sent, so no guest account and no invitation email are created.

## Invitation without email

When "Send the invitation email?" is turned off, Entra ID creates the guest account without sending an email, the same as clearing "Send invite message" in the Entra admin center. The guest stays in the state "pending acceptance" until the first sign-in.

- The job output shows the redemption link once, in the section "Invite Guest User". Pass it to the guest through another channel, for example your own email or a chat message.
- Instead of the redemption link, the guest can sign in through a link that contains your tenant, for example `https://myapps.microsoft.com/?tenantid=<tenant id>`. The consent prompt appears at the first sign-in.
- Guests who sign in with an alias of the invited address need the redemption link.
- The redirect URL from "Customize the invitation?" still applies: after accepting through the redemption link, the guest lands there.
- The invitation message is part of the email only and is not used without it.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-list-all-administrative-template-policies'></a>

### List All Administrative Template Policies
#### List administrative template policies with their assignments

#### Description

Lists every administrative template policy in Intune and shows the current assignments of each one. Nothing is changed.

#### Where to find

Org \ General \ List All Administrative Template Policies


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-list-group-license-assignment-errors'></a>

### List Group License Assignment Errors
#### List groups whose license assignments have errors

#### Description

Finds the Entra ID groups with members whose group-based license assignment failed and lists their names and object IDs. Nothing is changed.

#### Where to find

Org \ General \ List Group License Assignment Errors


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-monitor-service-health-(scheduled)'></a>

### Monitor Service Health (Scheduled)
#### Alert by email about new Microsoft 365 service health issues

#### Description

Checks the Microsoft 365 service health feed for issues that Microsoft announced within the chosen number of hours. Each new issue is sent as a separate alert email, with the tenant and issue title in the subject and all details in the body. Monitoring can be limited to certain services, and advisories and already resolved issues can be included. No report files are created.

#### Where to find

Org \ General \ Monitor Service Health_Scheduled

## Common use cases

- Schedule the runbook to run at or slightly more often than `LookbackHours` to catch every new Service Health issue exactly once.
- Set `Services` to a comma-separated list of service names or short ids (matched case-insensitively) to monitor only specific services, such as Exchange Online or Teams; leave it empty to monitor all services.
- By default the runbook alerts on unresolved incidents and advisories (`IncludeAdvisories` is `true`, `IncludeResolvedIssues` is `false`). Set `IncludeAdvisories` to `false` for the lowest-noise setup, which alerts only on unresolved incidents; set `IncludeResolvedIssues` to `true` to also surface issues Microsoft has already marked as resolved.

## Parameter interactions

- An issue counts as newly announced when its first Service Health post falls inside the `LookbackHours` window (falling back to `startDateTime` if the issue has no posts), not by `lastModifiedDateTime` alone. This avoids missing back-dated issues while preventing re-alerts on every status update of an ongoing incident.
- The runbook keeps no state between runs, so a failed or skipped run means those alerts are never sent unless `LookbackHours` is temporarily widened for a catch-up run.
- One email is sent per new issue, so a busy Service Health day can produce several emails per run.

## Run output

Every run writes a summary of the filter stages and the list of new issues, including whether the alert email for each issue was sent, to the **Output Data** tab of the job. No report files are created.

## Alert email

Each alert email lists the details of the issue and its impact, followed by a button that opens the issue in the Microsoft 365 admin center (admin.cloud.microsoft). Below it, the update history shows every update Microsoft posted for the issue in full, newest first, with each section of an update (such as user impact, current status and next update) on its own line.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-office365-license-report'></a>

### Office365 License Report
#### Report Microsoft 365 license usage and availability

#### Description

Creates a report of the Microsoft 365 licenses in the tenant, how many are in use and how many are free. Exchange Online details such as shared mailbox licensing can be added. The report files can be uploaded to an Azure Storage account, as single files or as one ZIP, with download links. Nothing is changed unless real user data is requested, which briefly switches off the report privacy setting and restores it afterwards.

#### Where to find

Org \ General \ Office365 License Report

## Configure the storage account for the export

The report files are uploaded to an existing Azure Storage account; it is not created automatically. The recommended configuration is the shared `RJReport.StorageAccount` setting that the other report runbooks use as well (see [Runbook Report Settings](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings)). `LinkExpiryDays` sets how many days the download links stay valid (default 6). `SubscriptionId` is optional, but recommended: it makes sure the upload uses the subscription that contains the storage account (see [Subscription of the Storage Account](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#subscription-of-the-storage-account)). The container name is taken from `OfficeLicensingReport.Container`. The switches of this runbook are backed by `OfficeLicensingReport.*` settings as well, so their defaults can be fixed per tenant.

```json
{
	"Settings": {
		"RJReport": {
			"StorageAccount": {
				"ResourceGroup": "rj-test-runbooks-01",
				"StorageAccountName": "rbexports01",
				"SubscriptionId": "00000000-0000-0000-0000-000000000000",
				"LinkExpiryDays": 6
			}
		}
	}
}
```

The Automation Account's managed identity needs the `Reader and Data Access` role on the storage account.

The runbook-specific settings below are still read. When their resource group and storage account name are set, they take precedence over `RJReport.StorageAccount`; `SubscriptionId` is only used together with them.

```json
{
	"Settings": {
		"OfficeLicensingReport": {
			"ResourceGroup": "rj-test-runbooks-01",
			"SubscriptionId": "00000000-0000-0000-0000-000000000000",
			"StorageAccount": {
				"Name": "rbexports01"
			}
		}
	}
}
```

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-report-apple-mdm-cert-expiry-(scheduled)'></a>

### Report Apple MDM Cert Expiry (Scheduled)
#### Alert before Apple MDM certificates and tokens expire

#### Description

Checks the expiry dates of the Apple Push certificate, the VPP tokens and the DEP tokens in Intune. An email report flags everything that expires within the chosen number of days, so Apple device management does not stop unexpectedly.

#### Where to find

Org \ General \ Report Apple MDM Cert Expiry_Scheduled

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-report-intune-enrollment-readiness'></a>

### Report Intune Enrollment Readiness
#### Report which users can enroll devices in Intune

#### Description

Checks for a set of users, given directly or through a group, whether they can enroll a device in Intune. Each user is reported as Ready, Ready with warnings or Not ready, with the blockers found. The check covers account status, Intune license, enrollment limit, authentication methods and Conditional Access policies that target device registration or enrollment. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

Org \ General \ Report Intune Enrollment Readiness

## Interpretation notes

- Checks performed per user: account state, Intune license and service plan, tenant MDM authority, device enrollment limit, platform restrictions, registered authentication methods, Conditional Access policies and, optionally, pilot group membership.
- The device enrollment limit is the assigned limit configuration with the lowest priority number that targets All users or one of the user's groups (excluded groups are honored), falling back to the default limit. It is compared with the user's Intune-enrolled devices; the user's Entra registered and joined devices are also compared with the Entra setting *Maximum number of devices per user*, and reaching either one is reported as a blocking reason.
- A limit that cannot be read is not guessed. If a user's group memberships cannot be read while group-assigned limit configurations exist, `DeviceEnrollmentLimit` shows *Unknown* and the user gets a warning instead of the default limit. If the Entra setting cannot be read, `EntraDeviceLimit` shows *Unknown* for every user and the job output and report email say that the Entra device limit was not checked.
- The pilot group is looked up by its display name. If several groups share that name, the first match is used and a warning is logged.
- Conditional Access is evaluated as a static "What If" against the enrollment sign-in for each user's `EnrollmentPlatform`; Entra's own What If tool remains the authority.
- Compliant-device requirements on "All resources" policies do not block enrollment (a documented Entra exemption); only policies targeting device registration or the Intune enrollment apps are treated as strict gates.
- Not evaluated statically: named locations, device filters, sign-in frequency and terms of use.
- Expired or already used Temporary Access Passes are not counted as usable methods.

## Prerequisites

At least one of `UserName` or `GroupName` is required; group memberships are resolved transitively.

## Report delivery

Every run writes its results to the Output Data tab of the RealmJoin portal: a summary, the top blocking reasons and one table per readiness status (*Not ready*, *Ready with warnings*, *Ready*). Each table can be exported to Excel there.

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

Scheduled runs that were saved with the earlier *Email report* option keep sending their email. When such a schedule is opened for editing, the option shows *Output Data only* although the stored email delivery stays active; select the delivery again before saving so that the dialog matches what the schedule does.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-report-license-assignment-(scheduled)'></a>

### Report License Assignment (Scheduled)
#### Alert when license availability crosses thresholds

#### Description

Checks how many licenses of the configured SKUs are still available. When a count drops below a minimum or rises above a maximum threshold, the affected SKUs are reported so you can buy or reclaim licenses in time. The report can be sent by email or provided as a download link.

#### Where to find

Org \ General \ Report License Assignment_Scheduled

## License configuration

The SKUs to check and their thresholds are preset in the runbook customization as the hidden `InputJson` value. Each license configuration requires:

- **SKUPartNumber** (required): Microsoft SKU identifier
- **FriendlyName** (required): Display name
- **MinThreshold** (optional): Alert when available licenses < threshold
- **MaxThreshold** (optional): Alert when available licenses > threshold

At least one threshold must be set per license.

### Configuration examples

**Minimum threshold only** (prevent shortages):

```json
[
    {
        "SKUPartNumber": "ENTERPRISEPACK",
        "FriendlyName": "Microsoft 365 E3",
        "MinThreshold": 50
    }
]
```

**Maximum threshold only** (prevent over-provisioning):

```json
[
    {
        "SKUPartNumber": "POWER_BI_PRO",
        "FriendlyName": "Power BI Pro",
        "MaxThreshold": 500
    }
]
```

**Both thresholds** (maintain range):

```json
[
    {
        "SKUPartNumber": "ENTERPRISEPREMIUM",
        "FriendlyName": "Microsoft 365 E5",
        "MinThreshold": 50,
        "MaxThreshold": 150
    }
]
```

### Complete runbook customization

```json
{
    "Settings": {
        "RJReport": {
            "EmailSender": "sender@contoso.com"
        }
    },
    "Runbooks": {
        "rjgit-org_general_report-license-assignment_scheduled": {
            "Parameters": {
                "InputJson": {
                    "Hide": true,
                    "DefaultValue": [
                        {
                            "SKUPartNumber": "SPE_E5",
                            "FriendlyName": "Microsoft 365 E5",
                            "MinThreshold": 20,
                            "MaxThreshold": 30
                        },
                        {
                            "SKUPartNumber": "FLOW_FREE",
                            "FriendlyName": "Microsoft Power Automate Free",
                            "MinThreshold": 10
                        }
                    ]
                }
            }
        }
    }
}
```

See the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization) for the syntax.

## Finding SKU part numbers

```powershell
Connect-MgGraph -Scopes "Organization.Read.All"
Get-MgSubscribedSku | Select-Object SkuPartNumber, SkuId | Sort-Object SkuPartNumber
```

Common SKUs:

- `ENTERPRISEPACK` - Microsoft 365 E3
- `ENTERPRISEPREMIUM` - Microsoft 365 E5
- `EMS` - Enterprise Mobility + Security E3

## Results

Every run writes its results to the Output Data tab of the RealmJoin portal: a summary, the licenses outside their thresholds, the configured SKUs that do not exist in the tenant and the licenses within their thresholds. Each table can be exported to Excel there.

- **When violations are detected:** the report files (CSV and/or Excel workbook) list the licenses outside their thresholds, and the email contains the summary, the violations, recommendations and the files as attachments.
- **When a configured SKU is not found:** the email lists the SKU as a configuration issue.
- **When all licenses are within their thresholds:** no email is sent, no report file is created and the run completes successfully.

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link) and at least one license is outside its thresholds. With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal, where each table can also be exported to Excel. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Troubleshooting

**SKU not found**: Verify that the SKU exists using `Get-MgSubscribedSku`.

**Email not sent**: Check the `RJReport.EmailSender` setting and the Mail.Send permission of the managed identity. No email is sent when all licenses are within their thresholds.

**Invalid JSON**: Validate the JSON format before configuring it.

## Migration note

Legacy `WarningThreshold` automatically maps to `MinThreshold` - old configurations continue to work.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-report-pim-activations-(scheduled)'></a>

### Report Pim Activations (Scheduled)
#### Report the PIM role activations of the last month by email

#### Description

Reads the Entra ID audit log for Privileged Identity Management role activations of the last month and sends them as an email report, so privileged access can be reviewed regularly. Nothing is changed.

#### Where to find

Org \ General \ Report Pim Activations_Scheduled


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-sync-all-devices'></a>

### Sync All Devices
#### Trigger an Intune sync on all Windows devices

#### Description

Asks every Windows device managed by Intune to check in, so pending policies, apps and configuration are applied without waiting for the next regular check-in. Devices that are offline sync when they come back online.

#### Where to find

Org \ General \ Sync All Devices


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-sync-apple-tokens'></a>

### Sync Apple Tokens
#### Sync Apple enrollment and VPP tokens with Intune

#### Description

Triggers a sync of the Apple tokens in Intune, so device enrollments from Apple Business Manager and app licenses from the Volume Purchase Program are up to date. Either token type or both can be synced.

#### Where to find

Org \ General \ Sync Apple Tokens


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-sync-channel-or-group-members-(scheduled)'></a>

### Sync Channel Or Group Members (Scheduled)
#### Mirror members between a Teams shared channel and a group

#### Description

Copies the members of a source into a target on every run. The source and target can be a shared channel and a security group, two groups, or a group and a shared channel. Missing members are always added; members that exist only in the target are removed only when asked. A dry run shows the changes without applying them, and every run lists the changes in the Output Data tab. The report can be sent by email or provided as a download link. Details on the options are in the runbook documentation (docs.realmjoin.com).

#### Where to find

Org \ General \ Sync Channel Or Group Members_Scheduled

## How it works

This scheduled runbook mirrors the membership of a **source** object into a **target** object in a
single direction per run. On each run it:

1. Resolves the source and target objects for the selected direction.
2. Reads the current member set of both sides.
3. Adds every source member that is missing from the target.
4. Optionally removes every target member that does not exist in the source (mirror mode).

### Directions

**Direction** selects what is synced into what:

- **`SharedChannelToGroup`** - the members of a Teams shared channel are copied into a target security group.
- **`GroupToGroup`** - the members of a source group are copied into a target group (for example a Microsoft 365 group into a security group, or the reverse by swapping source and target).
- **`GroupToSharedChannel`** - the members of a source group are copied into a Teams shared channel.

### Adding and removing

Adding missing members is always performed. Removing members that exist only in the target is **opt-in**
via **Remove members missing in the source?** (`RemoveExtraMembers`, default off). With removal enabled, the target is mirrored exactly against the
source; with it disabled, the runbook is add-only.

If a member list cannot be read completely from Microsoft Graph, the run fails before any member is added
or removed, so an incomplete source never leads to removals.

### Group member expansion

Group members on the source side are resolved **transitively**, so users that are members through nested
groups are included. On the target side only **direct** members are considered, because add and remove
operations act on direct membership.

### Guest handling

**Include guest users?** (`IncludeGuests`, default off) controls whether guest users take part in the sync. When it is off, guests
are skipped on both sides and are never added or removed. Shared channels frequently reject guests, so
this is off by default.

### Shared channel specifics

- When a group is synced **into** a shared channel, team membership is a prerequisite for channel
  membership, so the runbook first ensures the user is a member of the host team and then adds the user
  to the channel.
- When members are **removed** from a shared channel, only the channel membership is removed by default.
  Enable **Also remove from the host team?** (`RemoveFromTeam`) to also remove the user from the host team membership.

### Dry run

Select **Dry run?** (`WhatIfMode`) to log what would change without writing anything. The Output Data tables then list the planned changes.

### Scheduling

Designed to run unattended on a schedule. Because the runbook is idempotent, a single recurring schedule
keeps the target in sync with the source as members come and go.

## Report delivery

Every run writes its results to the Output Data tab of the RealmJoin portal:

- **Summary** - mode (live or dry run), direction, source and target, the member counts of both sides,
  the members added and removed, and whether removal and guests were enabled (the same figures as in the
  report email).
- **Actions** - one row per change (target, user, user ID, add or remove, mode); in a dry run these are
  the planned changes. Failed changes are not listed; they appear in the runbook output. When nothing
  changes, a status line replaces the table.

Each table can be exported to Excel there.

Report files are only generated when a delivery method is selected via the **Report delivery** option
(email and/or download link): the per-change list as a CSV file and/or as an Excel workbook with the
worksheet *Actions*, as chosen in **Report file format**. With *Output Data only* selected, the results
are read directly in the Output Data tab. Email delivery and download link generation are independent
and can be combined; when both are selected, the download links are also embedded into the email.

For the download link, the report files are uploaded to the Azure storage account configured in the
`RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The
storage upload authenticates with the Automation account's managed identity; that identity needs the
**Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment,
not a Graph application permission).

Schedules that were saved before the **Report delivery** option existed keep their delivery, because they
pass `SendEmailReport` and `CreateDownloadLink` directly. When such a schedule is opened for editing, the
option shows *Output Data only*. Select the delivery again first: as soon as another choice in the dialog
changes, such as **Direction**, the dialog applies *Output Data only*, and saving then turns the email and
the download link off.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email &
download link* is selected as report delivery; a recipient is then required. The RealmJoin-branded email
(sent via `Send-RjRbReportEmail`) contains the run statistics and the report files as attachments. The
sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to
configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-general-sync-shared-channel-owners-(scheduled)'></a>

### Sync Shared Channel Owners (Scheduled)
#### Make a group's members owners of mapped teams and shared channels

#### Description

Shared channels do not inherit the owners of their team. For every team named in the mapping, the members of the mapped security group are made owners of the team and of each shared channel it hosts. It only adds, never removes; new shared channels are picked up on the next run. A dry run shows the changes without applying them. The report can be sent by email or provided as a download link.

#### Where to find

Org \ General \ Sync Shared Channel Owners_Scheduled

## How it works

On each run the runbook:

1. Reads the team-name-to-owner-group mapping from the org setting `SharedChannelOwners.Mapping`.
2. For each entry, looks up the team by its **exact display name**.
3. Expands that entry's owner group to its transitive **user** members (guests are skipped - they cannot belong to a shared channel).
4. Ensures those users are owners of the team and of every **hosted** shared channel of the team.

The runbook is **add-only**: it never demotes or removes existing owners or members. Newly created shared channels are therefore picked up automatically on the next scheduled run, without disturbing anything already in place.

### Mapping configuration

The mapping lives centrally in the RealmJoin org settings (Runbook Customization → `Settings` → `SharedChannelOwners.Mapping`) so it is maintained once and shared by every schedule. It is a list of `{ TeamName, OwnerGroupId }` objects, where `TeamName` is the **exact team display name**. The hidden `TeamOwnerGroupMapping` parameter is injected from this setting; the runbook accepts it either as a structured array (recommended sub-setting form) or as a JSON string and normalizes both.

Ready-to-use example for the org settings:

```json
{
    "Settings": {
        "SharedChannelOwners": {
            "Mapping": [
                { "TeamName": "EXT Service A", "OwnerGroupId": "11111111-1111-1111-1111-111111111111" },
                { "TeamName": "EXT Service B", "OwnerGroupId": "22222222-2222-2222-2222-222222222222" }
            ]
        }
    }
}
```

### Team matching

Each mapping entry targets one explicitly named team:

- A team is matched by its **exact display name** (case-insensitive, consistent with Microsoft Graph; surrounding whitespace in the configured name is ignored). Only that team is processed - there is no prefix or wildcard behaviour, so naming an entry `EXT Service A` never affects `EXT Service A Backup` or similar.
- Display names are not guaranteed unique in Entra ID. If several teams share the configured name, the owner group is applied to **all** of them. If no team matches, the entry is reported as *not found* and skipped.

### Team selection

For every configured `TeamName` the runbook runs a Graph `displayName eq '...'` lookup and keeps only Microsoft 365 groups that are provisioned as a **Team**.

### What gets changed

- **Team (optional, `IncludeTeamOwners`, default on):** the owner-group users are added as owners and members of the parent M365 group. Team membership is also the technical prerequisite for becoming a shared-channel owner, so this step enables the channel step.
- **Shared channels:** for every hosted shared channel (`membershipType eq 'shared'`), each owner-group user is ensured as a channel **owner** - added directly if absent, or promoted if already a member. If a direct owner-add is rejected (e.g. membership replication lag), the runbook falls back to adding the user as a member first and then promoting.

### Dry run

Select **Dry run?** to log what would change without writing anything. Every run prints, up front, the teams it will process (with their owner group) and any configured team names that were not found; in a dry run the changes are listed as planned changes.

### Scheduling

Designed to run unattended on a schedule. Because configuration is centralized in the org settings and the runbook is add-only and idempotent, a single recurring schedule keeps all mapped teams and their shared channels in sync as people and channels come and go.

## Report delivery

Every run writes its results to the Output Data tab of the RealmJoin portal: a summary, the changes made (or planned in a dry run), the skipped teams and users with the reason (team not found, empty owner group, guest users, failed changes) and the owner assignments that were already in place. Each table can be exported to Excel there.

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link): a per-team summary and a per-change detail list, as CSV files and/or as an Excel workbook. With *Output Data only* selected, the results are read directly in the Output Data tab. Email delivery and download link generation are independent and can be combined; when both are selected, the download links are also embedded into the email.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

Schedules that were saved with the earlier delivery labels (for example *Email report*) keep their delivery. When such a schedule is opened for editing, the option shows *Output Data only* although the stored delivery stays active; select the delivery again before saving so that the dialog matches what the schedule does.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The RealmJoin-branded email (sent via `Send-RjRbReportEmail`) contains the run statistics and the report files as attachments. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org'></a>

# Org
<a name='org-mail'></a>

## Mail
<a name='org-mail-add-distribution-list'></a>

### Add Distribution List
#### Create a classic Exchange Online distribution group

#### Description

Creates a classic distribution group in Exchange Online, optionally as a room list, with an owner, or open to external senders. Without an email address the alias at the default domain of the tenant is used.

#### Where to find

Org \ Mail \ Add Distribution List


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-mail-add-equipment-mailbox'></a>

### Add Equipment Mailbox
#### Create an equipment mailbox with optional booking delegates

#### Description

Creates an equipment mailbox in Exchange Online, for example for a projector or a pool car, so it can be booked in meeting requests. Without booking delegates the equipment accepts requests automatically when it is free. With booking delegates every request waits for their approval; they get no access to the mailbox itself. The user account behind the mailbox can be disabled.

#### Where to find

Org \ Mail \ Add Equipment Mailbox


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-mail-add-mail-contact'></a>

### Add Mail Contact
#### Create a mail contact for an external address

#### Description

Creates a mail contact in Exchange Online for an external email address, so the person can be found in the address book and added to groups. First name, last name, contact name and alias are optional; the contact can be hidden from the address lists.

#### Where to find

Org \ Mail \ Add Mail Contact


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-mail-add-or-remove-public-folder'></a>

### Add Or Remove Public Folder
#### Create or remove an Exchange Online public folder

#### Description

Creates a public folder in Exchange Online, optionally in a chosen public folder mailbox, or removes an existing one. At least one public folder mailbox must already exist; the runbook does not create any.

#### Where to find

Org \ Mail \ Add Or Remove Public Folder


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-mail-add-or-remove-teams-mailcontact'></a>

### Add Or Remove Teams MailContact
#### Give a Teams channel a friendly email address or remove it

#### Description

Creates a mail contact that forwards a friendly email address to the long address Teams generates for a channel. People can then email the channel with an address they can remember. The same runbook removes the friendly address again.

#### Where to find

Org \ Mail \ Add Or Remove Teams MailContact


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-mail-add-or-remove-tenant-allow-block-list'></a>

### Add Or Remove Tenant Allow Block List
#### Add or remove a Tenant Allow/Block List entry

#### Description

Adds a sender, URL or file hash to the Tenant Allow/Block List of Defender for Office 365, or removes it again. New entries expire after the chosen number of days, so temporary exceptions clean themselves up.

#### Where to find

Org \ Mail \ Add Or Remove Tenant Allow Block List


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-mail-add-room-mailbox'></a>

### Add Room Mailbox
#### Create a room mailbox with optional booking delegates

#### Description

Creates a room mailbox in Exchange Online so the room can be booked in meeting requests. Without booking delegates the room accepts requests automatically when it is free. With booking delegates every request waits for their approval; they get no access to the mailbox itself. The user account behind the mailbox can be disabled so nobody signs in with it.

#### Where to find

Org \ Mail \ Add Room Mailbox


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-mail-add-shared-mailbox'></a>

### Add Shared Mailbox
#### Create a shared mailbox with optional delegates

#### Description

Creates a shared mailbox in Exchange Online with the chosen language and time zone. Delegates can get full access and send on behalf of the mailbox, and sent mails can be kept in the shared Sent Items folder. The user account behind the mailbox can be disabled so nobody signs in with it. If a setting cannot be applied, the mailbox is kept and the run fails, naming what is missing.

#### Where to find

Org \ Mail \ Add Shared Mailbox

## Offer the accepted domains as a list

The domain of the new mailbox is free text by default. With a runbook customization the operator picks it from the accepted domains of the tenant instead:

```json
{
        "Runbooks": {
        "rjgit-org_mail_add-shared-mailbox": {
            "ParameterList": [
                {
                    "Name": "DomainName",
                    "Select": {
                        "Options": [
                                {
                                    "Value": "contoso.onmicrosoft.com"
                                },
                                {
                                    "Value": "contoso.com"
                                }
                            ]
                    },
                    "DefaultValue": "contoso.com"
                }
            ]
        }
    }
}
```

## Offer only the time zones you use

The time zone list holds the Windows time zones named after places, sorted by their offset from UTC as in Windows and Outlook. The offset in each entry is the standard time. Exchange Online applies daylight saving time on its own, so Sydney is listed as UTC+10:00 and runs at UTC+11:00 from October to April.

With a runbook customization the operator sees only the time zones of your locations:

```json
{
    "Runbooks": {
        "rjgit-org_mail_add-shared-mailbox": {
            "ParameterList": [
                {
                    "Name": "TimeZone",
                    "SelectSimple": {
                        "(UTC-05:00) Eastern Time (US & Canada)": "Eastern Standard Time",
                        "(UTC+00:00) Dublin, Edinburgh, Lisbon, London": "GMT Standard Time",
                        "(UTC+01:00) Amsterdam, Berlin, Bern, Rome, Stockholm, Vienna": "W. Europe Standard Time",
                        "(UTC+10:00) Canberra, Melbourne, Sydney": "AUS Eastern Standard Time"
                    },
                    "Default": "W. Europe Standard Time"
                }
            ]
        }
    }
}
```

The text on the left is shown in the portal, the value on the right is the Windows time zone ID that Exchange Online stores. Take both from the portal options of the time zone parameter below. `Default` names the ID that is preselected.

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-mail-hide-mailboxes-(scheduled)'></a>

### Hide Mailboxes (Scheduled)
#### Hide or show all Bookings calendars in the address book

#### Description

Hides every Microsoft Bookings calendar mailbox from the global address list, or shows them again, on each run. New Bookings calendars are covered automatically the next time the runbook runs.

#### Where to find

Org \ Mail \ Hide Mailboxes_Scheduled


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-mail-set-booking-config'></a>

### Set Booking Config
#### Configure the Microsoft Bookings settings of the tenant

#### Description

Sets the tenant-wide Microsoft Bookings settings in Exchange Online, such as whether Bookings is on, what customers may enter and how booking pages are named. Optionally an Outlook web policy for Bookings creators is created and Bookings is turned off in the default policy, so only members of that policy can create booking pages.

#### Where to find

Org \ Mail \ Set Booking Config


[Back to Table of Content](#table-of-contents)

 
 

<a name='org'></a>

# Org
<a name='org-phone'></a>

## Phone
<a name='org-phone-add-or-remove-auto-attendant-authorized-users'></a>

### Add Or Remove Auto Attendant Authorized Users
#### Add or remove authorized users of a Teams auto attendant

#### Description

Adds the selected users to the authorized users of an auto attendant or removes them. Authorized users can change the auto attendant settings in the Teams app; Microsoft allows 15 of them per auto attendant. The Teams voice applications policy they need for that can be assigned or removed in the same run. Details on the checks and options are in the runbook documentation (docs.realmjoin.com).

#### Where to find

Org \ Phone \ Add Or Remove Auto Attendant Authorized Users

## How it works

The auto attendant is looked up by its exact name. Upper and lower case do not matter. If no auto attendant matches, the runbook lists similar names it found; if two auto attendants share the same name, it stops and asks for unique names.

Before anything is changed, the runbook prints the current authorized users of the auto attendant with their voice applications policy, then the planned change per selected user. A user who cannot be found in Microsoft Teams, is not a regular user account or is not enabled for Enterprise Voice is skipped with the reason and the remaining users are still processed. Users who are already authorized (when adding) or not authorized at all (when removing) are reported and left alone.

Microsoft allows 15 authorized users per auto attendant. If the selection would push the auto attendant over that limit, the runbook stops before any change instead of applying part of it.

Auto attendants also keep a list of hidden authorized users. When an authorized user is removed, the runbook removes them from that list in the same write, so no entry is left dangling.

Teams PowerShell can only save an auto attendant as a whole. The runbook therefore reads the full configuration right before the change, replaces only the authorized users (and, on removal, the hidden authorized users) and saves it back. Greetings, call flows, schedules and the other settings stay as they are.

After the write, the auto attendant is read again and the resulting list is compared with the expected one. A mismatch is reported as a warning rather than an error, because the service applies the change asynchronously.

## Voice applications policy

Being an authorized user is only half of the permission. To actually change auto attendant settings in Teams, the user also needs a Teams voice applications policy that allows the auto attendant changes, for example the business hours, after hours or holiday greetings. The Global policy usually does not, which is why the runbook warns about it when it adds an authorized user who has no policy of their own.

The policy field offers three options:

- **Leave the policy unchanged** does not touch any policy assignment.
- **Assign a voice applications policy** grants the named policy to every user that was added or was already authorized. The policy has to exist in the tenant; the name is checked before any change is made. A user who already uses that policy is reported and not touched again.
- **Remove the voice applications policy** resets the per-user assignment of every user that was taken off the list.

Assigning a policy is only offered together with adding users, removing one only together with removing users. The other two combinations are rejected right away, because they would change permissions in the opposite direction of the auto attendant change.

A policy that reaches the user through a group policy assignment cannot be removed per user. The runbook reports the policy and the group instead, so the assignment can be changed where it comes from. If a user has both a direct and a group assignment, removing the direct one lets the group assignment take over; the runbook says so in the output.

Before removing a policy, the runbook scans all other auto attendants and all call queues for that user. If the user is still an authorized user somewhere else, the policy is kept and the affected objects are named in a warning. The user is still removed from this auto attendant.

## Output Data

At the end of every run the results are listed in the Output Data tab, one table per outcome:

- **Authorized user changes**: users that were added or removed, with their voice applications policy and what happened to it.
- **Skipped users**: users that could not be processed, with the reason.
- **No change needed**: users that were already authorized when adding, or not authorized when removing.
- **Authorized users**: the authorized users of the auto attendant after the run, with their policy and whether they are hidden.

A table only appears when it has rows.

## Notes and limitations

Authorized users have to be enabled for Enterprise Voice, which in practice means a Teams Phone license. A freshly licensed user can take up to an hour to become visible to Teams PowerShell; until then the runbook reports them as not found.

Greetings can be changed by authorized users directly in the Teams desktop client; the new options show up after they sign out and sign in again. Changing the call routing for business hours, after hours and holidays requires the Queues app, which needs a Teams Premium license for every user of the app. The runbook only grants the permission and does not check the licensing of the app.

Changes to authorized users and policy assignments are replicated by the service and can take a few minutes to show up in the Teams admin center and in the Teams client.

Whether an authorized user is hidden is only maintained, never changed on purpose. Hiding or unhiding an authorized user is only possible with Teams PowerShell (`Set-CsAutoAttendant`), not in the Teams admin center.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-phone-add-or-remove-call-queue-agents'></a>

### Add Or Remove Call Queue Agents
#### Add or remove agents of a Teams call queue

#### Description

Adds the selected users as individually assigned agents of a Teams call queue or takes them off that list. Agents that come from a group, a team or a shifts schedule are not touched; the output says where they are managed instead. Users without Enterprise Voice are skipped with the reason. Details on the checks and limits are in the runbook documentation (docs.realmjoin.com).

#### Where to find

Org \ Phone \ Add Or Remove Call Queue Agents

## How it works

A call queue gets its agents in exactly one of three ways, and the way is chosen in the Teams admin
center under "Call answering":

- **Users and groups** - agents are assigned individually, through groups, or both. This is the only
  mode the runbook changes. It adds the selected users to the list of individually assigned agents or
  takes them off it, and leaves the assigned groups exactly as they are.
- **A team and channel** - every member of that channel's team is an agent. The runbook prints the team
  and channel and stops without a change, because membership is managed in the team.
- **A shifts schedule** - agents come from a scheduling group in the Shifts app. The runbook prints the
  team behind the schedule and stops without a change.

Before anything is written, the runbook lists the current agents and checks every selected user. Users
that cannot become an agent are skipped with the reason, and the remaining ones are still processed.
Adding a user who is already an agent, or removing a user who is not one, is reported as "No action
taken" and changes nothing.

Two situations stop the run before any change is made: the queue would end up with more than 20
individually assigned agents, or a removal would leave the queue with no agents and no groups at all. In
the second case, keep one agent or assign a group or team to the queue in the Teams admin center first.

After the change the runbook reads the call queue back and compares the agent list with what was
requested. A mismatch is reported as a warning so it can be checked in the Teams admin center.

## Requirements for agents

- An agent needs a Teams Phone license with Enterprise Voice enabled. Users without it are skipped with
  that reason; set up Teams Phone for them and run the runbook again.
- Agents who take calls in the Teams app must be in TeamsOnly upgrade mode. Another mode is reported as a
  warning, and the user is still added.
- Only regular user accounts can be agents. Resource accounts and guests are skipped.
- Microsoft allows 20 individually assigned agents per call queue, and up to 200 agents when they come
  through groups. Use a group for larger teams.
- License and policy changes need time to reach the Teams service. After a new Teams Phone license it can
  take about an hour before a user can be assigned as an agent.
- A user who becomes an agent through a group can take up to eight hours before the queue offers the
  first call.

## Notes and limitations

- The runbook never changes the membership of a group or a team. A queue that gets its agents from a
  group, a team channel or a shifts schedule is reported with the place where its members are managed.
- Queues that mix individually assigned users with groups are supported. Only the individual assignments
  are changed; the groups stay untouched and their members are still agents.
- The agent list of a call queue is the service's own expansion of users and group members, and it is
  cached. A user who was just added to one of the assigned groups can still be reported as not being an
  agent, and a user removed from a group can still be listed for a while.
- Clearing the agent list completely is not possible here on purpose. Removing the last agent of a queue
  without groups is refused, because a queue without agents cannot take calls. Do that in the Teams admin
  center if it is really intended.
- Group, team and channel names come from Microsoft Graph. Without the optional permissions for it, the
  runbook prints the object IDs instead and works exactly the same.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-phone-add-or-remove-call-queue-authorized-users'></a>

### Add Or Remove Call Queue Authorized Users
#### Add or remove authorized users of a Teams call queue

#### Description

Adds the selected users to the authorized users of a call queue or removes them. Authorized users can change the queue settings in the Teams app; Microsoft allows 15 of them per call queue. The Teams voice applications policy they need for that can be assigned or removed in the same run. Details on the checks and options are in the runbook documentation (docs.realmjoin.com).

#### Where to find

Org \ Phone \ Add Or Remove Call Queue Authorized Users

## How it works

The call queue is looked up by its exact name. Upper and lower case do not matter. If no queue matches, the runbook lists similar names it found; if two queues share the same name, it stops and asks for unique names.

Before anything is changed, the runbook prints the current authorized users of the queue with their voice applications policy, then the planned change per selected user. A user who cannot be found in Microsoft Teams, is not a regular user account or is not enabled for Enterprise Voice is skipped with the reason and the remaining users are still processed. Users who are already authorized (when adding) or not authorized at all (when removing) are reported and left alone.

Microsoft allows 15 authorized users per call queue. If the selection would push the queue over that limit, the runbook stops before any change instead of applying part of it.

Call queues also keep a list of hidden authorized users. When an authorized user is removed, the runbook removes them from that list in the same write, so no entry is left dangling.

After the write, the call queue is read again and the resulting list is compared with the expected one. A mismatch is reported as a warning rather than an error, because the service applies the change asynchronously.

## Voice applications policy

Being an authorized user is only half of the permission. To actually change queue settings in the Teams app, the user also needs a Teams voice applications policy that allows call queue management. The Global policy usually does not, which is why the runbook warns about it when it adds an authorized user who has no policy of their own.

The policy field offers three options:

- **Leave the policy unchanged** does not touch any policy assignment.
- **Assign a voice applications policy** grants the named policy to every user that was added or was already authorized. The policy has to exist in the tenant; the name is checked before any change is made. A user who already uses that policy is reported and not touched again.
- **Remove the voice applications policy** resets the per-user assignment of every user that was taken off the list.

Assigning a policy is only offered together with adding users, removing one only together with removing users. The other two combinations are rejected right away, because they would change permissions in the opposite direction of the queue change.

A policy that reaches the user through a group policy assignment cannot be removed per user. The runbook reports the policy and the group instead, so the assignment can be changed where it comes from. If a user has both a direct and a group assignment, removing the direct one lets the group assignment take over; the runbook says so in the output.

Before removing a policy, the runbook scans all other call queues and auto attendants for that user. If the user is still an authorized user somewhere else, the policy is kept and the affected objects are named in a warning. The user is still removed from this call queue.

## Output Data

At the end of every run the results are listed in the Output Data tab, one table per outcome:

- **Authorized user changes**: users that were added or removed, with their voice applications policy and what happened to it.
- **Skipped users**: users that could not be processed, with the reason.
- **No change needed**: users that were already authorized when adding, or not authorized when removing.
- **Authorized users**: the authorized users of the call queue after the run, with their policy and whether they are hidden.

A table only appears when it has rows.

## Notes and limitations

Authorized users have to be enabled for Enterprise Voice, which in practice means a Teams Phone license. A freshly licensed user can take up to an hour to become visible to Teams PowerShell; until then the runbook reports them as not found.

Greetings and holiday call flows can be changed by authorized users directly in the Teams client. Changing call routing, membership or exception handling and viewing reports requires the Queues app, which needs a Teams Premium license for every user of the app. The runbook only grants the permission and does not check the licensing of the app.

Changes to authorized users and policy assignments are replicated by the service and can take a few minutes to show up in the Teams admin center and in the Teams client.

Whether an authorized user is hidden is only maintained, never changed on purpose. Hiding or unhiding an authorized user is only possible with Teams PowerShell (`Set-CsCallQueue -HideAuthorizedUsers`), not in the Teams admin center.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-phone-get-teams-phone-number-assignment'></a>

### Get Teams Phone Number Assignment
#### Check whether a phone number is assigned in Microsoft Teams

#### Description

Looks up whether a phone number is assigned to a user in Microsoft Teams. If it is, the user and their voice policies are shown in the Output Data tab. Nothing is changed.

#### Where to find

Org \ Phone \ Get Teams Phone Number Assignment

## Additional documentation
If a Teams user is found for the phone number, the following details are shown in the Output Data tab, table "Phone number assignment":
- Phone number
- Display name
- User principal name
- Account type
- Phone number type
- Online voice routing policy
- Calling policy
- Dial plan
- Tenant dial plan


[Back to Table of Content](#table-of-contents)

 
 

<a name='org'></a>

# Org
<a name='org-security'></a>

## Security
<a name='org-security-add-defender-indicator'></a>

### Add Defender Indicator
#### Add an allow or block indicator to Defender for Endpoint

#### Description

Creates a custom indicator in Microsoft Defender for Endpoint that allows, warns about, audits or blocks a file hash, certificate thumbprint, IP address, domain or URL on all onboarded devices. An alert can be raised whenever the indicator matches.

#### Where to find

Org \ Security \ Add Defender Indicator


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-backup-conditional-access-policies'></a>

### Backup Conditional Access Policies
#### Back up all Conditional Access policies to Azure Storage

#### Description

Exports every Conditional Access policy of the tenant as JSON and uploads them as one ZIP archive to an Azure Storage account. The backup lets you compare or restore policies later. Without a container name, a container named after the current date is used. Nothing is changed in the tenant.

#### Where to find

Org \ Security \ Backup Conditional Access Policies


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-cleanup-inactive-guests-(scheduled)'></a>

### Cleanup Inactive Guests (Scheduled)
#### Disable and delete guest accounts without recent sign-in

#### Description

Evaluates every guest account in Entra ID by its last sign-in. Guests without a sign-in for the configured number of days are disabled; guests that are already disabled and have no sign-in for a longer period are deleted. Guests that never signed in are measured from their creation date. Members of the ignore groups are never touched. A dry run lists all actions without changing anything. All actions are written to a CSV report that can be sent by email or provided as a download link.

#### Where to find

Org \ Security \ Cleanup Inactive Guests_Scheduled

## Guest lifecycle

This runbook works together with **Remove Inactive Guests From SharePoint** (Org/Collab). With the default values a guest without sign-in goes through these stages:

| Days without sign-in | Runbook | Action |
| --- | --- | --- |
| 14 (`DisableAfterDays`) | Cleanup Inactive Guests | Account is disabled |
| 90 (`RemoveAfterDays`) | Remove Inactive Guests From SharePoint | Guest is removed from all SharePoint sites and OneDrives |
| 180 (`DeleteAfterDays`) | Cleanup Inactive Guests | Disabled account is deleted |

Deleting a guest without the SharePoint cleanup leads to a *site user ID mismatch* when the same person is invited again later. See [Fix site user ID mismatch in SharePoint or OneDrive](https://learn.microsoft.com/en-us/troubleshoot/sharepoint/sharing-and-permissions/fix-site-user-id-mismatch).

The two runbooks do not exchange any state; the order follows only from the configured days. Keep `RemoveAfterDays` of Remove Inactive Guests From SharePoint well below `DeleteAfterDays`, so the SharePoint cleanup has run at least once before the account is deleted.

Recommended schedule: this runbook daily, Remove Inactive Guests From SharePoint weekly. Use the same `IgnoreGroupIds` in both runbooks. In large tenants where a full scan of all sites exceeds the runtime limit, schedule Remove Inactive Guests From SharePoint twice, once with `Scope` = `SharePoint` and once with `Scope` = `OneDrive`.

## How the last sign-in is determined

- The most recent of the interactive, non-interactive and last successful sign-in (`signInActivity`) is used.
- Guests that never signed in (for example invitations that were never redeemed) are measured from their creation date, so a newly invited guest is not disabled right away.
- Reading `signInActivity` requires an Entra ID P1 license in the tenant.

## Behavior

- Only accounts with `userType` *Guest* are evaluated.
- A guest is only deleted when it is already disabled. An enabled guest that exceeds `DeleteAfterDays` is disabled first and deleted in a later run.
- A guest who was re-enabled manually but still has no new sign-in is disabled again in the next run. Add such guests to an ignore group instead.
- If an ignore group cannot be read, the run is aborted so that no protected guest is processed.
- Deleted guests are moved to the Entra ID recycle bin and can be restored for 30 days.
## Recommended first run

1. Run with *Dry run* enabled (default) and a download link or email recipient.
2. Review the CSV report.
3. Disable the dry run only after the list has been reviewed.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting. See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings, including the optional email branding.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-find-sms-auth-phone-number'></a>

### Find SMS Auth Phone Number
#### Find the user who holds an SMS sign-in phone number

#### Description

Finds the user who has a given phone number registered for SMS sign-in in Entra ID. Such numbers must be unique in the tenant, so registering the same number for another user fails until the first registration is removed. Nothing is changed.

#### Where to find

Org \ Security \ Find SMS Auth Phone Number


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-list-admin-users'></a>

### List Admin Users
#### List all Entra ID admins and check their MFA methods

#### Description

Lists every user and service principal that holds a built-in Entra ID role, also through PIM eligibility or a role-assignable group, as an admin-to-role report. Optionally the authentication methods of each admin are checked to show who is protected by MFA. The report can be uploaded as CSV to an Azure Storage account. Nothing is changed. The run fails when role assignments or the members of a role-assignable group cannot be read, or when the upload fails.

#### Where to find

Org \ Security \ List Admin Users


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-list-expiring-role-assignments'></a>

### List Expiring Role Assignments
#### List Entra ID role assignments that expire soon

#### Description

Lists the active and PIM eligible Entra ID role assignments that expire within the chosen number of days, so they can be renewed in time. Each entry shows the role, the principal and the expiry date. Nothing is changed.

#### Where to find

Org \ Security \ List Expiring Role Assignments


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-list-inactive-devices'></a>

### List Inactive Devices
#### List devices with no recent sign-in or Intune sync

#### Description

Lists the devices whose last Intune sync, or whose last sign-in recorded in Entra ID, is older than the chosen number of days. The result is shown in the Output Data tables of the run and can also be exported as a CSV file to an Azure Storage account. Nothing is changed.

#### Where to find

Org \ Security \ List Inactive Devices


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-list-inactive-users'></a>

### List Inactive Users
#### List users with no recent interactive sign-in

#### Description

Lists the users and guests whose last interactive sign-in is older than the chosen number of days. Accounts that are blocked from signing in and accounts that never signed in can be included. Nothing is changed.

#### Where to find

Org \ Security \ List Inactive Users


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-list-information-protection-labels'></a>

### List Information Protection Labels
#### List the sensitivity labels of the tenant with their IDs

#### Description

Lists the Microsoft Purview Information Protection sensitivity labels of the tenant with their IDs, for example to pick the label ID needed by other runbooks. Nothing is changed.

#### Where to find

Org \ Security \ List Information Protection Labels


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-list-pim-rolegroups-without-owners-(scheduled)'></a>

### List Pim Rolegroups Without Owners (Scheduled)
#### Alert on PIM role groups that have no owner

#### Description

Finds role-assignable groups that hold eligible PIM role assignments but have no owner, so nobody is responsible for their membership. The group names are listed and can be sent by email. Nothing is changed.

#### Where to find

Org \ Security \ List Pim Rolegroups Without Owners_Scheduled


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-list-users-by-mfa-methods-count'></a>

### List Users By MFA Methods Count
#### List users by how many MFA methods they registered

#### Description

Counts the registered authentication methods of every enabled user and lists the users whose count falls into the chosen range, for example those with no MFA method at all. The list in the Output Data tab shows display name, sign-in name and the number of methods. Nothing is changed.

#### Where to find

Org \ Security \ List Users By MFA Methods Count


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-list-vulnerable-app-regs'></a>

### List Vulnerable App Regs
#### List app registrations possibly affected by CVE-2021-42306

#### Description

Checks the key credentials of every app registration in Entra ID for signs of CVE-2021-42306, where private key material was stored in the credential by mistake. App registrations that may be affected are listed; those whose credentials cannot be read are named as not checked. The result can be shown in the run output or exported as a CSV file to an Azure Storage account. Nothing is changed.

#### Where to find

Org \ Security \ List Vulnerable App Regs


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-monitor-pending-epm-requests-(scheduled)'></a>

### Monitor Pending EPM Requests (Scheduled)
#### Alert by email about pending EPM elevation requests

#### Description

Checks Intune for Endpoint Privilege Management elevation requests that are still waiting for a decision and sends an email when there are any, so approvers do not miss them. The email can carry a table with the request details and the report files. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Security \ Monitor Pending EPM Requests_Scheduled

## Endpoint Privilege Management context

- Endpoint Privilege Management (EPM) allows users to request temporary admin rights for specific applications.
- Pending requests require manual review and approval by security admins.
- Requests expire automatically if they are not reviewed within the configured timeframe.
- A timely review is critical for user productivity and for the security posture.

## Scheduling

An hourly schedule is recommended.

## Email behaviour

- Emails are sent individually to each recipient.
- If some recipients cannot be reached, a warning in the job output names them; the job fails only when no recipient got the email.
- No email is sent when there are no pending requests.
- Report file attachments (see `ReportFileFormat`) are only included when `DetailedReport` is enabled.
- The request details in the email (requesting user, file name, device, justification) are shown as plain text: links, images or formatting typed by the requesting user are not rendered.

## Setup regarding email sending

Sending an email report is optional and only happens when a recipient (`EmailTo`) is provided. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-notify-changed-ca-policies'></a>

### Notify Changed CA Policies
#### Alert by email about Conditional Access policy changes

#### Description

Checks which Conditional Access policies were created or changed within the last 24 hours and sends an email with the list attached. Without changes, no email is sent. Nothing is changed in the tenant.

#### Where to find

Org \ Security \ Notify Changed CA Policies


[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-notify-users-about-expiring-passwords-(scheduled)'></a>

### Notify Users About Expiring Passwords (Scheduled)
#### Email users before their Entra ID password expires

#### Description

Emails enabled member users on the chosen days before their password expires, calculated from the last password change and the expiry policy of their domain. Users synced from an on-premises Active Directory are skipped by default, because their password usually expires by the on-premises policy, which Entra ID does not know. If they are included, only the Entra ID policy counts and an earlier on-premises expiry is missed. External users, users of federated domains and passwords that never expire are skipped as well.

#### Where to find

Org \ Security \ Notify Users About Expiring Passwords_Scheduled

## How it works

The runbook reads the password expiry policy of every domain and all enabled member users (no guests). For each user it takes the domain of the user principal name and calculates the expiry date as the last password change plus the password validity of that domain. Users whose password expires in exactly one of the configured numbers of days get an email at their `mail` address.

Schedule the runbook once a day. With the default `14,7,3,1`, every user then receives up to four reminders, each exactly once. A run on another cadence misses the days in between.

Passwords that have already expired are listed in the Output Data tab but not emailed: the user has to set a new password at the next sign-in anyway.

## Which users are skipped

| Situation | Reason |
| --- | --- |
| External user (user principal name contains `#EXT#`, also with the user type Member) | The password belongs to the home tenant |
| User synced from on-premises Active Directory | Skipped by default, see below |
| Domain is federated | The identity provider enforces the password policy |
| User password set to never expire (`DisablePasswordExpiration`) | No expiry date |
| Domain password set to never expire | No expiry date |
| Domain without a password expiry value | Unclear whether passwords expire, see below |
| User has no email address | Listed with "No email address" when a notification is due, also when all emails are redirected |

### Hybrid identities

For users synced from an on-premises Active Directory, the password usually expires according to the on-premises policy (default domain policy or fine-grained password policies). Entra ID does not know that policy. With password hash sync, Entra Connect even marks these users with `DisablePasswordExpiration`, so Entra ID never expires their cloud password. The runbook therefore skips synced users by default. Use an on-premises solution for them.

When the tenant enforces the cloud password policy for synced users (`CloudPasswordPolicyForPasswordSyncedUsersEnabled`), Entra ID removes `DisablePasswordExpiration` at the next password change of each user. Enable **Include users synced from on-premises AD?** to check those users as well. Their expiry date is calculated from the Entra ID policy only. If the on-premises policy expires the password earlier, the runbook does not notice.

### Domains without a password expiry value

According to the Microsoft Graph documentation, a domain without a password validity value uses 90 days. According to the Entra ID documentation, passwords in newer tenants do not expire by default. Because both cases are possible, the runbook skips such domains and says so in the job output. Set the password expiration policy explicitly in the Microsoft 365 admin center (Settings > Org settings > Security & privacy > Password expiration policy) to have the users checked.

## First run

Run the runbook once with **Dry run?** enabled. It calculates everything and lists in the **Expiring passwords** table who would get an email and at which address, but sends nothing. Check that table and the **Domain policies** and **Summary** tables in the Output Data tab.

To see the actual emails, run it again with **Redirect all emails to** set to your own address. All emails then go to that address, with the affected user in the subject and in the text. Users without an email address are skipped here as well, so the redirected run sends exactly the emails a live run would send. A value that is not a valid address stops the run before any email is sent; separate several addresses with commas. Schedule the runbook for all users only after both checks.

## Email language and text

**Email language** selects the built-in English or German email. The language also sets the date format (`yyyy-MM-dd` or `dd.MM.yyyy`), the wording of the days left, the service desk block, the redirect note and the footer. The German email addresses users formally.

The built-in email links to the Microsoft My Sign-ins page (`https://mysignins.microsoft.com/security-info`), where users select **Password** to change it. Set `AccountSecurityUrl` to another page, for example an on-premises password portal, or leave it empty to omit the link and the steps.

`CustomMailSubject` and `CustomMailBody` replace the built-in subject and text, for example to word the email differently or to write it in another language. The body is Markdown. The service desk block and the automatic footer are always appended in the selected language. These placeholders are filled in per user:

- `{DisplayName}` - display name of the user
- `{UserPrincipalName}` - user principal name
- `{ExpiryDate}` - expiry date (UTC) in the date format of the selected language
- `{DaysLeft}` - number of days until expiry
- `{DaysLeftText}` - "today", "tomorrow" or "in N days" in the selected language
- `{PasswordChangeUrl}` - value of `AccountSecurityUrl`

The example preselects German for the run dialog and replaces subject and text:

```json
{
    "Runbooks": {
        "rjgit-org_security_notify-users-about-expiring-passwords_scheduled": {
            "Parameters": {
                "MailLanguage": {
                    "Default": "German"
                },
                "CustomMailSubject": {
                    "Default": "Action required: your password expires {DaysLeftText}"
                },
                "CustomMailBody": {
                    "Default": "# Time for a new password\n\nHello {DisplayName},\n\nthe password of **{UserPrincipalName}** expires on {ExpiryDate}.\n\nChange it at [{PasswordChangeUrl}]({PasswordChangeUrl}) or press Ctrl+Alt+Del on your company PC."
                }
            }
        }
    }
}
```

See the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization) for details.

## Setup regarding email sending

The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Service desk contact information

The optional `RJReport.ServiceDesk_DisplayName`, `RJReport.ServiceDesk_EMail`, `RJReport.ServiceDesk_Phone` and `RJReport.ServiceDesk_PortalUrl` tenant settings add a contact block to the end of every notification email.

### Email branding

The notification email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-report-access-package-assignments-(scheduled)'></a>

### Report Access Package Assignments (Scheduled)
#### List access packages with their assignments, requests and policies

#### Description

Lists the access packages of Entra ID entitlement management, all or those matching a name or catalog filter, with everyone assigned to them. Users, guests and service principals are listed, whether they requested access, were added by an admin or by an auto-assignment policy. Further tables show the resource roles each package grants, open requests and assignment policies. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Security \ Report Access Package Assignments_Scheduled

## How it works

The runbook reads the access packages of Entra ID entitlement management, all of them or only those that match the access package or catalog filter, and for each package its assignments, its assignment requests, its assignment policies and the resource roles it grants. The resources of the catalogs involved are read as well, so groups, applications and SharePoint sites appear with their names.

The results are split into separate tables:

- **Summary** - counts for the whole report.
- **Access packages** - one row per package with catalog, description, whether it is hidden, the number of active assignments (members, guests, service principals), assignments expiring within 30 days, delivery problems, expired assignments, open requests, policies and resource roles.
- **Assignments** - one row per active assignment.
- **Expired assignments** - only when *Include expired assignments?* is selected.
- **Open requests** - requests that are not finished yet.
- **Resource roles** - what each package grants.
- **Policies** - who can get each package and under which conditions.

Entitlement management requires a Microsoft Entra ID P2 or Microsoft Entra ID Governance license in the tenant.

### Access package and catalog filter

*Access package name filter* selects packages by their name, *Catalog name filter* by the name of the catalog they belong to. Both work the same way and apply together: `Sales -*` as name filter with `HR` as catalog filter reports the packages starting with `Sales -` that sit in a catalog with `HR` in its name. Leave both empty to report every access package of the tenant. Upper and lower case do not matter.

- **Starts with** - `Sales -*` reports all packages whose name starts with `Sales -`.
- **Ends with** - `*- Pilot` reports all packages whose name ends with `- Pilot`.
- **Contains** - `*Finance*`, or just `Finance` without a wildcard, reports all packages with `Finance` anywhere in the name.
- **Pattern** - `Sales*Pilot` reports all packages whose name starts with `Sales` and ends with `Pilot`.

A filter with `*` must match the whole name; a filter without `*` matches anywhere in the name. `*` is the only wildcard. Other characters such as `?`, `[` and `]` are matched as they are, so names containing them need no escaping. When the filters match no package, the run fails and lists the access packages of the tenant with their catalogs. When the catalogs cannot be read, a catalog filter cannot be applied and the run fails as well.

### Assignments

Every assignment of the package is listed, whatever its origin: users who requested access, users and service principals an admin assigned directly, and users added by an auto-assignment policy. The **AssignedVia** column shows the origin:

- **User request** - the user requested the package in the My Access portal.
- **Admin assignment** - an admin assigned the package directly.
- **Auto-assignment** - an auto-assignment policy added the user based on an attribute rule.
- **Not recorded** - the request that created the assignment is no longer available and the policy allows more than one way. When the policy allows only admin assignments or is an auto-assignment policy, the origin is taken from the policy instead.

The **SubjectType** column distinguishes **Member**, **Guest**, **External (not in tenant yet)** and **Service principal**. Guests are recognized by the `#EXT#` marker in their user principal name or by a guest lifecycle governed by entitlement management. **External (not in tenant yet)** is a requestor from a connected organization whose guest account has not been created yet.

**State** shows whether the access was delivered (*Delivered*, *Delivering*, *Partially delivered*, *Delivery failed*). **Status** adds the detailed lifecycle status from entitlement management, for example `AutoAssignmentInGracePeriod` or `NearExpiry1DayNotificationTriggered`. **Start** and **End** are given in UTC; **End** is *Never* for assignments without expiration. **DaysLeft** counts the full days until the end; the summary counts assignments that end within 30 days.

### Expired assignments

Expired assignments are always counted in the summary and per package. With *Include expired assignments?* they are also listed in their own table with the date they expired. Tenants that have used access packages for years can have a long history, so the option is off by default.

### Open requests

Requests in the states *Submitted*, *Pending approval*, *Scheduled* and *Delivering* are listed with the request type, the requested start and end and the justification. This includes requests to remove or extend access, not only new requests. Finished, denied and canceled requests are not listed.

### Resource roles

Each row names a resource the package grants, its type (*Group*, *Application*, *SharePoint site*, *Azure resource*, *Custom data*) and the role in it, for example *Member* or *Owner* of a group, an app role of an application or a SharePoint site group. **ResourceId** is the object ID of the group or service principal, or the site URL.

### Policies

Each row describes one assignment policy of a package:

- **PolicyType** - *Request* (users request access), *Admin assignment only* or *Auto-assignment*.
- **WhoCanBeAssigned** and **AllowedTargets** - the principals the policy is meant for; for auto-assignment policies the attribute rule.
- **ApprovalRequired** and **Approvers** - approval stages with their primary approvers.
- **Expiration**, **UsersCanExtend** and **AccessReviews** - how long assignments last, whether users can extend them and how often they are reviewed.
- **Assignments** - the number of active assignments made through the policy.

Approvers and allowed users or groups are shown with the description stored in the policy. When the policy stores no description, the object ID is shown, because resolving names would need further directory permissions.

### Gaps in the report

The runbook never shortens a list silently. When the assignments, requests, policies or resource roles of a package cannot be read, or a further page of them fails, the reason is in the **Note** column of *Access packages* and the package is counted in *Packages not fully read*; the job log then shows a warning that the report is incomplete. When the resources of a catalog cannot be read, resources are shown by their origin ID instead of their name.

## Report delivery

The results always appear as named tables in the Output Data tab of the run in the RealmJoin portal. Report files are only generated when the **Report delivery** option includes an email and/or a download link; *Output Data only* creates no report files. Email delivery and download link generation are independent and can be combined.

The Excel workbook holds one worksheet per table plus a cover sheet with the summary. With CSV, each table is written to its own CSV file. When the CSV files and the workbook together exceed the email attachment limit, the email carries the workbook only.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Notes and limitations

- The report is read-only. Assignments, requests and policies are changed in the Entra admin center under Identity Governance.
- Group memberships the package delivers are not expanded: the report lists who is assigned to the package and which resource roles it grants, not every member of those groups.
- Incompatible access packages and groups, custom extensions and the answers to requestor questions are not part of the report.
- All dates and times are in UTC.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-report-ca-excluded-users-(scheduled)'></a>

### Report CA Excluded Users (Scheduled)
#### List users excluded from Conditional Access and the policies involved

#### Description

Lists every user who is excluded from at least one Conditional Access policy that is switched on or in report-only mode. Users count when they are excluded directly or as a member of an excluded group, including nested groups. Each user appears once, with the policies and groups involved. A second table shows the exclusions per policy, including excluded roles and guest types. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Security \ Report CA Excluded Users_Scheduled

## How it works

The runbook reads all Conditional Access policies that are switched on or in report-only mode and lists the users they exclude. Policies that are switched off are left out, because they protect nobody. Policies that use a preview feature are included.

A user counts as excluded when at least one of these policies excludes the user

- directly, in the list of excluded users, or
- as a member of an excluded group. Conditional Access applies to nested groups as well, so their members count too.

Every user appears once, no matter how many policies and groups are involved. Members and guests are both included, disabled accounts too.

The results are split into separate tables:

- **Summary** - counts for the whole report.
- **Excluded users** - one row per user with user type, account status, the groups that lead to the exclusion and the policies the user is excluded from. **ExcludedAs** tells whether the user is named in a policy (*User*), is excluded through a group (*Group member*) or both.
- **Policy exclusions** - one row per policy with at least one exclusion: the number of excluded users, how many of them are named directly, and the excluded groups, roles and guest types.
- **Deleted exclusions** - users and groups that no longer exist but are still listed in a policy. They have no effect and can be removed from the policy.

### Roles and guest types

A policy can also exclude Entra ID roles and types of guests or external users. These exclusions do not name single users, so the report shows them per policy and does not add role holders or guests to the excluded users.

### What an exclusion does not tell

An exclusion is not a finding by itself: emergency access accounts and service accounts are usually excluded on purpose. The report also lists users who are excluded from a policy that would not apply to them anyway, for example because the policy covers other users only. A user can be excluded from one policy and still be protected by another one.

## Report delivery

The results always appear as named tables in the Output Data tab of the run in the RealmJoin portal. Report files are only generated when the **Report delivery** option includes an email and/or a download link; *Output Data only* creates no report files. Email delivery and download link generation are independent and can be combined.

The Excel workbook holds one worksheet per table plus a cover sheet with the summary. With CSV, each table is written to its own CSV file. When the CSV files and the workbook together exceed the email attachment limit, the email carries the workbook only.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Notes and limitations

- The report is read-only. Exclusions are changed in the Entra admin center under Conditional Access.
- The report shows the current state. Memberships that are only eligible in Privileged Identity Management for Groups count once they are active.



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-report-epm-elevation-requests-(scheduled)'></a>

### Report EPM Elevation Requests (Scheduled)
#### Report EPM elevation requests by status and age

#### Description

Collects the Endpoint Privilege Management elevation requests from Intune, filtered by status and by how long ago they were created. The requests are listed per status with a summary of the counts. Intune keeps request details for 30 days, so older requests cannot be reported. The report can be sent by email or provided as a download link.

#### Where to find

Org \ Security \ Report EPM Elevation Requests_Scheduled

## Purpose and use cases

- Regular reporting of Endpoint Privilege Management (EPM) activities
- Audit trail for approved and denied elevation requests
- Analysis of expired requests to identify process bottlenecks
- Identification of frequently requested applications for automatic elevation rules

A monthly schedule is recommended.

## Status types

- **Pending:** awaits an admin decision (use **Monitor Pending EPM Requests** for time-critical alerting)
- **Approved:** an admin approved the request, the user can proceed with the elevation
- **Denied:** an admin rejected the request due to security or policy concerns
- **Expired:** the request expired before an admin reviewed it, which may indicate slow response times
- **Revoked:** a previously approved elevation was later revoked by an admin
- **Completed:** the user successfully executed the elevated application after approval

## Data retention and time ranges

- Intune retains EPM request details for 30 days after creation.
- For long-term analysis, archive the CSV exports outside of Intune.
- The default filter covers the states Approved, Denied, Expired and Revoked over the last 30 days.

## Output and report files

- The Output Data tab of the run shows a *Summary* table with the counts and one table per selected status (for example *Approved requests*), oldest request first.
- The report files hold every matching request with all details: timestamps, users, devices, applications, justifications and file hashes. They are generated as CSV and/or Excel (xlsx), depending on the selected report file format.
- Emails are sent individually to each recipient for privacy.
- No email is sent and no file is created when no request matches the filter criteria. Such a run completes normally; the Output Data tab still shows the summary.

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, the results are read directly in the Output Data tab of the RealmJoin portal, where each table can also be exported to Excel. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

Schedules that were created before the **Report delivery** option existed keep sending their email: a stored recipient alone still enables the email for them. When such a schedule is opened for editing, the option shows *Output Data only*; select the delivery again before saving, otherwise the schedule stops sending the report.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** - public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** - target of the footer image
- **Accent and text color** - 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email - the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='org-security-sync-mfa-secure-users-to-group-(scheduled)'></a>

### Sync MFA Secure Users To Group (Scheduled)
#### Keep a group filled with users who registered a secure MFA method

#### Description

Keeps an Entra ID group in sync with the users who registered at least one secure authentication method, such as a passkey or the Microsoft Authenticator app. Users who lose their secure method are removed, and admins, an exclusion group and individual users can be kept out, for example when the group controls self-service password reset. A dry run only shows the changes, and every run writes a summary and the changes as Output Data. The report can be sent by email or provided as a download link. Details on the options are in the runbook documentation (docs.realmjoin.com).

#### Where to find

Org \ Security \ Sync MFA Secure Users To Group_Scheduled

## How it works

The runbook reads the Entra ID [authentication methods registration report](https://learn.microsoft.com/en-us/graph/api/authenticationmethodsroot-list-userregistrationdetails) (`userRegistrationDetails`) and mirrors the target group against all **member users** that qualify:

- A user qualifies when at least one of their registered methods is in the configured **secure** set.
- In **strict mode** (`SecureOnly`), a user additionally must not have any method from the **unsecure** set registered — a passkey user who also keeps an SMS factor does not qualify.
- Qualifying users that are not yet group members are added; members that no longer qualify are removed (mirror sync).
- Guest users are never added or removed. Non-user group members (devices, service principals, nested groups) are never touched.

The target group should be managed exclusively by this runbook.

## Secure method groups

Each toggle controls which `methodsRegistered` values count as secure:

| Toggle | Default | Covered values |
| --- | --- | --- |
| Passkeys / FIDO2 security keys | on | `fido2SecurityKey`, `passKeyDeviceBound`, `passKeyDeviceBoundAuthenticator` |
| Platform credentials | on | `windowsHelloForBusiness`, `passKeyDeviceBoundWindowsHello`, `macOsSecureEnclaveKey` |
| Microsoft Authenticator app | on | `microsoftAuthenticatorPush`, `microsoftAuthenticatorPasswordless` |
| Software OTP | off | `softwareOneTimePasscode` |
| Hardware OTP | off | `hardwareOneTimePasscode` |
| Certificate-based authentication | on | `certificateBasedAuthentication` |

## Strict mode (SecureOnly)

With strict mode enabled, users with any of the following built-in unsecure methods never qualify:

`mobilePhone`, `alternateMobilePhone`, `officePhone`, `email`, `securityQuestion`

If a method ends up in both the secure and the unsecure set (only possible via the override parameters), unsecure wins — such users never qualify in strict mode. The runbook warns about this at startup.

## Exclusions

Excluded users never qualify regardless of their registered methods: they are never added to the target group and are removed if they are already members. The per-user report shows the reason in the `ExclusionReason` column.

### Exclude admin users (`ExcludeAdmins`, on by default)

Users holding an Entra ID directory role are excluded. This covers:

- **Active role assignments** (`roleManagement/directory/roleAssignments`)
- **PIM-eligible assignments** (`roleManagement/directory/roleEligibilitySchedules`, requires Entra ID P2 — when Graph reports the missing license, the runbook falls back to active assignments and logs a warning; any other error fails the job before the group is changed)
- **Role-assignable groups**: groups holding a role are expanded to their transitive user members

Background: when the target group drives **SSPR** and the SSPR administrator policy is disabled, admins in the group would still be forced to register a second factor once two SSPR methods are required. Keeping admins out of the group avoids this.

This option requires the additional Graph permission `RoleManagement.Read.Directory` for the managed identity.

### Exclusion group (`ExcludeGroupId`, optional)

Transitive user members of the configured group are excluded — intended for accounts that must never be managed by this sync, such as **break glass accounts** or **service accounts**. Nested groups are honored. The exclusion group must not be the target group itself.

### Individually excluded users (`ExcludeUserIds`, optional)

Individual users can be excluded directly via the multi-user picker — for one-off exclusions where a dedicated exclusion group is not worth maintaining. The list accepts user **object IDs** and **user principal names** (UPNs). Unresolvable entries (e.g. a deleted account) log a warning and are ignored, so a stale entry never breaks a scheduled sync. Any other lookup error (for example throttling or a missing permission) fails the job before the group is changed.

### Maintaining exclusions via Runbook Customization (without the pickers)

Both exclusion parameters can be pre-set centrally via [JSON-based Runbook Customization](https://docs.realmjoin.com/automation/runbooks/runbook-customization#json-based-customizing) (RealmJoin portal: **Settings** → **Runbook Customizations**) — useful when the exclusions are fixed for the tenant and should not be picked manually each time the runbook is started or scheduled:

```json
{
    "Runbooks": {
        "rjgit-org_security_sync-mfa-secure-users-to-group_scheduled": {
            "Parameters": {
                "ExcludeGroupId": {
                    "DefaultValue": "00000000-0000-0000-0000-000000000000",
                    "Hide": true
                },
                "ExcludeUserIds": {
                    "DefaultValue": [
                        "11111111-1111-1111-1111-111111111111",
                        "breakglass@contoso.com"
                    ],
                    "Hide": true
                }
            }
        }
    }
}
```

- **ExcludeGroupId** takes a single group **object ID** (GUID) as a plain string — copy it from the group's overview page in the Entra admin center or the RealmJoin portal.
- **ExcludeUserIds** takes a JSON **array of strings**; each entry can be a user **object ID** or a **UPN**. Entries are trimmed and deduplicated; the runbook resolves them at startup.
- **Recommended:** when the exclusions are maintained via Runbook Customization, also set `"Hide": true` on the parameter (as in the example above). This removes it from the start form entirely, so the centrally configured exclusions cannot be overridden in the UI when starting or scheduling the runbook. Without `Hide`, the configured values only appear pre-filled and can still be changed there.

## Method classification reference

Use the exact Graph values from this table when building the comma-separated override strings:

| `methodsRegistered` value | Friendly name | Classification | Covered by toggle (default) |
| --- | --- | --- | --- |
| `fido2SecurityKey` | FIDO2 security key | Secure | Passkeys / FIDO2 (on) |
| `passKeyDeviceBound` | Passkey (device-bound) | Secure | Passkeys / FIDO2 (on) |
| `passKeyDeviceBoundAuthenticator` | Passkey in Microsoft Authenticator | Secure | Passkeys / FIDO2 (on) |
| `windowsHelloForBusiness` | Windows Hello for Business | Secure | Platform credentials (on) |
| `passKeyDeviceBoundWindowsHello` | Passkey in Windows Hello | Secure | Platform credentials (on) |
| `macOsSecureEnclaveKey` | Platform Credential for macOS | Secure | Platform credentials (on) |
| `microsoftAuthenticatorPush` | Microsoft Authenticator (push notification) | Secure | Microsoft Authenticator app (on) |
| `microsoftAuthenticatorPasswordless` | Microsoft Authenticator (passwordless phone sign-in) | Secure | Microsoft Authenticator app (on) |
| `softwareOneTimePasscode` | Software OATH token (TOTP app) | Secure | Software OTP (off) |
| `hardwareOneTimePasscode` | Hardware OATH token | Secure | Hardware OTP (off) |
| `certificateBasedAuthentication` | Certificate-based authentication | Secure | Certificate-based authentication (on) |
| `mobilePhone` | Phone (SMS / voice call) | Unsecure | built-in unsecure list |
| `alternateMobilePhone` | Alternate phone (voice call) | Unsecure | built-in unsecure list |
| `officePhone` | Office phone (voice call) | Unsecure | built-in unsecure list |
| `email` | Email (SSPR only) | Unsecure | built-in unsecure list |
| `securityQuestion` | Security questions (SSPR only) | Unsecure | built-in unsecure list |
| `temporaryAccessPass` | Temporary Access Pass | Neutral | never qualifies, never disqualifies |

Unknown or future Graph values are treated as neutral unless explicitly listed in an override parameter.

## Override parameters

Both override parameters are hidden by default and intended for RealmJoin runbook customization:

- **SecureMethodsOverride** — comma-separated list of `methodsRegistered` values that defines the secure set. When set, **all** method group toggles are ignored. Example: `fido2SecurityKey,passKeyDeviceBound,passKeyDeviceBoundAuthenticator,windowsHelloForBusiness`
- **UnsecureMethodsOverride** — comma-separated list that replaces the built-in unsecure list. Only evaluated in strict mode. Example: `mobilePhone,alternateMobilePhone,officePhone,email,securityQuestion,softwareOneTimePasscode`

Unknown values produce a warning but are still evaluated, so future Graph values can be used before this documentation catches up.

## Output Data

Every run writes its results to the Output Data tab of the RealmJoin portal, where each table can be exported to Excel:

- *Summary* - the chosen configuration and the result counts: report entries, evaluated member users, qualifying users, previous members and the added and removed users (in dry run mode the users that would be added or removed; failed adds and removes are listed separately). A user who already was a member counts as added, one who already was gone counts as removed.
- *Changes* - every user added to or removed from the group (in dry run mode the pending changes) with the per-user method details

*Changes* has the same rows and columns as the report file and worksheet of the same name. A run without changes shows a status line instead of the *Changes* table. The evaluation of every member user is only in the report files (*All Users*): one row per user on every run would make the job output of large tenants too big.

## Report delivery

The **Report delivery** option in the run dialog decides whether the report is also delivered as files - especially useful for reviewing the very first run (ideally combined with the dry run mode):

- *Output Data only* (default): no report files, no email.
- *Also email the report*: sends the report to the recipient email address(es), which then is a required field. Requires the `RJReport.EmailSender` tenant setting (see the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings)).
- *Also create a download link*: uploads the report files to an Azure Storage Account and returns time-limited download links (uses the `RJReport.StorageAccount.*` tenant settings).
- *Also email & download link*: both.

With an email or a download link, **Report file format** selects CSV files, the Excel workbook or both. The option sets the hidden parameters `SendEmail` and `CreateDownloadLink`; schedules and API calls that pass these parameters directly work as before.

Schedules created before the **Report delivery** option existed keep their delivery. When such a schedule is opened for editing, the option shows *Output Data only* although the stored email or download link stays active; select the delivery again before saving so that the dialog matches what the schedule does.

Report files are only generated when email or a download link is selected. The report consists of:

- **mfa-secure-users-group-sync-changes.csv** - all performed (or, in dry run, pending) changes with per-user method details
- **mfa-secure-users-group-sync-all-users.csv** - the evaluation of every member user: registered methods, secure/unsecure classification, qualification, exclusion reason and group membership
- **mfa-secure-users-group-sync-report.xlsx** - the same data as a formatted Excel workbook: an "Info" cover sheet with the chosen parameters and result counts, a "Changes" worksheet (added users highlighted in green, removed in red) and an "All Users" worksheet

In large tenants the raw CSV files can exceed the email attachment size limit (Graph rejects mails at roughly 4 MB total). When the CSV files exceed a 2.5 MB budget, the email is sent with only the Excel workbook attached (which contains the complete data in compressed form) and a note explaining the omission; a failed full-size send is also retried automatically with the workbook only. The download link upload always includes all files regardless of size.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Notes and limitations

- The registration report requires an **Entra ID P1 or P2** license.
- PIM-eligible role assignments (admin exclusion) require an **Entra ID P2** license — without it, only active role assignments are excluded.
- If a list read fails (registration report, role assignments, members of a role-assignable group or of the exclusion group, current members of the target group), the job fails before the group is changed, so a sync never runs on incomplete data. The same applies when an admin role holder or an excluded user cannot be looked up.
- When no user qualifies but the target group has user members, a live run stops before any change, because an empty result is almost always a configuration error (for example a typo in `SecureMethodsOverride`). A dry run lists the members that would be removed; to empty the group on purpose, remove the members manually.
- The report does not include **disabled** or soft-deleted users — such accounts are removed from the group on the next run.
- Report data can lag behind recent registration changes; a newly registered method may take one sync cycle to be reflected.
- The runbook processes large tenants (20k+ users) via paged report reads and batched group writes with automatic throttling retries.

## Scheduling

The sync is idempotent — a single recurring schedule (e.g. daily) keeps the group up to date, and reruns after partial failures self-heal. Recommendation: run once with **Dry run (WhatIf)** enabled and review the job output before scheduling the runbook in live mode.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user'></a>

# User
<a name='user-avd'></a>

## AVD
<a name='user-avd-user-signout'></a>

### User Signout
#### Sign this user out of their AVD sessions

#### Description

Finds the Azure Virtual Desktop sessions of this user, active or disconnected, in all host pools of the configured subscriptions and signs the user out of them. Unsaved work in those sessions is lost.

#### Where to find

User \ AVD \ User Signout


[Back to Table of Content](#table-of-contents)

 
 

<a name='user'></a>

# User
<a name='user-collab'></a>

## Collab
<a name='user-collab-pre-provision-onedrive'></a>

### Pre Provision OneDrive
#### Request the OneDrive of this user before the first sign-in

#### Description

Requests the OneDrive of this user in SharePoint Online so it is available before the first sign-in. The account must be enabled and, when the license check is on, have a SharePoint service plan assigned. Nothing is requested if the OneDrive already exists. SharePoint creates the OneDrive in the background, usually within minutes and sometimes only after 24 hours, and the run does not wait for it.

#### Where to find

User \ Collab \ Pre Provision OneDrive

## How it works

On each run the runbook:

1. Connects to Microsoft Graph and SharePoint Online (PnP PowerShell) with the Automation account's managed identity. The SharePoint admin center URL is derived automatically from the tenant root site.
2. Reads the selected user (`UserName`) from Microsoft Entra ID and stops if the account does not exist or is **disabled**.
3. Optionally verifies that the user has an enabled **SharePoint** service plan (see [License check](#license-check)).
4. Checks whether the user's OneDrive already exists as an active site collection - if so, the run ends without sending a request.
5. Looks for a deleted OneDrive of the user in the tenant recycle bin and shows a warning if one is found.
6. Queues the OneDrive creation via `New-PnPPersonalSite` and prints the result.

The runbook is started from the user object in the RealmJoin portal, so the user is always preselected - there is no free-text input.

### Account must be enabled

SharePoint only creates a OneDrive for users who are allowed to sign in. Requests for blocked users are accepted but silently ignored, which would result in a misleading "queued" message. The runbook therefore aborts with an error when `accountEnabled` is `false`. Enable the account first and run the runbook again.

A sign-in block enforced by **Conditional Access** cannot be detected by the runbook.

### License check

With **Check the SharePoint license first?** (`CheckSharePointLicense`, enabled by default) the runbook aborts when the user has no enabled SharePoint service plan. The check evaluates the user's `assignedPlans`, so every license source counts:

- Microsoft 365 / Office 365 suites (e.g. E3, E5, F3, Business Standard)
- SharePoint Online Plan 1 / Plan 2 and OneDrive standalone plans
- Direct and group-based license assignments

If the check is disabled, the request is queued anyway - but SharePoint will not create the OneDrive as long as no SharePoint license is assigned. After assigning a license, allow some time for the assignment to take effect before running the runbook.

### Idempotent by design

- If the OneDrive already exists as an active site collection, the runbook reports `AlreadyProvisioned` and sends no request.
- Sending a request for a user who already has a OneDrive is harmless - SharePoint ignores it.

### Deleted OneDrive in the recycle bin

If a deleted OneDrive of the user (matched by the site owner) is found in the tenant recycle bin, the runbook shows a warning with the URL and deletion time. Restoring the existing OneDrive may be preferable to creating a new, empty one. The warning does not stop the run.

### Asynchronous provisioning

The runbook only **queues** the request; the OneDrive is created later by a SharePoint timer job. This usually takes a few minutes but can take up to 24 hours or longer. The runbook does not wait for completion - use the runbook **Check OneDrive Status** (Org \ Collab) to verify the result.

The runbook returns an object with `UserPrincipalName`, `Status` (`AlreadyProvisioned` or `ProvisioningRequested`), `OneDriveUrl` and `RequestedAt` (UTC).

### Prerequisites

The permissions on the **Office 365 SharePoint Online** API cannot be assigned by the automatic permission setup for Microsoft Graph. Grant them once per tenant to the Automation account's system-assigned managed identity before the first run.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user'></a>

# User
<a name='user-general'></a>

## General
<a name='user-general-assign-groups-by-template'></a>

### Assign Groups By Template
#### Add this user to a predefined set of groups

#### Description

Adds this user to one or more Entra ID groups. The groups come from a template that an administrator defines in the runbook customization, so the person running it picks a template instead of individual groups.

#### Where to find

User \ General \ Assign Groups By Template

## Define the templates via runbook customization

The templates the users can pick are defined once per tenant in the runbook customization. Each template presets the group list (`GroupsString`); `UseDisplaynames` decides whether that list holds object IDs (`false`) or display names (`true`).

```json
{
    "Templates": {
        "Options": [
            {
                "$id": "GroupsTemplates",
                "$values": [
                    {
                        "Display": "User template 1 (object IDs)",
                        "Customization": {
                            "Default": {
                                "GroupsString": "c1f8e69f-e6c0-4e7e-b49d-241046958aa3,98c19df0-0bc1-4236-92b9-12559e1127d3"
                            }
                        }
                    },
                    {
                        "Display": "User template 2 (display names)",
                        "Customization": {
                            "Default": {
                                "GroupsString": "app - Microsoft VC Redistributable 2013"
                            }
                        }
                    }
                ]
            }
        ]
    },
    "Runbooks": {
        "rjgit-user_general_assign-groups-by-template": {
            "ParameterList": [
                {
                    "Name": "GroupsTemplate",
                    "Select": {
                        "Options": {
                            "$ref": "GroupsTemplates"
                        }
                    }
                },
                {
                    "Name": "UseDisplaynames",
                    "Default": false
                }
            ]
        }
    }
}
```

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-assign-or-unassign-license'></a>

### Assign Or Unassign License
#### Assign or remove a license for this user via a license group

#### Description

Adds this user to a license assignment group or removes the user from it, which assigns or removes the license the group carries.

#### Where to find

User \ General \ Assign Or Unassign License


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-assign-windows365'></a>

### Assign Windows365
#### Provision a Windows 365 Cloud PC for this user

#### Description

Assigns this user the groups that trigger Windows 365 provisioning: the provisioning policy or Frontline assignment, the user settings policy and, for a dedicated Cloud PC, the license group. Optionally the user gets an email once the Cloud PC is ready, and a service ticket is opened by email when no licenses or Frontline seats are left.

#### Where to find

User \ General \ Assign Windows365

## Offer the policy and license groups as dropdowns

The provisioning policy, user settings policy and license group are plain text fields by default. Turn them into dropdowns with the group names of your tenant via runbook customization:

```json
"rjgit-user_general_assign-windows365": {
    "Parameters": {
        "cfgProvisioningGroupName": {
            "SelectSimple": {
                "cfg - Windows 365 - Provisioning - Win11": "cfg - Windows 365 - Provisioning - Win11",
                "cfg - Windows 365 - Provisioning - Win10": "cfg - Windows 365 - Provisioning - Win10"
            }
        },
        "cfgUserSettingsGroupName": {
            "SelectSimple": {
                "cfg - Windows 365 - User Settings - restore allowed": "cfg - Windows 365 - User Settings - restore allowed",
                "cfg - Windows 365 - User Settings - no restore": "cfg - Windows 365 - User Settings - no restore"
            }
        },
        "licWin365GroupName": {
            "SelectSimple": {
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB",
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB"
            }
        }
    }
}
```

The group name prefixes (`cfgProvisioningGroupPrefix`, `cfgUserSettingsGroupPrefix`) decide which groups count as provisioning or user settings groups; adjust them in the same place when your naming differs.

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-check-intune-enrollment-readiness'></a>

### Check Intune Enrollment Readiness
#### Check whether this user can enroll devices in Intune

#### Description

Checks whether this user is ready to enroll a device in Intune and reports Ready, Ready with warnings or Not ready together with the blockers found. The check covers the account status, the Intune license, the device enrollment limit, platform restrictions and Conditional Access policies that target device registration or enrollment. Nothing is changed. Details on the checks are in the runbook documentation (docs.realmjoin.com).

#### Where to find

User \ General \ Check Intune Enrollment Readiness

## Interpretation notes

- Checks performed: account state, Intune license and service plan, tenant MDM authority, device enrollment limit, platform restrictions, registered authentication methods, Conditional Access policies and, optionally, pilot group membership.
- Conditional Access is evaluated as a static "What If" against the enrollment sign-in for the selected `EnrollmentPlatform`; Entra's own What If tool remains the authority.
- Compliant-device requirements on "All resources" policies do not block enrollment (a documented Entra exemption); only policies targeting device registration or the Intune enrollment apps are treated as strict gates.
- Not evaluated statically: named locations, device filters, sign-in frequency and terms of use.
- Expired or already used Temporary Access Passes are not counted as usable methods.

## Prerequisites

The tenant MDM authority must be "intune" or "office365"; other values block every user.

## What is checked

The readiness verdict combines these checks:

- Account status (enabled, not blocked) and an Intune license assigned to the user.
- The tenant's device enrollment limit for the user and the platform restrictions of the enrollment configuration. The limit is the assigned limit configuration with the lowest priority number that targets All users or one of the user's groups (excluded groups are honored), falling back to the default limit, and is compared with the user's Intune-enrolled devices. The user's Entra registered and joined devices are also compared with the Entra setting *Maximum number of devices per user*. If the user's group memberships (while group-assigned limit configurations exist) or the Entra setting cannot be read, the affected limit is reported as a warning instead of being guessed.
- Conditional Access policies that explicitly target device registration or Intune enrollment. Policies that require a compliant device via *All resources* are exempted by Microsoft Entra design and therefore not counted as blockers.
- Platform-scoped policies and browser-only client-app requirements are evaluated against the chosen enrollment platform; with *All platforms* every platform is evaluated and reported separately.

The runbook only reads; it changes nothing on the user or the tenant.


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-list-group-memberships'></a>

### List Group Memberships
#### List the group memberships of this user

#### Description

Lists the groups this user is a member of, with filters for group type, membership type, role assignability, Teams, source and writeback. The result is shown as CSV text and as Output Data tables. The report can also be sent by email or provided as a download link. Nothing is changed.

#### Where to find

User \ General \ List Group Memberships

## Output and report delivery

Every run lists the matching groups as CSV text in the runbook output and writes two Output Data tables, which can be sorted, filtered and exported in the RealmJoin portal:

- `Summary` - the user, the selected filters, the number of direct group memberships and the number of groups matching the filters.
- `Group Memberships` - one row per matching group with the same columns as the CSV file and the `Group Memberships` worksheet. When no group matches, a status line is shown instead.

The **Report delivery** option adds report files on top:

- **Output Data only** (default) - no report files.
- **Also email the report** - the recipient address field (`EmailTo`) is shown and required, and the report is sent via email with the report file(s) attached.
- **Also create a download link** - the report file(s) are uploaded to an Azure Storage Account and a time-limited download link is returned.
- **Also email & download link** - both.

**Report file format** chooses CSV, XLSX or both for the report files. When no group matches the filters, no report files are created, uploaded or emailed.

The option sets the parameters `SendMail` and `CreateDownloadLink`. Schedules and API calls that pass these parameters directly keep working as before.

## Setup regarding the storage account

For the download link, the report files are uploaded to an Azure Storage Account. The target storage account is taken from the shared **RJReport** tenant settings, so it can be configured once and reused across all report runbooks:

- `RJReport.StorageAccount.ResourceGroup`
- `RJReport.StorageAccount.StorageAccountName`
- `RJReport.StorageAccount.SubscriptionId` (optional, recommended; see [Subscription of the Storage Account](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#subscription-of-the-storage-account))
- `RJReport.StorageAccount.LinkExpiryDays` (optional, defaults to 6)

The container name is configured per runbook (parameter `ContainerName`, default `user-group-memberships`). The managed identity of the Automation Account needs the `Reader and Data Access` role on the storage account.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery (parameter `SendMail`); a recipient (`EmailTo`) is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-list-group-ownerships'></a>

### List Group Ownerships
#### List the groups this user owns

#### Description

Lists the Entra ID groups this user owns, with their names, IDs and type (Microsoft 365, security or distribution). Every run shows the list as Output Data tables in the portal. Nothing is changed. The report can be sent by email or provided as a download link.

#### Where to find

User \ General \ List Group Ownerships

## Output Data and report delivery

Every run writes the result as Output Data tables, which can be sorted, filtered and exported in the RealmJoin portal:

- **Summary** - the number of groups the user owns, in total and per group type.
- **Group Ownerships** - one row per owned group with `DisplayName`, `ID` and `Type` (`M365`, `Security`, `Distribution` or `Other`), the same rows and columns as the report files. When the user owns no groups, a status line is shown instead.

The **Report delivery** option adds report files on top:

- **Output Data only** (default) - no report files.
- **Also email the report** - the recipient address field (`EmailTo`) is shown and required, and the report is sent via email with the report file(s) attached.
- **Also create a download link** - the report file(s) are uploaded to an Azure Storage Account and a time-limited download link is returned.
- **Also email & download link** - both.

**Report file format** chooses CSV, XLSX or both for the report files. Report files are only created when the user owns at least one group.

The option sets the parameters `SendMail` and `CreateDownloadLink`. Schedules and API calls that pass these parameters directly keep working as before. A schedule saved before the option existed opens with *Output Data only* selected but keeps its stored delivery until another option is chosen.

## Setup regarding the storage account

For the download link, the report files are uploaded to the Azure Storage Account configured in the shared `RJReport.StorageAccount.*` tenant settings (`ResourceGroup`, `StorageAccountName`, optionally `SubscriptionId` and `LinkExpiryDays`). The container name is configured per runbook (parameter `ContainerName`, default `user-group-ownerandmemberships`). The managed identity of the Automation Account needs the `Reader and Data Access` role on the storage account.

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-list-manager'></a>

### List Manager
#### Show the manager of this user

#### Description

Shows who is set as the manager of this user in Entra ID, with the manager's display name, email address and phone numbers. Nothing is changed.

#### Where to find

User \ General \ List Manager


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-offboard-user-permanently'></a>

### Offboard User Permanently
#### Permanently offboard this user

#### Description

Offboards this user for good: access is revoked, the account is disabled or deleted, licenses and groups are adjusted, and the group memberships can be exported before they are changed. Group ownerships, direct reports and sponsorships of guests can be handed over to a replacement. A deleted account can be restored for 30 days only.

#### Where to find

User \ General \ Offboard User Permanently

## Preset the offboarding policy via tenant settings

Most switches of this runbook are backed by tenant settings, so an organization can fix its offboarding policy once and hide the corresponding fields from the operators. The example below presets every switch and hides the fields; keep only the fields the operators should still decide per run.

```json
{
    "Settings": {
        "OffboardUserPermanently": {
            "userTypeRestriction": 0,
            "deleteUser": true,
            "disableUser": true,
            "revokeAccess": true,
            "exportGroupMemberships": true,
            "licensesMode": 0,
            "groupsMode": 0,
            "groupToAdd": "",
            "groupsToRemovePrefix": "",
            "replaceManagerReferences": true,
            "replaceSponsorReferences": true
        },
        "RJReport": {
            "StorageAccount": {
                "ResourceGroup": "rj-test-runbooks-01",
                "StorageAccountName": "rjrbexports01",
                "SubscriptionId": "00000000-0000-0000-0000-000000000000",
                "LinkExpiryDays": 6
            }
        }
    },
    "Runbooks": {
        "rjgit-user_general_offboard-user-permanently": {
            "ParameterList": [
                { "Name": "UserTypeSelector", "Hide": true },
                { "Name": "DisableUser", "Hide": true },
                { "Name": "RevokeAccess", "Hide": true },
                { "Name": "ChangeLicensesSelector", "Hide": true },
                { "Name": "ChangeGroupsSelector", "Hide": true },
                { "Name": "GroupToAdd", "Hide": true },
                { "Name": "GroupsToRemovePrefix", "Hide": true },
                { "Name": "CallerName", "Hide": true }
            ]
        }
    }
}
```

Meaning of the settings:

- `userTypeRestriction`: `0` allows all user types, `1` members only, `2` guests only. A mismatching user stops the run before any change.
- `deleteUser`: delete the account (`true`) or keep it (`false`).
- `disableUser`, `revokeAccess`: block sign-in and end the user's sessions.
- `exportGroupMemberships`: export the group memberships to the report storage account (see `RJReport.StorageAccount`) and return a download link before groups and licenses are changed.
- `licensesMode`: `0` keeps the directly assigned licenses, `2` removes all of them.
- `groupsMode`: `0` keeps the groups, `1` removes the groups starting with `groupsToRemovePrefix`, `2` removes all groups. Both `1` and `2` add or keep `groupToAdd`.
- `replaceManagerReferences`, `replaceSponsorReferences`: hand the user's direct reports and sponsorships over to the replacement person.

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-offboard-user-temporarily'></a>

### Offboard User Temporarily
#### Temporarily offboard this user

#### Description

Offboards this user for a while, for example for parental leave or a sabbatical. Sign-in is blocked, licenses and groups are adjusted, and the group memberships can be exported before they are changed. Group ownerships, direct reports and sponsorships of guests can be handed over to a replacement. The mailbox of this user keeps an Exchange Online license, so it is not deleted during the absence. The account itself stays.

#### Where to find

User \ General \ Offboard User Temporarily

## Preset the offboarding policy via tenant settings

Most switches of this runbook are backed by tenant settings, so an organization can fix its offboarding policy once and hide the corresponding fields from the operators. The example below presets every switch and hides the fields; keep only the fields the operators should still decide per run.

```json
{
    "Settings": {
        "OffboardUserTemporarily": {
            "userTypeRestriction": 0,
            "disableUser": true,
            "revokeAccess": true,
            "exportGroupMemberships": true,
            "licensesMode": 0,
            "groupsMode": 0,
            "groupToAdd": "",
            "groupsToRemovePrefix": "",
            "replaceManagerReferences": true,
            "replaceSponsorReferences": true
        },
        "RJReport": {
            "StorageAccount": {
                "ResourceGroup": "rj-test-runbooks-01",
                "StorageAccountName": "rjrbexports01",
                "SubscriptionId": "00000000-0000-0000-0000-000000000000",
                "LinkExpiryDays": 6
            }
        }
    },
    "Runbooks": {
        "rjgit-user_general_offboard-user-temporarily": {
            "ParameterList": [
                { "Name": "UserTypeSelector", "Hide": true },
                { "Name": "DisableUser", "Hide": true },
                { "Name": "RevokeAccess", "Hide": true },
                { "Name": "ChangeLicensesSelector", "Hide": true },
                { "Name": "ChangeGroupsSelector", "Hide": true },
                { "Name": "GroupToAdd", "Hide": true },
                { "Name": "GroupsToRemovePrefix", "Hide": true },
                { "Name": "CallerName", "Hide": true }
            ]
        }
    }
}
```

Meaning of the settings:

- `userTypeRestriction`: `0` allows all user types, `1` members only, `2` guests only. A mismatching user stops the run before any change.
- `disableUser`, `revokeAccess`: block sign-in and end the user's sessions.
- `exportGroupMemberships`: export the group memberships to the report storage account (see `RJReport.StorageAccount`) and return a download link before groups and licenses are changed.
- `licensesMode`: `0` keeps the directly assigned licenses, `2` removes all of them.
- `groupsMode`: `0` keeps the groups, `1` removes the groups starting with `groupsToRemovePrefix`, `2` removes all groups. Both `1` and `2` add or keep `groupToAdd`.
- `replaceManagerReferences`, `replaceSponsorReferences`: hand the user's direct reports and sponsorships over to the replacement person.

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).

## Exchange Online license check

Exchange Online deletes a user mailbox 30 days after its last Exchange Online license is removed. Removing the directly assigned licenses or removing license groups therefore loses the mail of anyone who is away for longer.

Before it changes anything, the runbook checks which licenses the user keeps after the planned changes: the directly assigned licenses, the licenses of the groups that stay and the licenses of "Group to add or keep". When the user has a mailbox and none of these licenses includes an Exchange Online mailbox plan, the run stops without a change and names the licenses that would be removed.

- Set "Group to add or keep" to a group that assigns an Exchange Online license, for example Exchange Online Plan 1, to keep the mailbox during the absence.
- When the user does not hold the license of that group yet, the runbook reads the tenant's subscriptions to check it. Without the optional permission for this check (see Permissions) the run stops in that case.
- Shared mailboxes and users without a mailbox are not checked.

When removing a group or the licenses fails, the runbook carries on with the other steps and then ends as failed, listing the steps that need a manual check.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-reprovision-windows365'></a>

### Reprovision Windows365
#### Reprovision the Windows 365 Cloud PC of this user

#### Description

Reprovisions the existing Windows 365 Cloud PC of this user. The Cloud PC is rebuilt from scratch with the same license, so everything stored on it is lost; the user keeps the assignment. Optionally the user gets an email when the reprovisioning starts.

#### Where to find

User \ General \ Reprovision Windows365

## Offer the license groups as a dropdown

The license group is a text field by default. Offer the license groups of your tenant as a dropdown via runbook customization:

```json
"rjgit-user_general_reprovision-windows365": {
    "Parameters": {
        "licWin365GroupName": {
            "SelectSimple": {
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB",
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB"
            }
        }
    }
}
```

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-resize-windows365'></a>

### Resize Windows365
#### Resize the Windows 365 Cloud PC of this user

#### Description

Moves the Windows 365 Cloud PC of this user to a different size by removing the current license assignment and provisioning a new Cloud PC with the new license. The old Cloud PC is deprovisioned, so data stored only on it is lost; ask the user to back up first. Optionally the user gets an email when the new Cloud PC is ready.

#### Where to find

User \ General \ Resize Windows365

## Offer the license groups as dropdowns

Both license fields are text fields by default. Offer the license groups of your tenant as dropdowns via runbook customization (the same list for the current and the new license):

```json
"rjgit-user_general_resize-windows365": {
    "Parameters": {
        "currentLicWin365GroupName": {
            "SelectSimple": {
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB",
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB"
            }
        },
        "newLicWin365GroupName": {
            "SelectSimple": {
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB",
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB"
            }
        }
    }
}
```

The resize runs the *Unassign Windows 365* and *Assign Windows 365* runbooks in sequence; their Azure Automation names are preset in the hidden parameters `unassignRunbook` and `assignRunbook`.

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-general-unassign-windows365'></a>

### Unassign Windows365
#### Remove the Windows 365 Cloud PC of this user

#### Description

Removes the Windows 365 license or Frontline assignment of this user and, unless another Cloud PC remains, the provisioning and user settings groups, which deprovisions the Cloud PC. Data stored only on the Cloud PC is lost. Optionally the grace period is skipped so the Cloud PC is deleted right away.

#### Where to find

User \ General \ Unassign Windows365

## Offer the license groups as a dropdown

The license field is a text field by default. Offer the license groups (or Frontline provisioning policy groups) of your tenant as a dropdown via runbook customization:

```json
"rjgit-user_general_unassign-windows365": {
    "Parameters": {
        "licWin365GroupName": {
            "SelectSimple": {
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 128 GB",
                "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB": "lic - Windows 365 Enterprise - 2 vCPU 4 GB 256 GB"
            }
        }
    }
}
```

The group name prefixes (`cfgProvisioningGroupPrefix`, `cfgUserSettingsGroupPrefix`, `licWin365GroupPrefix`) decide which of the user's groups count as Windows 365 groups; adjust them in the same place when your naming differs.

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user'></a>

# User
<a name='user-mail'></a>

## Mail
<a name='user-mail-add-or-remove-email-address'></a>

### Add Or Remove Email Address
#### Add an email address to this user's mailbox or remove one

#### Description

Adds an alias address to the mailbox of this user or removes one. A new or existing address can also be made the primary address that outgoing mail is sent from.

#### Where to find

User \ Mail \ Add Or Remove Email Address


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-add-or-remove-shared-mailbox-access'></a>

### Add Or Remove Shared Mailbox Access
#### Grant or remove this user's access to several shared mailboxes

#### Description

Gives this user full access, Send As or Send on Behalf on the selected shared mailboxes in one run, or removes that access again. The current access is shown before and after the change, and a failure on one mailbox does not stop the others. Mailboxes that are not shared mailboxes are skipped, and explicit Deny entries are never changed.

#### Where to find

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



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-assign-owa-mailbox-policy'></a>

### Assign Owa Mailbox Policy
#### Assign an Outlook on the web policy to this user's mailbox

#### Description

Assigns an Outlook on the web (OWA) mailbox policy to the mailbox of this user. Policies switch features on or off, for example email signatures in the web client or the Bookings add-in for people who create Bookings appointments. Get current assignment shows the policy in place without changing it.

#### Where to find

User \ Mail \ Assign Owa Mailbox Policy


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-convert-to-shared-mailbox'></a>

### Convert To Shared Mailbox
#### Convert this user's mailbox to a shared mailbox or back

#### Description

Turns the mailbox of this user into a shared mailbox, or turns a shared mailbox back into a regular user mailbox. When converting to shared, a delegate can get full access and the user's group memberships can be removed. A license group can be assigned when the mailbox needs an Exchange Online Plan 2. Turning it back removes the full access, send as and send on behalf permissions of all other users. A Bookings mailbox or another type that Exchange Online cannot convert stops the run before anything changes.

#### Where to find

User \ Mail \ Convert To Shared Mailbox


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-delegate-full-access'></a>

### Delegate Full Access
#### Grant or remove full access to this user's mailbox

#### Description

Grants one or more people full access to the mailbox of this user, or removes that access again. Optionally the mailbox opens automatically in the delegates' Outlook. The permissions are shown before and after the change, and a failure for one delegate does not stop the others.

#### Where to find

User \ Mail \ Delegate Full Access

## How it works

On each run the runbook:

1. Connects to Exchange Online with the Automation account's managed identity.
2. Verifies that the selected mailbox owner (`UserName`) actually has a mailbox - if not, the run stops before anything is changed.
3. Resolves every selected delegate to its primary SMTP address and drops duplicates and the mailbox owner itself.
4. Reads and prints the current **FullAccess** delegations on the mailbox (the *status quo*).
5. Grants or removes FullAccess for each remaining delegate, one at a time.
6. Re-reads the mailbox permissions and prints the resulting state plus a per-run summary.

The runbook only ever touches the **FullAccess** right on the one selected mailbox. Send As, Send on Behalf and folder-level permissions are not affected.

### Selecting delegates

The **Delegate access to** field is a **multi-select** user picker. Select as many delegates as needed - all of them receive the same action (*Grant access* or *Remove access*) and the same AutoMapping setting from the form in a single run.

The picker is restricted to member accounts (`userType eq 'Member'`), so guest accounts are not offered. It hands over each selected delegate as a **user principal name**, so the very first log line already reads as a list of UPNs instead of raw object IDs. Each value is then resolved against Exchange Online, and from the preflight step onward all output shows the delegate's primary SMTP address.

Two picker entries that resolve to the same mailbox are de-duplicated, and a delegate that resolves to the mailbox owner is dropped with a warning - a mailbox cannot be delegated to itself.

### What gets changed

- **Grant access (`Remove` = false):** `Add-MailboxPermission` with `-AccessRights FullAccess` for each delegate.
- **Remove access (`Remove` = true):** `Remove-MailboxPermission` with `-AccessRights FullAccess -InheritanceType All` for each delegate.

### AutoMapping

**`AutoMapping`** is only evaluated when granting access; the portal hides the field when *Remove access* is selected. With AutoMapping enabled, Outlook adds the delegated mailbox to the delegate's profile automatically - but only after the client re-creates the mapping, which can take a while. Existing grants are not re-written to change their AutoMapping value; remove the delegation and grant it again if the mapping behaviour must change.

### Idempotent by design

Nothing is done twice and nothing fails just because it was already true:

- Granting access to a delegate who already holds FullAccess is reported as *unchanged*, not as an error.
- Removing access from a delegate who has no FullAccess entry is reported as *unchanged*, not as an error.
- When the pre-change snapshot cannot classify an existing permission entry, the runbook does **not** take the shortcut - it calls Exchange Online and lets its response decide, so a removable delegation is never silently skipped.

### Partial results

Delegates are processed independently:

- A delegate **without a mailbox** is skipped during the preflight check and counted as *skipped*; the remaining delegates are still processed. If none of the selected delegates has a mailbox, the run stops.
- A delegate whose change **fails** is reported with a targeted reason (directory-replication delay, insufficient Exchange Online permissions on the managed identity, a permission inherited from a group, or a shared/unlicensed mailbox) and the loop continues with the rest.

Every run ends with a summary line in the form `Summary: <changed>, <unchanged>, <failed>, <skipped (no mailbox)>`, followed by the resulting FullAccess delegations on the mailbox.

If **any** delegate failed, the runbook itself reports a failure. This is deliberate: with a multi-select picker, a partial success reported as a clean run would hide delegates that never received access.

### Limitations

- **Inherited permissions cannot be removed.** A FullAccess right that comes from a role group or security group membership is shown as *inherited* but cannot be revoked here - adjust the group membership or role assignment instead.
- **Only explicit Allow grants are managed.** An explicit **Deny** entry on the mailbox is displayed for transparency, but the runbook never adds or removes one.

### Prerequisites

The Automation account's managed identity connects to Exchange Online via `Connect-RjRbExchangeOnline` and needs:

- the `Exchange.ManageAsApp` application permission on *Office 365 Exchange Online*, and
- the **Exchange Administrator** role (or an equivalent Exchange Online RBAC role that includes `Add-MailboxPermission` and `Remove-MailboxPermission`).

The runbook makes no Microsoft Graph calls - the user picker is a portal-side annotation only, so no Graph application permissions are required.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-delegate-send-as'></a>

### Delegate Send As
#### Grant or revoke Exchange SendAs permission on a mailbox for one or more delegates

#### Description

Grants or removes SendAs permission on the selected user's mailbox to one or more delegate users. The runbook displays current SendAs delegations before and after the change, processes each delegate independently, and reports a summary of successes, failures and skipped delegates. SendAs permission allows the delegate to send email that appears to come from the mailbox owner.

#### Where to find

User \ Mail \ Delegate Send As

## How it works

On each run the runbook:

1. Connects to Exchange Online with the Automation account's managed identity.
2. Verifies that the selected mailbox owner (`UserName`) actually has a mailbox - if not, the run stops before anything is changed.
3. Resolves every selected delegate to its primary SMTP address and drops duplicates and the mailbox owner itself.
4. Reads and prints the current **SendAs** delegations on the mailbox (the *status quo*).
5. Grants or removes SendAs for each remaining delegate, one at a time.
6. Re-reads the recipient permissions and prints the resulting state plus a per-run summary.

The runbook only ever touches the **SendAs** right on the one selected mailbox. Full Access, Send on Behalf and folder-level permissions are not affected.

### Selecting delegates

The **Delegate access to** field is a **multi-select** user picker. Select as many delegates as needed - all of them receive the same action (*Grant access* or *Remove access*) from the form in a single run.

The picker is restricted to member accounts (`userType eq 'Member'`), so guest accounts are not offered. It hands over each selected delegate as a **user principal name**, so the very first log line already reads as a list of UPNs instead of raw object IDs. Each value is then resolved against Exchange Online, and from the preflight step onward all output shows the delegate's primary SMTP address.

Two picker entries that resolve to the same mailbox are de-duplicated, and a delegate that resolves to the mailbox owner is dropped with a warning - a mailbox cannot be delegated to itself.

### What gets changed

- **Grant access (`Remove` = false):** `Add-RecipientPermission` with `-AccessRights SendAs` for each delegate.
- **Remove access (`Remove` = true):** `Remove-RecipientPermission` with `-AccessRights SendAs` for each delegate.

SendAs lets the delegate send messages that appear to come **from the mailbox owner** - the recipient sees only the owner's address as the sender. This differs from *Send on Behalf*, which shows "delegate on behalf of owner", and from *Full Access*, which grants read access to the mailbox contents but no ability to send as the owner. Granting SendAs does **not** give the delegate access to the mailbox itself.

### Idempotent by design

Nothing is done twice and nothing fails just because it was already true:

- Granting SendAs to a delegate who already holds it is reported as *unchanged*, not as an error.
- Removing SendAs from a delegate who has no such entry is reported as *unchanged*, not as an error.
- When the pre-change snapshot cannot classify an existing permission entry, the runbook does **not** take the shortcut - it calls Exchange Online and lets its response decide, so a removable delegation is never silently skipped.

### Partial results

Delegates are processed independently:

- A delegate **without a mailbox** is skipped during the preflight check and counted as *skipped*; the remaining delegates are still processed. If none of the selected delegates has a mailbox, the run stops.
- A delegate whose change **fails** is reported with a targeted reason (directory-replication delay, insufficient Exchange Online permissions on the managed identity, an ambiguous recipient, or a shared/unlicensed mailbox) and the loop continues with the rest.

Every run ends with a summary line in the form `Summary: <changed>, <unchanged>, <failed>, <skipped (no mailbox)>`, followed by the resulting SendAs delegations on the mailbox.

If **any** delegate failed, the runbook itself reports a failure. This is deliberate: with a multi-select picker, a partial success reported as a clean run would hide delegates that never received access.

### Mailbox identity resolution

The target mailbox is looked up once with `Get-EXOMailbox` and then addressed by its **primary SMTP address** for every permission operation. Exchange Online's `Identity` property is the mailbox *Name*, which is derived from the display name and is not unique - if any other recipient in the tenant carries the same name, Exchange rejects the call with *"&lt;name&gt; doesn't represent a unique recipient"*. This is common for shared mailboxes. A primary SMTP address cannot be duplicated across recipients, so it is used instead.

If an ambiguity error still occurs, the runbook reports it explicitly and points at the duplicate recipient rather than showing the raw Exchange exception.

### Limitations

- **Only explicit Allow grants are managed.** An explicit **Deny** entry on the mailbox is displayed for transparency, but the runbook never adds or removes one.
- **Distribution groups and mail-enabled security groups are not offered as delegates.** The picker resolves member user accounts, and every delegate must have a mailbox to pass the preflight check.
- **Unlike Full Access, SendAs has no AutoMapping option.** There is nothing for Outlook to map, so no such parameter exists on this runbook.

### Prerequisites

The Automation account's managed identity connects to Exchange Online via `Connect-RjRbExchangeOnline` and needs:

- the `Exchange.ManageAsApp` application permission on *Office 365 Exchange Online*, and
- the **Exchange Administrator** role (or an equivalent Exchange Online RBAC role that includes `Add-RecipientPermission` and `Remove-RecipientPermission`).

`Exchange.ManageAsApp` is a broad, admin-equivalent grant. It is used here because Exchange Online offers no narrower app-only permission that covers recipient permission management - it is the minimal available scope for this operation, not a convenience choice.

The runbook makes no Microsoft Graph calls - the user picker is a portal-side annotation only, so no Graph application permissions are required.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-delegate-send-on-behalf'></a>

### Delegate Send On Behalf
#### Grant or remove Send on Behalf permission on this user's mailbox

#### Description

Lets another person send email on behalf of this user, so recipients see the delegate's name with "on behalf of" this user, or removes that permission again. The resulting list of trustees is shown after the change.

#### Where to find

User \ Mail \ Delegate Send On Behalf


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-hide-or-unhide-in-addressbook'></a>

### Hide Or Unhide In Addressbook
#### Hide this user's mailbox in the address book or show it

#### Description

Hides the mailbox of this user from the global address list or shows it again. A hidden mailbox still receives email; it just does not appear when people browse the address book. The change can take up to 72 hours to show in the address list.

#### Where to find

User \ Mail \ Hide Or Unhide In Addressbook


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-list-mailbox-permissions'></a>

### List Mailbox Permissions
#### List who has access to this user's mailbox

#### Description

Shows who has permissions on the mailbox of this user: full access, Send As and Send on Behalf, each as a table in the Output Data tab. Works for shared mailboxes as well. Nothing is changed.

#### Where to find

User \ Mail \ List Mailbox Permissions


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-list-room-mailbox-configuration'></a>

### List Room Mailbox Configuration
#### Show the booking configuration of this room mailbox

#### Description

Shows the room details and the calendar processing settings of this room mailbox, such as how booking requests are handled. It also lists the resource delegates who approve requests and the users and groups that may book the room directly or only request it. Nothing is changed.

#### Where to find

User \ Mail \ List Room Mailbox Configuration


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-manage-archive-mailbox'></a>

### Manage Archive Mailbox
#### Enable, disable or check the archive mailbox of this user

#### Description

Enables or disables the in-place archive mailbox of this user, or shows its current status. Nothing changes when the mailbox is already in the requested state. When enabling, an archive that was disabled within the last 30 days is reconnected instead of creating a new one.

#### Where to find

User \ Mail \ Manage Archive Mailbox


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-remove-mailbox'></a>

### Remove Mailbox
#### Permanently delete this shared mailbox, room or Bookings calendar

#### Description

Deletes this shared mailbox, room mailbox or Bookings calendar for good. Before deleting, the runbook checks that the mailbox really is one of these types; regular user mailboxes are refused. The mailbox and its content are not recoverable afterwards.

#### Where to find

User \ Mail \ Remove Mailbox


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-set-out-of-office'></a>

### Set Out Of Office
#### Set or remove automatic replies for this user

#### Description

Turns on automatic replies for the mailbox of this user, with separate messages for people inside and outside the organization and for a period you choose. A matching out-of-office entry can be added to the calendar. Existing automatic replies can also be switched off again; a calendar entry created earlier is not removed.

#### Where to find

User \ Mail \ Set Out Of Office


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-mail-set-room-mailbox-configuration'></a>

### Set Room Mailbox Configuration
#### Configure the booking rules and booking delegates of this room mailbox

#### Description

Sets the booking rules of this room mailbox: who may book it directly, who needs the approval of a booking delegate, and how requests are processed. It also sets recurring meetings, conflicts, the booking window, the maximum meeting length and the capacity. All booking rules are written as shown. The booking group, the booking delegates and the capacity change only when a value is given.

#### Where to find

User \ Mail \ Set Room Mailbox Configuration

## Booking modes

"Who may book the room" and the fields shown with "Restricted" decide what happens to a meeting request:

- **Everyone** - every user books the room directly; the request is accepted when the room is free.
- **Restricted with a booking group** - members of the "Booking group" book directly. Requests from everyone else are declined.
- **Restricted with "Let everyone else request the room?"** - requests from users outside the booking group go to the booking delegates, who approve or decline them. Leave the "Booking group" empty when the booking delegates decide every request. This is the same as the option "Select delegates who can accept or decline booking requests" in the Exchange admin center.

Booking delegates get requests only with the request processing "Auto accept". With "Auto update" Exchange marks requests as tentative and sends nothing to the delegates. The runbook warns about both cases and about a run that switches off an existing delegate approval.

## Booking delegates

- A booking delegate approves or declines requests for the room in their own mailbox. They need no full access to the room mailbox; Exchange grants them Send on Behalf on its own. Grant full access with the runbook "Delegate Full Access" only when someone has to work in the room mailbox itself.
- "Booking delegate change" decides what happens with the users selected in "Booking delegates": Add keeps the current delegates and adds the selected ones, Replace makes the selected users the only delegates, Remove takes them off the list. With no users selected the delegates stay as they are.
- Users without a mailbox are skipped with a warning. Current delegates whose name does not resolve to exactly one recipient are kept unchanged.
- The runbook "List Room Mailbox Configuration" shows the current booking delegates, the booking group and the request settings of a room.

## Notes and limitations

- Every run writes all booking rules as shown in the dialog. Running the runbook only to change the capacity therefore also resets "Who may book the room" to the selected option.
- An empty "Booking group" keeps the current group; the runbook cannot clear it.
- Tenant-wide defaults for the booking rules can be set as RealmJoin settings: `RoomMailbox.AllBookInPolicy`, `RoomMailbox.AllRequestInPolicy`, `RoomMailbox.AllowRecurringMeetings`, `RoomMailbox.AutomateProcessing`, `RoomMailbox.BookingWindowInDays`, `RoomMailbox.MaximumDurationInMinutes` and `RoomMailbox.AllowConflicts`. A field with a setting is shown read-only in the dialog. See [Settings](https://docs.realmjoin.com/automation/runbooks/runbook-customization#settings) in the Runbook Customization Guide.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user'></a>

# User
<a name='user-phone'></a>

## Phone
<a name='user-phone-disable-teams-phone'></a>

### Disable Teams Phone
#### Remove Teams phone number and voice policies from this user

#### Description

Takes the assigned phone number away from this user and clears the Teams voice policies, so the user can no longer make or receive phone calls through Teams.

#### Where to find

User \ Phone \ Disable Teams Phone


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-phone-get-teams-user-info'></a>

### Get Teams User Info
#### Show the Teams voice setup of this user

#### Description

Shows the telephony setup of this user in Teams: the assigned phone number, call forwarding, voicemail, the assigned voice policies and call queue membership. Nothing is changed.

#### Where to find

User \ Phone \ Get Teams User Info


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-phone-grant-teams-user-policies'></a>

### Grant Teams User Policies
#### Assign Teams voice and meeting policies to this user

#### Description

Assigns Teams policies to this user: voice routing, dial plan, calling, IP phone, voicemail, meeting and live event policies. Only the policies you fill in are changed. Enter Global (Org Wide Default) to remove an assignment and fall back to the tenant default.

#### Where to find

User \ Phone \ Grant Teams User Policies


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-phone-set-teams-permanent-call-forwarding'></a>

### Set Teams Permanent Call Forwarding
#### Forward this user's calls immediately or turn forwarding off

#### Description

Sets up immediate call forwarding for this Teams Enterprise Voice user to another Teams user, a phone number, voicemail or the user's own delegates. It can also switch immediate forwarding off again. Unanswered-call handling is turned off at the same time.

#### Where to find

User \ Phone \ Set Teams Permanent Call Forwarding


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-phone-set-teams-phone'></a>

### Set Teams Phone
#### Assign a phone number and voice policies to this user

#### Description

Assigns a phone number to this Teams user and optionally sets the voice routing policy, dial plan, calling policy and IP phone policy. Only the policies you fill in are changed. Enter Global (Org Wide Default) to remove an assignment and fall back to the tenant default.

#### Where to find

User \ Phone \ Set Teams Phone


[Back to Table of Content](#table-of-contents)

 
 

<a name='user'></a>

# User
<a name='user-privileged'></a>

## Privileged
<a name='user-privileged-create-temporary-access-pass'></a>

### Create Temporary Access Pass
#### Create a Temporary Access Pass for this user, also for admin accounts

#### Description

Creates a Temporary Access Pass (TAP) for this user, also when the user holds an Entra ID admin role or is in a role-assignable group. Only members of the group set for privileged runbooks in the tenant settings can run it; for anyone else it stops without a change. Any existing pass is removed first and the new pass is shown in the runbook output. Optionally the user is emailed the pass.

#### Where to find

User \ Privileged \ Create Temporary Access Pass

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



[Back to Table of Content](#table-of-contents)

 
 

<a name='user'></a>

# User
<a name='user-security'></a>

## Security
<a name='user-security-confirm-or-dismiss-risky-user'></a>

### Confirm Or Dismiss Risky User
#### Confirm this user as compromised or dismiss the risk

#### Description

Tells Microsoft Entra ID Protection what to do with the risk flagged on this user. Confirm compromise marks the account as compromised, which sets the user risk to high. Dismiss risk clears the flag when the activity was legitimate.

#### Where to find

User \ Security \ Confirm Or Dismiss Risky User


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-security-create-temporary-access-pass'></a>

### Create Temporary Access Pass
#### Create a Temporary Access Pass for this user

#### Description

Creates a Temporary Access Pass (TAP) for this user, so they can sign in and set up their authentication methods without a password. Any existing pass is removed first and the new pass is shown in the runbook output. Users with an Entra ID admin role, active or eligible, or in a role-assignable group are refused. For them, use the runbook of the same name in the category Privileged. Optionally the user is emailed the pass.

#### Where to find

User \ Security \ Create Temporary Access Pass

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



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-security-enable-or-disable-password-expiration'></a>

### Enable Or Disable Password Expiration
#### Turn password expiration on or off for this user

#### Description

Sets whether the password of this user expires. Turning expiration off keeps the current password valid indefinitely, for example for service or shared accounts; turning it on restores the tenant's default expiration.

#### Where to find

User \ Security \ Enable Or Disable Password Expiration


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-security-list-mfa-methods'></a>

### List MFA Methods
#### List the MFA and authentication methods of this user

#### Description

Shows every authentication method registered for this user in Entra ID, including the phone numbers of phone-based methods. Phone numbers can be masked to their last four digits. Optionally the user gets an email that an administrator has looked at their methods. Nothing is changed.

#### Where to find

User \ Security \ List MFA Methods

## Privacy and audit

This runbook reads sensitive identity data: the registered MFA methods of a user, including phone numbers. Phone numbers are masked by default. Set `MaskPhoneNumbers` to `false` only when the full numbers are required for legitimate support purposes; the action is logged together with the caller name.

## Activate user notification

This runbook can optionally send a notification email to the target user informing them that their MFA methods were retrieved by an administrator. To enable this, you need to activate user notification in the runbook customization.

The json configuration for this is as follows:

```json
"rjgit-user_security_list-mfa-methods": {
    "parameters": {
        "UserName": {
            "Hide": true
        },
        "NotifyUser": {
            "Default": true,
            "Hide": true
        },
        "MaskPhoneNumbers": {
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
        "LanguageOverride": {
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

Sending a notification email is optional and only happens when `NotifyUser` is enabled. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-security-list-signin-events'></a>

### List Signin Events
#### Show the recent sign-ins of this user and their failures

#### Description

Lists the Entra ID sign-ins of this user for the chosen number of days with application, time, result, client app, device and location. Failures are summed up per application so support can see where sign-ins go wrong, and failed sign-ins also show the IP address. The report can be sent by email or provided as a download link.

#### Where to find

User \ Security \ List Signin Events

## Common use cases

- Investigate which application generates sign-in failures for a specific user and why, grouped by error code.
- Narrow the results with `ApplicationName` (partial match) or `FailedSignInsOnly` when a user reports access issues.
- Export the sign-in data to CSV or Excel for further analysis when the event count is too large to read in the portal.

## Behaviour

- Sign-in log data is retrieved from the Microsoft Graph beta endpoint, because sign-in event type filtering and the retrieval of non-interactive sign-ins require beta-only properties (`signInEventTypes`, `authenticationRequirement`).
- The results are written to the **Output Data** tab of the job on every run: a summary, the per-application summary, the failed sign-ins and, unless only failed sign-ins are requested, all sign-ins. The console shows the counts.
- Non-interactive sign-ins vastly outnumber interactive ones; the sign-in tables in the Output Data tab are capped at the 250 most recent entries, but the exported report files always contain the full result set.

## Required license and permissions

Reading sign-in logs through the Microsoft Graph API requires an **Entra ID P1 or P2 license** in the tenant. Tenants without it receive a 403 error from the sign-in log query even when all Graph permissions are granted. With P1/P2, sign-in logs are retained for up to 30 days; the 7-day retention of the free tier applies to the Entra portal, not to this runbook.

If the sign-in log query returns a 403 although `AuditLog.Read.All` is granted and the tenant is licensed, some tenants additionally require `Directory.Read.All` on the Entra reporting API. Granting it is the known workaround; it is not declared by default because it grants read access to every directory object.

## Report delivery

Report files are only generated when a delivery method is selected via the **Report delivery** option (email and/or download link). With *Output Data only* selected, no report files are created and the sign-in analysis is read in the Output Data tab of the job in the RealmJoin portal. Email delivery and download link generation are independent and can be combined.

For the download link, the report files are uploaded to the Azure storage account configured in the `RJReport.StorageAccount.*` tenant settings, and time-limited SAS download links are returned. The storage upload authenticates with the Automation account's managed identity; that identity needs the **Reader and Data Access** RBAC role on the target storage account (this is an Azure RBAC assignment, not a Graph application permission).

## Setup regarding email sending

Sending an email report is optional and only happens when *Also email the report* or *Also email & download link* is selected as report delivery; a recipient is then required. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## Interpreting the results

Entra counts some sign-in interrupts as errors (for example 50140 "Keep me signed in", 50058 and 50076), so they appear as failures and are included in the per-application failure rate. Check the failure reason before treating a high failure rate as a genuine problem. Error codes are Entra ID sign-in error codes; look them up at [https://login.microsoftonline.com/error](https://login.microsoftonline.com/error).

Sign-in log data typically lags ~15 minutes but can take up to 2 hours for some records - a very recent sign-in may not yet appear. All timestamps are shown in UTC.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-security-reset-mfa'></a>

### Reset MFA
#### Remove this user's app, phone, OATH and FIDO2 MFA methods

#### Description

Removes the authenticator app, phone, software OATH token and FIDO2 security key methods of this user, so they have to register MFA again at the next sign-in. Optionally the user gets an email about the reset.

#### Where to find

User \ Security \ Reset MFA

## Activate user notification

This runbook can optionally send a notification email to the target user informing them that their MFA methods were reset by an administrator. To enable this, you need to activate user notification in the runbook customization.

The json configuration for this is as follows:

```json
"rjgit-user_security_reset-mfa": {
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
        "LanguageOverride": {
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

Sending a notification email is optional and only happens when `NotifyUser` is enabled. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-security-reset-password'></a>

### Reset Password
#### Set a new password for this user

#### Description

Sets a new password for this user in Entra ID and shows it in the output. A disabled account can be enabled once the new password is set, and the user can be made to choose their own password at the next sign-in.

#### Where to find

User \ Security \ Reset Password

## Users with administrator roles

Entra ID protects users who hold an administrator role from changes by lower-privileged administrators. With the User Administrator role, the RealmJoin managed identity can reset the password and enable the account of users without administrator roles and of users with a few roles such as Helpdesk Administrator, Password Administrator, Groups Administrator or User Administrator.

For users with any other role, for example Power Platform Administrator, Exchange Administrator or Global Administrator, and for members and owners of role-assignable groups, Entra ID requires a Privileged Authentication Administrator or Global Administrator. The run then stops with "Insufficient privileges" and names the roles of the user. Reset the password of such a user in the Entra admin center with a Privileged Authentication Administrator or Global Administrator account.

Granting one of these two roles to the RealmJoin managed identity is not recommended, because both can also reset the credentials of Global Administrators. Microsoft lists which role can reset which administrator's password in [Who can reset passwords](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/privileged-roles-permissions#who-can-reset-passwords).

### Roles in the job output

Before anything changes, the job output lists the Entra ID roles assigned directly to the user. This needs the optional permission for the administrator role check; without it the output shows "could not be read" and the run continues.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-security-revoke-or-restore-access'></a>

### Revoke Or Restore Access
#### Block this user's sign-in and sessions, or restore access

#### Description

Blocks this user from signing in and ends the current sessions, for example during an incident. Access tokens that were already issued stay valid until they expire, usually within an hour; apps with continuous access evaluation, such as Exchange Online, SharePoint and Teams, react within minutes. Re-enable user lifts the block again; ended sessions are not restored.

#### Where to find

User \ Security \ Revoke Or Restore Access

## Users with administrator roles

Entra ID protects users who hold an administrator role from changes by lower-privileged administrators. With the User Administrator role, the RealmJoin managed identity can block or restore sign-in and revoke sessions for users without administrator roles and for users with a few roles such as Helpdesk Administrator, Password Administrator, Groups Administrator or User Administrator.

For users with any other role, for example Power Platform Administrator, Exchange Administrator or Global Administrator, and for members and owners of role-assignable groups, Entra ID requires a Privileged Authentication Administrator or Global Administrator. The run then stops with "Insufficient privileges" and names the roles of the user. Make the change for such a user in the Entra admin center with a Privileged Authentication Administrator or Global Administrator account.

Granting one of these two roles to the RealmJoin managed identity is not recommended, because both can also reset the credentials of Global Administrators. Microsoft lists which role can change which administrator in [Who can perform sensitive actions](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/privileged-roles-permissions#who-can-perform-sensitive-actions).

### Roles in the job output

Before anything changes, the job output lists the Entra ID roles assigned directly to the user. This needs the optional permission for the administrator role check; without it the output shows "could not be read" and the run continues.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user-security-set-or-remove-mobile-phone-mfa'></a>

### Set Or Remove Mobile Phone MFA
#### Set or remove the mobile phone MFA method of this user

#### Description

Adds or updates the mobile phone of this user as an MFA method for calls and text messages, or removes it. Optionally the user gets an email about the change. When the tenant allows SMS sign-in, Microsoft also tries to register the number for it. A number already used by someone else then produces a warning; the MFA method is usually still set, and the runbook checks and reports the real state. Details on that conflict are in the runbook documentation (docs.realmjoin.com).

#### Where to find

User \ Security \ Set Or Remove Mobile Phone MFA

## Activate user notification

This runbook can optionally send a notification email to the target user informing them that their mobile phone MFA method was added, updated, or removed by an administrator. To enable this, you need to activate user notification in the runbook customization.

The json configuration for this is as follows:

```json
"rjgit-user_security_set-or-remove-mobile-phone-mfa": {
    "parameters": {
        "UserId": {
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
        "LanguageOverride": {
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

Sending a notification email is optional and only happens when `NotifyUser` is enabled. The sender address is taken from the `RJReport.EmailSender` tenant setting.

This runbook sends emails using the Microsoft Graph API. To send emails via Graph API, you need to configure an existing email address in the runbook customization.

See the [RealmJoin Report Settings documentation](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) for details on all available settings.

### Email branding

The report email honors the optional `RJReport.Branding.*` tenant settings:

- **Header and footer image** – public HTTPS URLs, PNG/JPEG/GIF, max. 200 KB each
- **Footer link** – target of the footer image
- **Accent and text color** – 6-digit hex values, e.g. `#0052cc`

When these settings are not configured, the default RealmJoin graphics and colors are used. An image that cannot be downloaded or validated, or an invalid color value, never prevents the report email – the corresponding default is used instead.

Setup instructions and image requirements: [Email branding](https://docs.realmjoin.com/automation/runbooks/runbook-report-settings#email-branding-optional).

## SMS sign-in conflicts

The Microsoft Graph phone methods API offers no way to add a phone number as an MFA-only method without Microsoft also attempting to register it for SMS sign-in. When the user is enabled for SMS sign-in by the tenant's authentication methods policy, Graph tries that registration right after the phone method is created or updated. If another user already uses the number for SMS sign-in, Graph answers with a `409 Conflict` and the error code `phoneNumberNotUnique`, although the phone method for regular MFA is usually created or updated anyway.

The `smsSignInState` property is read-only and cannot be set in the create or update request; SMS sign-in can only be switched explicitly through the separate `enableSmsSignIn` and `disableSmsSignIn` endpoints. The runbook therefore checks the real state after such an error and reports success with a warning when the MFA method was assigned. If the assignment really failed, it looks up the user who holds the number and names them in the output.



[Back to Table of Content](#table-of-contents)

 
 

<a name='user'></a>

# User
<a name='user-userinfo'></a>

## Userinfo
<a name='user-userinfo-rename-user'></a>

### Rename User
#### Change this user's sign-in name (UPN) and mailbox alias

#### Description

Gives this user a new user principal name in Entra ID and, optionally, updates the mailbox alias and the primary email address in Exchange Online to match. Display name, given name and surname are not touched.

#### Where to find

User \ Userinfo \ Rename User


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-userinfo-set-photo'></a>

### Set Photo
#### Set the profile photo of this user from a URL

#### Description

Downloads a JPEG image from the given URL and sets it as the profile photo of this user. The photo shows up in Microsoft 365 apps such as Teams and Outlook. An existing photo is replaced.

#### Where to find

User \ Userinfo \ Set Photo


[Back to Table of Content](#table-of-contents)

 
 

<a name='user-userinfo-update-user'></a>

### Update User
#### Update profile details, groups and mailbox settings of this user

#### Description

Updates the profile of this user in Entra ID, such as name, company, address, job title and manager. It can also add the user to a license group and further groups, enable the Exchange Online archive and reset the password. Only the fields you fill in are changed; a missing display name or company is filled in automatically.

#### Where to find

User \ Userinfo \ Update User

## Offer locations, companies, licenses and departments as templates

Most fields of this runbook are free text. With runbook customization templates the operator picks from predefined lists instead, and a location template can fill in and lock the whole address block. The example below defines such templates and binds them to the runbook's fields:

```json
"Templates": {
    "Options": [
        {
            "$id": "LocationOptions",
            "$values": [
                {
                    "Display": "Contoso DE",
                    "Value": "ContosoDe",
                    "Customization": {
                        "Default": {
                            "StreetAddress": "Demostr. 22",
                            "PostalCode": "80333",
                            "City": "Munich",
                            "State": "Bavaria",
                            "Country": "Germany",
                            "UsageLocation": "DE"
                        },
                        "ReadOnly": [
                            "StreetAddress",
                            "PostalCode",
                            "City",
                            "Country",
                            "UsageLocation"
                        ]
                    }
                }
            ]
        },
        {
            "$id": "CompanyOptions",
            "$values": [
                {
                    "Display": "CONTOSO",
                    "Value": "Contoso"
                }
            ]
        },
        {
            "$id": "LicenseOptions",
            "$values": [
                {
                    "Display": "M365 E3 + E5 Security + Audio Conferencing",
                    "Value": "LIC_M365_E3&E5_SecurityPlan&AudioConf"
                },
                {
                    "Display": "none",
                    "Value": ""
                }
            ]
        },
        {
            "$id": "DepartmentOptions",
            "$values": [
                {
                    "Display": "M&A",
                    "Value": "M&A"
                },
                {
                    "Display": "Tax & Legal",
                    "Value": "Tax & Legal"
                },
                {
                    "Display": "Controlling & Operations",
                    "Value": "Controlling & Operations"
                },
                {
                    "Display": "IT",
                    "Value": "IT"
                },
                {
                    "Display": "Communications",
                    "Value": "Communications"
                },
                {
                    "Display": "Strategy & Management",
                    "Value": "Strategy & Management"
                },
                {
                    "Display": "Accounting",
                    "Value": "Accounting"
                },
                {
                    "Display": "Insurance",
                    "Value": "Insurance"
                },
                {
                    "Display": "Treasury",
                    "Value": "Treasury"
                }
            ]
        }
    ]
},
"Runbooks": {
    "rjgit-user_userinfo_update-user": {
        "ParameterList": [
            {
                "Name": "LocationName",
                "DisplayName": "Office Location",
                "DisplayBefore": "StreetAddress",
                "Select": {
                    "Options": {
                        "$ref": "LocationOptions"
                    }
                },
                "Default": "ContosoDe"
            },
            {
                "Name": "CompanyName",
                "Select": {
                    "Options": {
                        "$ref": "CompanyOptions"
                    },
                    "AllowEdit": false
                },
                "Default": "Contoso"
            },
            {
                "Name": "DefaultLicense",
                "DisplayName": "License",
                "Select": {
                    "Options": {
                        "$ref": "LicenseOptions"
                    },
                    "AllowEdit": true
                },
                "Default": "LIC_M365_E3&E5_SecurityPlan&AudioConf"
            },
            {
                "Name": "Department",
                "Select": {
                    "Options": {
                        "$ref": "DepartmentOptions"
                    },
                    "AllowEdit": true
                }
            },
            {
                "Name": "ResetPassword",
                "Hide": true
            },
            {
                "Name": "DefaultGroups",
                "Default": "app - 7-Zip,app - Adobe Reader DC Continuous Track,app - glueckkanja-gab KONNEKT"
            }
        ]
    }
}
```

For more information on how to customize runbooks, please refer to the [Runbook Customization Guide](https://docs.realmjoin.com/automation/runbooks/runbook-customization).



[Back to Table of Content](#table-of-contents)

 
 

