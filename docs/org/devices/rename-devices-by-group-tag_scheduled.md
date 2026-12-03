# Rename Devices By Group Tag (Scheduled)

Name Autopilot devices by group tag and serial number or random digits

## Detailed description
Builds the computer name of every Autopilot device from a template of group tag and serial number or random digits, for example SITE01-7ABCD12. The new name goes into the Autopilot record for the next deployment, and enrolled devices are renamed through Intune and take it after a restart. Names that fit the template or a keep pattern stay. Hybrid joined and personal devices are only reported. A dry run lists all changes without writing anything.

## Where to find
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


## Permissions
### Application permissions
- **Type**: Microsoft Graph
  - DeviceManagementManagedDevices.ReadWrite.All
  - DeviceManagementServiceConfig.ReadWrite.All
  - DeviceManagementManagedDevices.PrivilegedOperations.All


## Parameters
### NameTemplate
%GROUPTAG% is replaced by the group tag, %GROUPTAG:2% by its first two characters, %SERIAL% by the serial number and %RAND:3% by three random digits. Other text stays as typed. The finished name has at most 15 letters, digits and hyphens.

| Property | Value |
|----------|-------|
| Default Value | %GROUPTAG%-%SERIAL% |
| Required | false |
| Type | String |

### SerialTruncation
Which end of the serial number is kept when the assembled name would exceed 15 characters; only the serial number is shortened. Keeping the end matches what Autopilot itself does with %SERIAL%.

| Property | Value |
|----------|-------|
| Default Value | KeepEnd |
| Required | false |
| Type | String |

### KeepNamePattern
Devices whose current name matches one of these comma-separated patterns keep it. %GROUPTAG% is the group tag of the device, %GROUPTAG:2% its first two characters, * any characters. Leave empty to rename every name that does not fit the template.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### GroupTagFilter
Only devices with one of these Autopilot group tags, separated by commas; SITE1* matches every tag that starts with SITE1. Leave empty for all devices that have a group tag.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### GroupTagExcludeFilter
Devices with one of these Autopilot group tags are left alone, separated by commas; KIOSK* matches every tag that starts with KIOSK. Applied after the group tag filter. Leave empty to exclude nothing.

| Property | Value |
|----------|-------|
| Default Value |  |
| Required | false |
| Type | String |

### RenameEnrolledDevices
Also rename devices that are already enrolled in Intune. When off, only the Autopilot record is updated and the name is applied at the next Autopilot deployment.

| Property | Value |
|----------|-------|
| Default Value | True |
| Required | false |
| Type | Boolean |

### MaxChangesPerRun
Stops after this many devices have been changed; 0 means no limit. Useful for a staged first run.

| Property | Value |
|----------|-------|
| Default Value | 0 |
| Required | false |
| Type | Int32 |

### WhatIfMode
Only logs what would change without writing anything.

| Property | Value |
|----------|-------|
| Default Value | True |
| Required | false |
| Type | Boolean |


[Back to Table of Content](../../../README.md)

