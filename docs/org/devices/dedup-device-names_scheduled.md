# Dedup Device Names (Scheduled)

List or rename Intune devices that share a display name

## Detailed description
Finds Intune devices that share the same display name and either lists them or renames the most recently enrolled one of each set. A new name is a fixed prefix followed by random digits up to the chosen total length and is also written to the matching Windows Autopilot record. Sets whose records all have the same serial number are stale records of one re-enrolled device and are only listed. An OS filter limits which platforms are checked.

## Where to find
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


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - DeviceManagementManagedDevices.PrivilegedOperations.All
  - DeviceManagementManagedDevices.ReadWrite.All
  - DeviceManagementServiceConfig.ReadWrite.All


## Parameters
### Action
"Rename duplicate devices" gives the most recently enrolled device of each set a new name. "Only list duplicate devices" changes nothing and shows which devices would be renamed.

| Property | Value |
|----------|-------|
| Default Value | Rename |
| Required | false |
| Type | String |

### NamePrefix
Fixed start of every generated name, for example PC-. Needed only for renaming; Windows device names allow letters, digits and hyphens.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### NameLength
Length of the generated name including the prefix; the rest is filled with random digits, so it must be longer than the prefix. Windows device names have at most 15 characters.

| Property | Value |
|----------|-------|
| Default Value | 0 |
| Required | false |
| Type | Int32 |

### OsFilter
Which platforms are checked: all, Windows only, macOS only, or the others (Android, iOS, ChromeOS).

| Property | Value |
|----------|-------|
| Default Value | All |
| Required | false |
| Type | String |


[Back to Table of Content](../../../README.md)

