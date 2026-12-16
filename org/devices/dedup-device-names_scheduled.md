## Common use cases

- Schedule the runbook weekly to resolve duplicate device names automatically, for example when cloning workflows give different devices the same name.
- The Autopilot sync path is idempotent, so unique devices are normalized in Autopilot as well, also on the first run.

## Re-enrolled devices

When a device is re-enrolled or reimaged, its old Intune record stays behind with the same name and the same serial number. The newest record is the live device, so renaming it would not resolve anything. The runbook therefore leaves a duplicate name unchanged when all of its records have the same serial number, lists it in the output and counts it in the summary. Remove the stale records with the [Cleanup Duplicate Intune Devices](https://docs.realmjoin.com/automation/runbooks/runbook-references/org/devices/cleanup-duplicate-intune-devices_scheduled) runbook; the name is then unique.

Empty and placeholder serial numbers, such as "Default string", "To be filled by O.E.M." or "0", do not count as the same serial number. A duplicate name whose records have such serial numbers or different serial numbers is renamed.

## Parameter interactions

- `NameLength` must be strictly greater than the number of characters in `NamePrefix`. The difference determines how many random digits are appended; for example, `NamePrefix` "CORP" with `NameLength` 8 produces names like "CORP4271".
- The runbook validates this constraint at startup and fails fast when it is violated.

## Behaviour

Autopilot display name changes made via `updateDeviceProperties` take effect at the next device sync and may not be reflected in the portal immediately.
