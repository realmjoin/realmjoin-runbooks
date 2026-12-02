<#
    .SYNOPSIS
    Name Autopilot devices by group tag and serial number or random digits

    .DESCRIPTION
    Builds the computer name of every Autopilot device from a template of group tag and serial number or random digits, for example SITE01-7ABCD12. The new name goes into the Autopilot record for the next deployment, and enrolled devices are renamed through Intune and take it after a restart. Names that fit the template or a keep pattern stay. Hybrid joined and personal devices are only reported. A dry run lists all changes without writing anything.

    .PARAMETER NameTemplate
    %GROUPTAG% is replaced by the group tag, %GROUPTAG:2% by its first two characters, %SERIAL% by the serial number and %RAND:3% by three random digits. Other text stays as typed. The finished name has at most 15 letters, digits and hyphens.

    .PARAMETER SerialTruncation
    Which end of the serial number is kept when the assembled name would exceed 15 characters; only the serial number is shortened. Keeping the end matches what Autopilot itself does with %SERIAL%.

    .PARAMETER KeepNamePattern
    Devices whose current name matches one of these comma-separated patterns keep it. %GROUPTAG% is the group tag of the device, %GROUPTAG:2% its first two characters, * any characters. Leave empty to rename every name that does not fit the template.

    .PARAMETER GroupTagFilter
    Only devices with one of these Autopilot group tags, separated by commas; SITE1* matches every tag that starts with SITE1. Leave empty for all devices that have a group tag.

    .PARAMETER GroupTagExcludeFilter
    Devices with one of these Autopilot group tags are left alone, separated by commas; KIOSK* matches every tag that starts with KIOSK. Applied after the group tag filter. Leave empty to exclude nothing.

    .PARAMETER RenameEnrolledDevices
    Also rename devices that are already enrolled in Intune. When off, only the Autopilot record is updated and the name is applied at the next Autopilot deployment.

    .PARAMETER MaxChangesPerRun
    Stops after this many devices have been changed; 0 means no limit. Useful for a staged first run.

    .PARAMETER WhatIfMode
    Only logs what would change without writing anything.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "NameTemplate": {
                "DisplayName": "Name template"
            },
            "SerialTruncation": {
                "DisplayName": "When the name is too long",
                "Select": {
                    "Options": [
                        {
                            "Display": "Keep the end of the serial number",
                            "ParameterValue": "KeepEnd",
                            "Parameters": {}
                        },
                        {
                            "Display": "Keep the start of the serial number",
                            "ParameterValue": "KeepStart",
                            "Parameters": {}
                        }
                    ]
                }
            },
            "KeepNamePattern": {
                "DisplayName": "Keep names matching"
            },
            "GroupTagFilter": {
                "DisplayName": "Group tag filter"
            },
            "GroupTagExcludeFilter": {
                "DisplayName": "Exclude group tags"
            },
            "RenameEnrolledDevices": {
                "DisplayName": "Rename enrolled devices?"
            },
            "MaxChangesPerRun": {
                "DisplayName": "Maximum changes per run"
            },
            "WhatIfMode": {
                "DisplayName": "Dry run?"
            },
            "CallerName": {
                "Hide": true
            }
        }
    }
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }

param(
    [Parameter(Mandatory = $false)]
    [string]$NameTemplate = "%GROUPTAG%-%SERIAL%",

    [Parameter(Mandatory = $false)]
    [ValidateSet("KeepEnd", "KeepStart")]
    [string]$SerialTruncation = "KeepEnd",

    [Parameter(Mandatory = $false)]
    [string]$KeepNamePattern = "",

    [Parameter(Mandatory = $false)]
    [string]$GroupTagFilter = "",

    [Parameter(Mandatory = $false)]
    [string]$GroupTagExcludeFilter = "",

    [Parameter(Mandatory = $false)]
    [bool]$RenameEnrolledDevices = $true,

    [Parameter(Mandatory = $false)]
    [int]$MaxChangesPerRun = 0,

    [Parameter(Mandatory = $false)]
    [bool]$WhatIfMode = $true,

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

########################################################
#region     Function Definitions
########################################################

function Get-GraphPagedResult {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri
    )
    $allResults = [System.Collections.Generic.List[object]]::new()
    $nextLink = $Uri
    do {
        try {
            $response = Invoke-MgGraphRequest -Uri $nextLink -Method GET -ErrorAction Stop
        }
        catch {
            Write-Error "Paged Graph request failed at '$nextLink': $($_.Exception.Message)" -ErrorAction Continue
            throw
        }
        if ($response.value) {
            $allResults.AddRange([object[]]$response.value)
        }
        $nextLink = $response.'@odata.nextLink'
    } while ($nextLink)
    return $allResults
}

# Comma-separated filter string -> trimmed, non-empty array. An empty string means "no filter".
function ConvertTo-FilterList {
    param([string]$RawValue)
    if ([string]::IsNullOrWhiteSpace($RawValue)) { return @() }
    return @($RawValue -split "," | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
}

# Is this a usable Graph id (not empty, not the all-zero GUID that Autopilot uses for "not enrolled")?
function Test-ValidGraphId {
    param([string]$Id)
    return (-not [string]::IsNullOrWhiteSpace($Id)) -and ($Id -ne "00000000-0000-0000-0000-000000000000")
}

# Group tag filter: exact match (case-insensitive) unless the pattern contains a '*' wildcard.
function Test-GroupTagMatch {
    param(
        [string]$Tag,
        [string[]]$Patterns
    )
    if ($null -eq $Patterns -or $Patterns.Count -eq 0) { return $true }
    foreach ($pattern in $Patterns) {
        if ($pattern.Contains('*')) {
            if ($Tag -like $pattern) { return $true }
        }
        elseif ($Tag -eq $pattern) {
            return $true
        }
    }
    return $false
}

# Removes everything that is not allowed in a Windows computer name (letters, digits, hyphen), collapses
# repeated hyphens and drops hyphens at both ends. Serial numbers and group tags may contain spaces,
# underscores, dots or slashes; virtual machine serial numbers are often hyphen-separated groups.
function Get-SanitizedNamePart {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return "" }
    $clean = $Value.Trim() -replace '[^A-Za-z0-9-]', ''
    $clean = $clean -replace '-{2,}', '-'
    return $clean.Trim('-')
}

# %GROUPTAG:x% (or %ORDERID:x%) keeps the first x characters of the group tag. x must leave room for at
# least one character of the serial number or the random digits, so 1 to 14.
function Test-GroupTagLength {
    param([string]$Text)
    foreach ($lengthMatch in [regex]::Matches($Text, '%(?:GROUPTAG|ORDERID):(\d+)%', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
        $digits = $lengthMatch.Groups[1].Value
        if ($digits.Length -gt 2 -or [int]$digits -lt 1 -or [int]$digits -gt 14) {
            return $false
        }
    }
    return $true
}

# Replaces %GROUPTAG% with the cleaned group tag and %GROUPTAG:x% with its first x characters (%ORDERID% and
# %ORDERID:x% are aliases). A group tag of x characters or fewer is used whole; a shortened group tag that
# ends on a hyphen drops it, like the shortened serial number. Expects a text checked by Test-GroupTagLength.
function Expand-GroupTagPlaceholder {
    param(
        [string]$Text,
        [string]$GroupTag
    )
    return ($Text -ireplace '%(?:GROUPTAG|ORDERID)(?::(\d+))?%', {
            $tagLength = $_.Groups[1].Value
            if ($tagLength -eq "" -or [int]$tagLength -ge $GroupTag.Length) {
                $GroupTag
            }
            else {
                $GroupTag.Substring(0, [int]$tagLength).TrimEnd('-')
            }
        })
}

# Windows computer name rules (same as the Rename Device runbook): 1-15 characters, letters, digits
# and hyphens, starting and ending with a letter or digit, not digits only.
function Test-ComputerName {
    param([string]$Name)
    if ([string]::IsNullOrEmpty($Name)) { return $false }
    if ($Name -notmatch '^[A-Za-z0-9](?:[A-Za-z0-9-]{0,13}[A-Za-z0-9])?$') { return $false }
    if ($Name -match '^\d+$') { return $false }
    return $true
}

# Validates the template once at startup. Throws with a message that names the exact problem.
function Test-NameTemplate {
    param([string]$Template)
    if ([string]::IsNullOrWhiteSpace($Template)) {
        throw "NameTemplate must not be empty. Example: %GROUPTAG%-%SERIAL%"
    }
    $serialCount = [regex]::Matches($Template, '%SERIAL%', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase).Count
    $randMatches = [regex]::Matches($Template, '%RAND:(\d+)%', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    $tagCount = [regex]::Matches($Template, '%(GROUPTAG|ORDERID)(:\d+)?%', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase).Count
    if ($serialCount -gt 1 -or $randMatches.Count -gt 1 -or ($serialCount + $randMatches.Count) -eq 0) {
        throw "NameTemplate '$Template' must contain %SERIAL% or %RAND:x% (x random digits), each at most once. Without one of them every device of a location would get the same name."
    }
    if ($tagCount -ne 1) {
        throw "NameTemplate '$Template' must contain %GROUPTAG% or %GROUPTAG:x% (the first x characters of the group tag) exactly once; %ORDERID% works as well."
    }
    if (-not (Test-GroupTagLength -Text $Template)) {
        throw "NameTemplate '$Template' shortens the group tag to an unusable length. %GROUPTAG:x% keeps the first 1 to 14 characters of the group tag, for example %GROUPTAG:3%."
    }
    $randLength = 0
    if ($randMatches.Count -eq 1) {
        if ($randMatches[0].Groups[1].Value.Length -gt 2) {
            throw "NameTemplate '$Template' asks for more random digits than fit into a computer name. A name has at most 15 characters, for example %RAND:3%."
        }
        $randLength = [int]$randMatches[0].Groups[1].Value
        if ($randLength -lt 1) {
            throw "NameTemplate '$Template' asks for 0 random digits. Use at least one digit, for example %RAND:3%."
        }
    }
    $literal = $Template -ireplace '%(SERIAL|GROUPTAG(:\d+)?|ORDERID(:\d+)?|RAND:\d+)%', ''
    if ($literal.Contains('%')) {
        throw "NameTemplate '$Template' contains an unknown placeholder. Supported placeholders are %GROUPTAG% (or %ORDERID%), %GROUPTAG:x%, %SERIAL% and %RAND:x%."
    }
    if ($literal -notmatch '^[A-Za-z0-9-]*$') {
        throw "NameTemplate '$Template' contains characters that are not allowed in a computer name. Use letters, digits and hyphens only."
    }
    if ($literal.Length + $randLength -ge 15) {
        throw "NameTemplate '$Template' leaves no room for the group tag. The fixed text and the random digits together must be shorter than 15 characters."
    }
}

# Builds the expected name for one Autopilot record. Only the serial number is shortened when the
# name would exceed 15 characters; template text, group tag and random digits are never cut (the group tag
# is only shortened by %GROUPTAG:x%). GroupTagPart is the whole cleaned group tag, for the keep patterns.
# With %RAND:x% the digits are not drawn here: the result describes the name as NamePrefix + x digits +
# NameSuffix, and NamePattern matches every name that fits it. Name then shows the digits as '#'.
function Get-DeviceNameFromTemplate {
    param(
        [string]$Template,
        [string]$GroupTag,
        [string]$SerialNumber,
        [string]$SerialTruncation
    )
    $result = [PSCustomObject]@{
        Name            = ""
        IsValid         = $false
        Reason          = ""
        SerialTruncated = $false
        GroupTagPart    = ""
        RandomLength    = 0
        NamePrefix      = ""
        NameSuffix      = ""
        NamePattern     = ""
    }

    $tag = Get-SanitizedNamePart -Value $GroupTag
    if ($tag -eq "") {
        $result.Reason = "GroupTagUnusable"
        return $result
    }
    $result.GroupTagPart = $tag

    $hasSerial = $Template -imatch '%SERIAL%'
    $randMatch = [regex]::Match($Template, '%RAND:(\d+)%', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    if ($randMatch.Success) {
        $result.RandomLength = [int]$randMatch.Groups[1].Value
    }

    $serial = ""
    if ($hasSerial) {
        $serial = Get-SanitizedNamePart -Value $SerialNumber
        if ($serial -eq "") {
            $result.Reason = "SerialUnusable"
            return $result
        }
    }

    $withTag = Expand-GroupTagPlaceholder -Text $Template -GroupTag $tag
    $fixedPart = $withTag -ireplace '%(SERIAL|RAND:\d+)%', ''
    $room = 15 - $fixedPart.Length - $result.RandomLength
    # A template with %SERIAL% needs room for at least one serial character; without it the name may fill all 15.
    if ($room -lt 0 -or ($hasSerial -and $room -eq 0)) {
        $result.Reason = "NameTooLong"
        return $result
    }

    if ($hasSerial -and $serial.Length -gt $room) {
        if ($SerialTruncation -eq "KeepStart") {
            $serial = $serial.Substring(0, $room)
        }
        else {
            $serial = $serial.Substring($serial.Length - $room)
        }
        $result.SerialTruncated = $true
        # The cut can land on a hyphen; a fragment that starts or ends with one would produce "--" or a
        # trailing hyphen next to the template text. The fragment is not refilled, it may stay shorter.
        $serial = $serial.Trim('-')
        if ($serial -eq "") {
            $result.Reason = "SerialUnusable"
            return $result
        }
    }

    $name = $withTag -ireplace '%SERIAL%', $serial
    $nameToCheck = $name
    if ($result.RandomLength -gt 0) {
        $parts = [regex]::Split($name, '%RAND:\d+%', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        $result.NamePrefix = $parts[0]
        $result.NameSuffix = $parts[1]
        $result.Name = $parts[0] + ('#' * $result.RandomLength) + $parts[1]
        $result.NamePattern = '^' + [regex]::Escape($parts[0]) + '[0-9]{' + $result.RandomLength + '}' + [regex]::Escape($parts[1]) + '$'
        # Any digits give the same verdict (letters, hyphens and "digits only" do not depend on which digits).
        $nameToCheck = $parts[0] + ('0' * $result.RandomLength) + $parts[1]
    }
    else {
        $result.Name = $name
        $result.NamePattern = '^' + [regex]::Escape($name) + '$'
    }
    if (-not (Test-ComputerName -Name $nameToCheck)) {
        $result.Reason = "NameInvalid"
        return $result
    }
    $result.IsValid = $true
    return $result
}

# Keep patterns: a device whose current name matches one of them keeps it. %GROUPTAG% (or %ORDERID%)
# stands for the cleaned group tag of the device, %GROUPTAG:x% for its first x characters (independent of
# the template) and '*' for any characters; the comparison is case-insensitive and covers the whole name.
function Test-KeepNamePattern {
    param(
        [string]$Name,
        [string]$GroupTag,
        [string[]]$Patterns
    )
    if ([string]::IsNullOrWhiteSpace($Name) -or $null -eq $Patterns -or $Patterns.Count -eq 0) { return $false }
    foreach ($pattern in $Patterns) {
        # Without a usable group tag a pattern with %GROUPTAG% would shrink to its fixed text; it never matches.
        if ($GroupTag -eq "" -and $pattern -imatch '%(GROUPTAG|ORDERID)(:\d+)?%') { continue }
        if ($Name -like (Expand-GroupTagPlaceholder -Text $pattern -GroupTag $GroupTag)) {
            return $true
        }
    }
    return $false
}

# Draws a name for a %RAND:x% template that no Intune device, no Autopilot record and no device handled
# earlier in this run carries. Returns "" when every number is taken.
function New-RandomDeviceName {
    param(
        [string]$Prefix,
        [string]$Suffix,
        [int]$Length,
        [System.Collections.Generic.HashSet[string]]$NamesTaken
    )
    for ($attempt = 0; $attempt -lt 50; $attempt++) {
        $digits = -join (1..$Length | ForEach-Object { Get-Random -Maximum 10 })
        $candidate = $Prefix + $digits + $Suffix
        if (-not $NamesTaken.Contains($candidate)) {
            return $candidate
        }
    }
    # Nearly every number is taken: list the free ones instead of guessing (only feasible up to 4 digits).
    if ($Length -le 4) {
        $freeNames = [System.Collections.Generic.List[string]]::new()
        for ($number = 0; $number -lt [math]::Pow(10, $Length); $number++) {
            $candidate = $Prefix + $number.ToString("D$Length") + $Suffix
            if (-not $NamesTaken.Contains($candidate)) {
                $freeNames.Add($candidate)
            }
        }
        if ($freeNames.Count -gt 0) {
            return ($freeNames | Get-Random)
        }
    }
    return ""
}

# Classifies a processed device for the Output Data tables: Changed (at least one write, planned,
# done or failed), AlreadyNamed (nothing to do on either side) or Skipped (no write, at least one reason).
function Get-DeviceOutcome {
    param(
        [Parameter(Mandatory = $true)]
        $Entry
    )
    if ($Entry.IntuneAction -in @('RenameQueued', 'WouldRenameQueue', 'RenameFailed') -or $Entry.AutopilotAction -in @('Updated', 'WouldUpdate', 'UpdateFailed')) {
        return "Changed"
    }
    if ($Entry.IsValid -and $Entry.IntuneAction -in @('AlreadyNamed', 'NotEnrolled') -and $Entry.AutopilotAction -eq 'AlreadyNamed') {
        return "AlreadyNamed"
    }
    return "Skipped"
}

# POST with a small retry for Graph throttling (429). Any other error is rethrown to the caller.
function Invoke-GraphWriteRequest {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri,
        [Parameter(Mandatory = $true)]
        [hashtable]$Body
    )
    $maxAttempts = 3
    $attempt = 0
    while ($true) {
        $attempt++
        try {
            Invoke-MgGraphRequest -Uri $Uri -Method POST -Body ($Body | ConvertTo-Json -Compress) -ContentType "application/json" -ErrorAction Stop | Out-Null
            return
        }
        catch {
            $message = $_.Exception.Message
            $isThrottled = ($message -like "*429*") -or ($message -like "*TooManyRequests*") -or ($message -like "*Too Many Requests*")
            if ($isThrottled -and $attempt -lt $maxAttempts) {
                Write-RjRbLog -Message "Graph throttled the request to '$Uri' (attempt $attempt of $maxAttempts). Waiting 10 seconds before retrying." -Verbose
                Start-Sleep -Seconds 10
                continue
            }
            throw
        }
    }
}

#endregion

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.1.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "NameTemplate: $NameTemplate" -Verbose
Write-RjRbLog -Message "SerialTruncation: $SerialTruncation" -Verbose
Write-RjRbLog -Message "KeepNamePattern: $KeepNamePattern" -Verbose
Write-RjRbLog -Message "GroupTagFilter: $GroupTagFilter" -Verbose
Write-RjRbLog -Message "GroupTagExcludeFilter: $GroupTagExcludeFilter" -Verbose
Write-RjRbLog -Message "RenameEnrolledDevices: $RenameEnrolledDevices" -Verbose
Write-RjRbLog -Message "MaxChangesPerRun: $MaxChangesPerRun" -Verbose
Write-RjRbLog -Message "WhatIfMode: $WhatIfMode" -Verbose

#endregion

########################################################
#region     Parameter Validation
########################################################

Write-Output ""
Write-Output "Parameter Validation"
Write-Output "---------------------"

$NameTemplate = ($NameTemplate ?? "").Trim()
try {
    Test-NameTemplate -Template $NameTemplate
}
catch {
    Write-Error $_.Exception.Message -ErrorAction Continue
    throw "Invalid parameter: NameTemplate"
}

if ($MaxChangesPerRun -lt 0) {
    Write-Error "MaxChangesPerRun ($MaxChangesPerRun) must be 0 (no limit) or a positive number." -ErrorAction Continue
    throw "Invalid parameter: MaxChangesPerRun must not be negative"
}

$groupTagPatterns = @(ConvertTo-FilterList -RawValue $GroupTagFilter)
$groupTagExcludePatterns = @(ConvertTo-FilterList -RawValue $GroupTagExcludeFilter)
$keepNamePatterns = @(ConvertTo-FilterList -RawValue $KeepNamePattern)
foreach ($pattern in $keepNamePatterns) {
    if (-not (Test-GroupTagLength -Text $pattern)) {
        Write-Error "KeepNamePattern entry '$pattern' shortens the group tag to an unusable length. %GROUPTAG:x% keeps the first 1 to 14 characters of the group tag, for example %GROUPTAG:3%LTP*." -ErrorAction Continue
        throw "Invalid parameter: KeepNamePattern"
    }
    $patternText = $pattern -ireplace '%(GROUPTAG|ORDERID)(:\d+)?%', ''
    if ($patternText -notmatch '^[A-Za-z0-9*-]*$') {
        Write-Error "KeepNamePattern entry '$pattern' contains characters that cannot occur in a computer name. Use letters, digits, hyphens, * as wildcard, %GROUPTAG% for the group tag of the device and %GROUPTAG:x% for its first x characters, for example %GROUPTAG%LTP*." -ErrorAction Continue
        throw "Invalid parameter: KeepNamePattern"
    }
}

if ($WhatIfMode) {
    Write-Output "Mode: dry run - nothing is written, changes are only reported"
}
else {
    Write-Output "Mode: live - names are written to Intune and Autopilot"
}
Write-Output "Name template: '$NameTemplate'"
if ($SerialTruncation -eq "KeepStart") {
    Write-Output "Serial truncation: keep the start of the serial number"
}
else {
    Write-Output "Serial truncation: keep the end of the serial number"
}
if ($keepNamePatterns.Count -gt 0) {
    Write-Output "Keep names matching: $($keepNamePatterns -join ', ')"
}
else {
    Write-Output "Keep names matching: none"
}
if ($groupTagPatterns.Count -gt 0) {
    Write-Output "Group tag filter: $($groupTagPatterns -join ', ')"
}
else {
    Write-Output "Group tag filter: none (all devices with a group tag)"
}
if ($groupTagExcludePatterns.Count -gt 0) {
    Write-Output "Excluded group tags: $($groupTagExcludePatterns -join ', ')"
}
else {
    Write-Output "Excluded group tags: none"
}
Write-Output "Rename enrolled devices: $RenameEnrolledDevices"
if ($MaxChangesPerRun -gt 0) {
    Write-Output "Maximum changes per run: $MaxChangesPerRun"
}
else {
    Write-Output "Maximum changes per run: no limit"
}
Write-Output "Parameter validation passed."

#endregion

########################################################
#region     Connect Part
########################################################

Write-Output ""
Write-Output "Connect Part"
Write-Output "---------------------"

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
    Write-RjRbLog -Message "Connected to Microsoft Graph via managed identity." -Verbose
}
catch {
    Write-Error "Failed to connect to Microsoft Graph using the managed identity. Ensure that 'Connect-MgGraph -Identity' is supported in this Azure Automation account and that the system-assigned managed identity is enabled. Required Graph application permissions: DeviceManagementManagedDevices.ReadWrite.All, DeviceManagementManagedDevices.PrivilegedOperations.All and DeviceManagementServiceConfig.ReadWrite.All. Error: $_" -ErrorAction Continue
    throw $_
}

#endregion

########################################################
#region     StatusQuo & Preflight-Check Part
########################################################

Write-Output ""
Write-Output "Get StatusQuo"
Write-Output "---------------------"

# Retrieve all Windows Autopilot device identities. The collection query already returns groupTag,
# serialNumber, displayName, azureAdDeviceId and managedDeviceId, so no per-device lookups are needed.
Write-Output "Retrieving Windows Autopilot device identities..."
$autopilotDevices = @()
try {
    $autopilotDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeviceIdentities")
}
catch {
    $message = $_.Exception.Message
    if ($message -like "*403*" -or $message -like "*Forbidden*" -or $message -like "*401*" -or $message -like "*Unauthorized*") {
        Write-Error "Access denied while retrieving Windows Autopilot device identities. The managed identity is missing the 'DeviceManagementServiceConfig.ReadWrite.All' application permission in Microsoft Graph. Grant it via Entra ID > Enterprise Applications > the Automation account managed identity > App role assignments (Microsoft Graph, app ID 00000003-0000-0000-c000-000000000000). Changes may take a few minutes to propagate." -ErrorAction Continue
        throw "Missing Graph permission: DeviceManagementServiceConfig.ReadWrite.All on managed identity"
    }
    Write-Error "Failed to retrieve Windows Autopilot device identities from Microsoft Graph: $message" -ErrorAction Continue
    throw
}
Write-RjRbLog -Message "Retrieved $($autopilotDevices.Count) Autopilot device identities." -Verbose
Write-Output "Found $($autopilotDevices.Count) Autopilot device identities."

# Retrieve all Intune managed Windows devices. The beta endpoint is required for joinType: hybrid
# joined and Entra registered devices cannot be renamed through the Intune rename action.
Write-Output "Retrieving Intune managed Windows devices..."
$intuneDevices = @()
try {
    $intuneDevices = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/beta/deviceManagement/managedDevices?`$filter=operatingSystem eq 'Windows'&`$select=id,deviceName,managedDeviceOwnerType,azureADDeviceId,joinType,enrolledDateTime")
}
catch {
    $message = $_.Exception.Message
    if ($message -like "*403*" -or $message -like "*Forbidden*" -or $message -like "*401*" -or $message -like "*Unauthorized*") {
        Write-Error "Access denied while retrieving Intune managed devices. The managed identity is missing the 'DeviceManagementManagedDevices.ReadWrite.All' application permission in Microsoft Graph. Grant it via Entra ID > Enterprise Applications > the Automation account managed identity > App role assignments. Changes may take a few minutes to propagate." -ErrorAction Continue
        throw "Missing Graph permission: DeviceManagementManagedDevices.ReadWrite.All on managed identity"
    }
    Write-Error "Failed to retrieve Intune managed devices from Microsoft Graph: $message" -ErrorAction Continue
    throw
}
Write-RjRbLog -Message "Retrieved $($intuneDevices.Count) Intune managed Windows devices." -Verbose
Write-Output "Found $($intuneDevices.Count) Intune managed Windows devices."

# In-memory lookups: by Entra device id (newest enrollment wins when a stale record shares the id),
# by Intune id (for the managedDeviceId fallback) and all names in use (to avoid creating duplicates).
$intuneByAadId = @{}
$intuneById = @{}
$namesInUse = [System.Collections.Generic.Dictionary[string, System.Collections.Generic.List[string]]]::new([System.StringComparer]::OrdinalIgnoreCase)
$joinTypeMissingCount = 0
foreach ($device in $intuneDevices) {
    $intuneById[[string]$device.id] = $device
    $aadId = [string]$device.azureADDeviceId
    if (Test-ValidGraphId -Id $aadId) {
        $existing = $intuneByAadId[$aadId]
        if ($null -eq $existing -or ($device.enrolledDateTime -gt $existing.enrolledDateTime)) {
            $intuneByAadId[$aadId] = $device
        }
    }
    $currentName = [string]$device.deviceName
    if (-not [string]::IsNullOrWhiteSpace($currentName)) {
        if (-not $namesInUse.ContainsKey($currentName)) {
            $namesInUse[$currentName] = [System.Collections.Generic.List[string]]::new()
        }
        $namesInUse[$currentName].Add([string]$device.id)
    }
    if ([string]::IsNullOrWhiteSpace([string]$device.joinType) -or ([string]$device.joinType) -eq 'unknown') {
        $joinTypeMissingCount++
    }
}
if ($joinTypeMissingCount -gt 0) {
    Write-RjRbLog -Message "Join type not returned for $joinTypeMissingCount of $($intuneDevices.Count) Intune devices. These devices are treated as Entra joined." -Verbose
    Write-Output "INFO: Join type not returned for $joinTypeMissingCount device(s); they are treated as Entra joined."
}

#endregion

########################################################
#region     Main Part
########################################################

Write-Output ""
Write-Output "Main Part"
Write-Output "---------------------"

# --- Scope: Autopilot devices with a group tag that matches the filter, in a deterministic order ---
$noGroupTagCount = 0
$filteredOutCount = 0
$excludedByListCount = 0
$inScope = [System.Collections.Generic.List[object]]::new()
foreach ($ap in $autopilotDevices) {
    $tag = ([string]$ap.groupTag).Trim()
    if ($tag -eq "") {
        $noGroupTagCount++
        continue
    }
    if (-not (Test-GroupTagMatch -Tag $tag -Patterns $groupTagPatterns)) {
        $filteredOutCount++
        continue
    }
    if ($groupTagExcludePatterns.Count -gt 0 -and (Test-GroupTagMatch -Tag $tag -Patterns $groupTagExcludePatterns)) {
        $excludedByListCount++
        continue
    }
    $inScope.Add($ap)
}
$inScope = @($inScope | Sort-Object -Property @{ Expression = { [string]$_.groupTag } }, @{ Expression = { [string]$_.serialNumber } })

Write-Output "Autopilot devices without group tag (ignored): $noGroupTagCount"
if ($groupTagPatterns.Count -gt 0) {
    Write-Output "Autopilot devices excluded by group tag filter: $filteredOutCount"
}
if ($groupTagExcludePatterns.Count -gt 0) {
    Write-Output "Autopilot devices excluded by the exclude list: $excludedByListCount"
}
Write-Output "Autopilot devices in scope: $($inScope.Count)"
Write-RjRbLog -Message "Scope: $($inScope.Count) in scope, $noGroupTagCount without group tag, $filteredOutCount excluded by filter, $excludedByListCount excluded by the exclude list." -Verbose

# --- Build the expected name for every device in scope ---
# Every name an Intune device or Autopilot record carries is taken; random names are drawn from the rest.
$namesTaken = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($nameInUse in $namesInUse.Keys) {
    [void]$namesTaken.Add($nameInUse)
}
foreach ($ap in $autopilotDevices) {
    if (-not [string]::IsNullOrWhiteSpace([string]$ap.displayName)) {
        [void]$namesTaken.Add([string]$ap.displayName)
    }
}

$results = [System.Collections.Generic.List[object]]::new()
foreach ($ap in $inScope) {
    $nameResult = Get-DeviceNameFromTemplate -Template $NameTemplate -GroupTag ([string]$ap.groupTag) -SerialNumber ([string]$ap.serialNumber) -SerialTruncation $SerialTruncation

    $aadId = ""
    if (Test-ValidGraphId -Id ([string]$ap.azureAdDeviceId)) {
        $aadId = [string]$ap.azureAdDeviceId
    }
    elseif (Test-ValidGraphId -Id ([string]$ap.azureActiveDirectoryDeviceId)) {
        $aadId = [string]$ap.azureActiveDirectoryDeviceId
    }
    $managedDeviceId = ""
    if (Test-ValidGraphId -Id ([string]$ap.managedDeviceId)) {
        $managedDeviceId = [string]$ap.managedDeviceId
    }

    # Resolve the Intune record: by Entra device id first, by the Autopilot managedDeviceId as fallback
    # (hybrid deployments point the Autopilot record at the pre-created Entra object).
    $intuneDevice = $null
    if ($aadId -ne "" -and $intuneByAadId.ContainsKey($aadId)) {
        $intuneDevice = $intuneByAadId[$aadId]
    }
    elseif ($managedDeviceId -ne "" -and $intuneById.ContainsKey($managedDeviceId)) {
        $intuneDevice = $intuneById[$managedDeviceId]
    }

    # A current name that already fits the template (with any digits in the random part) or a keep
    # pattern stays, the Intune name checked before the Autopilot name. This keeps random names stable
    # between runs and existing names intact after a template change. A keep pattern applies even when no
    # valid name can be built from the template. Without %RAND:x% and keep patterns the result is always
    # the name built from the template, as before.
    $expectedName = $nameResult.Name
    $isValid = $nameResult.IsValid
    $reason = $nameResult.Reason
    $keptBy = ""
    $keptFromIntune = $false
    $currentNames = [System.Collections.Generic.List[object]]::new()
    if ($null -ne $intuneDevice) {
        $currentNames.Add(@{ Name = [string]$intuneDevice.deviceName; FromIntune = $true })
    }
    $currentNames.Add(@{ Name = [string]$ap.displayName; FromIntune = $false })
    foreach ($currentName in $currentNames) {
        $candidate = $currentName['Name']
        if ([string]::IsNullOrWhiteSpace($candidate)) { continue }
        if ($nameResult.IsValid -and $candidate -match $nameResult.NamePattern) {
            # Template casing wins over the casing of the current name, as with the exact comparison.
            if ($nameResult.RandomLength -gt 0) {
                $expectedName = $nameResult.NamePrefix + $candidate.Substring($nameResult.NamePrefix.Length, $nameResult.RandomLength) + $nameResult.NameSuffix
            }
            else {
                $expectedName = $nameResult.Name
            }
            $keptBy = "Template"
        }
        elseif ((Test-KeepNamePattern -Name $candidate -GroupTag $nameResult.GroupTagPart -Patterns $keepNamePatterns) -and (Test-ComputerName -Name $candidate)) {
            $expectedName = $candidate
            $keptBy = "KeepPattern"
            $isValid = $true
            $reason = ""
        }
        if ($keptBy -ne "") {
            $keptFromIntune = $currentName['FromIntune']
            break
        }
    }

    $results.Add([PSCustomObject]@{
            SerialNumber    = [string]$ap.serialNumber
            GroupTag        = ([string]$ap.groupTag).Trim()
            ExpectedName    = $expectedName
            IntuneName      = ""
            AutopilotName   = [string]$ap.displayName
            IntuneAction    = ""
            AutopilotAction = ""
            Reason          = $reason
            AutopilotId     = [string]$ap.id
            AadDeviceId     = $aadId
            ManagedDeviceId = $managedDeviceId
            IsValid         = $isValid
            SerialTruncated = $nameResult.SerialTruncated
            IntuneDevice    = $intuneDevice
            NameResult      = $nameResult
            KeptBy          = $keptBy
            KeptFromIntune  = $keptFromIntune
        })
}

# --- A kept name stays with one device only ---
# Two devices can fit the template with the same name, for example when a deployment profile with
# %RAND:x% drew the same digits twice. The device that carries the name in Intune keeps it (otherwise the
# first in scope order) and the others get a new name below. A name protected by a keep pattern is never
# taken away: it wins over a template fit, and duplicates among protected names are skipped as a collision.
$keptGroups = @($results | Where-Object { $_.KeptBy -ne "" } | Group-Object -Property ExpectedName | Where-Object { $_.Count -gt 1 })
foreach ($group in $keptGroups) {
    $holder = $null
    foreach ($entry in $group.Group) {
        if ($entry.KeptBy -eq "KeepPattern") { $holder = $entry; break }
    }
    if ($null -eq $holder) {
        foreach ($entry in $group.Group) {
            if ($entry.KeptFromIntune) { $holder = $entry; break }
        }
    }
    if ($null -eq $holder) {
        $holder = $group.Group[0]
    }
    foreach ($entry in $group.Group) {
        if ($entry.KeptBy -eq "Template" -and -not [object]::ReferenceEquals($entry, $holder)) {
            $entry.KeptBy = ""
            $entry.ExpectedName = $entry.NameResult.Name
        }
    }
}

# --- Draw random digits for every device that has no name to keep ---
$keptNameCount = 0
foreach ($entry in $results) {
    if ($entry.KeptBy -eq "KeepPattern") {
        $keptNameCount++
        continue
    }
    if (-not $entry.IsValid -or $entry.KeptBy -ne "" -or $entry.NameResult.RandomLength -eq 0) { continue }
    $randomName = New-RandomDeviceName -Prefix $entry.NameResult.NamePrefix -Suffix $entry.NameResult.NameSuffix -Length $entry.NameResult.RandomLength -NamesTaken $namesTaken
    if ($randomName -eq "") {
        $entry.IsValid = $false
        $entry.Reason = "NoFreeName"
    }
    else {
        $entry.ExpectedName = $randomName
        [void]$namesTaken.Add($randomName)
    }
}

# --- Collision check: two records that would end up with the same name are both skipped ---
$collisionGroups = @($results | Where-Object { $_.IsValid } | Group-Object -Property ExpectedName | Where-Object { $_.Count -gt 1 })
foreach ($group in $collisionGroups) {
    $serials = @($group.Group | ForEach-Object { $_.SerialNumber }) -join ', '
    foreach ($entry in $group.Group) {
        $entry.IsValid = $false
        $entry.Reason = "NameCollision"
    }
    Write-Output "WARNING: $($group.Count) Autopilot devices would get the same name '$($group.Name)' (serial numbers: $serials). These devices are skipped."
    Write-RjRbLog -Message "Name collision on '$($group.Name)' for serial numbers $serials. Devices skipped." -Verbose
}

# --- Apply: compare with Intune and Autopilot, queue the rename and update the Autopilot record ---
Write-Output ""
if ($WhatIfMode) {
    Write-Output "Comparing names (dry run, nothing is written)..."
}
else {
    Write-Output "Comparing names and applying changes..."
}
Write-Output "---------------------"

$changedDeviceCount = 0
$noChangeCount = 0
$notEnrolledCount = 0
$renameQueuedCount = 0
$renamePendingCount = 0
$autopilotUpdatedCount = 0
$renameDisabledCount = 0
$notCompanyOwnedCount = 0
$notEntraJoinedCount = 0
$nameInUseCount = 0
$invalidNameCount = 0
$limitReachedCount = 0
$failedCount = 0

foreach ($entry in $results) {
    if (-not $entry.IsValid) {
        $invalidNameCount++
        $nameHint = ""
        if ($entry.ExpectedName -ne "") { $nameHint = " ('$($entry.ExpectedName)')" }
        Write-Output "SKIP serial '$($entry.SerialNumber)', group tag '$($entry.GroupTag)': $($entry.Reason)$nameHint"
        continue
    }

    $expected = $entry.ExpectedName
    $intuneDevice = $entry.IntuneDevice

    # Intune decision (string comparisons are case-insensitive)
    if ($null -eq $intuneDevice) {
        $entry.IntuneAction = "NotEnrolled"
        $notEnrolledCount++
    }
    else {
        $entry.IntuneName = [string]$intuneDevice.deviceName
        $joinType = [string]$intuneDevice.joinType
        $otherDevicesWithName = 0
        if ($namesInUse.ContainsKey($expected)) {
            $otherDevicesWithName = @($namesInUse[$expected] | Where-Object { $_ -ne [string]$intuneDevice.id }).Count
        }

        if ($entry.IntuneName -eq $expected) {
            $entry.IntuneAction = "AlreadyNamed"
        }
        elseif (-not $RenameEnrolledDevices) {
            $entry.IntuneAction = "RenameDisabled"
            $renameDisabledCount++
        }
        elseif (([string]$intuneDevice.managedDeviceOwnerType) -ne 'company') {
            $entry.IntuneAction = "NotCompanyOwned"
            $notCompanyOwnedCount++
        }
        elseif ($joinType -in @('hybridAzureADJoined', 'azureADRegistered')) {
            $entry.IntuneAction = "NotEntraJoined"
            $notEntraJoinedCount++
        }
        elseif ($otherDevicesWithName -gt 0) {
            $entry.IntuneAction = "NameInUseByOtherDevice"
            $nameInUseCount++
        }
        else {
            $entry.IntuneAction = "Rename"
        }
    }

    # Autopilot decision: the record always converges to the expected name, also for devices that are
    # not enrolled yet (the name is applied at the next Autopilot deployment).
    if ($entry.AutopilotName -eq $expected) {
        $entry.AutopilotAction = "AlreadyNamed"
    }
    else {
        $entry.AutopilotAction = "Update"
    }

    $wantsWrite = ($entry.IntuneAction -eq "Rename") -or ($entry.AutopilotAction -eq "Update")
    if (-not $wantsWrite) {
        $noChangeCount++
        continue
    }

    if ($MaxChangesPerRun -gt 0 -and $changedDeviceCount -ge $MaxChangesPerRun) {
        if ($entry.IntuneAction -eq "Rename") { $entry.IntuneAction = "MaxChangesReached" }
        if ($entry.AutopilotAction -eq "Update") { $entry.AutopilotAction = "MaxChangesReached" }
        $entry.Reason = "MaxChangesReached"
        $limitReachedCount++
        continue
    }

    $deviceChanged = $false

    if ($entry.IntuneAction -eq "Rename") {
        # Do not queue a second rename while one is still pending or active from an earlier run.
        $pendingRename = $null
        try {
            $actionCheck = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices/$($intuneDevice.id)?`$select=deviceActionResults" -Method GET -ErrorAction Stop
            $pendingRename = @($actionCheck.deviceActionResults | Where-Object { $_.actionName -eq 'setDeviceName' -and $_.actionState -in @('pending', 'active') }) | Select-Object -First 1
        }
        catch {
            Write-RjRbLog -Message "WARNING: Could not check pending actions for '$($entry.IntuneName)' (Intune id: $($intuneDevice.id)). Proceeding with the rename. Error: $($_.Exception.Message)" -Verbose
        }

        if ($pendingRename) {
            $entry.IntuneAction = "RenamePending"
            $renamePendingCount++
            Write-Output "INFO: Intune rename of '$($entry.IntuneName)' to '$expected' is already $($pendingRename.actionState) (queued: $($pendingRename.startDateTime)). Not queued again."
        }
        elseif ($WhatIfMode) {
            $entry.IntuneAction = "WouldRenameQueue"
            $renameQueuedCount++
            $deviceChanged = $true
            Write-Output "DRY RUN: would queue Intune rename '$($entry.IntuneName)' -> '$expected' (serial '$($entry.SerialNumber)')"
        }
        else {
            try {
                Invoke-GraphWriteRequest -Uri "https://graph.microsoft.com/beta/deviceManagement/managedDevices/$($intuneDevice.id)/setDeviceName" -Body @{ deviceName = $expected }
                $entry.IntuneAction = "RenameQueued"
                $renameQueuedCount++
                $deviceChanged = $true
                Write-Output "Intune rename queued: '$($entry.IntuneName)' -> '$expected' (serial '$($entry.SerialNumber)'; applied at next check-in and restart)"
                Write-RjRbLog -Message "Intune rename queued for '$($entry.IntuneName)' (Intune id: $($intuneDevice.id)) -> '$expected'." -Verbose
            }
            catch {
                $entry.IntuneAction = "RenameFailed"
                $failedCount++
                Write-Output "ERROR: Intune rename of '$($entry.IntuneName)' to '$expected' failed: $($_.Exception.Message)"
                Write-RjRbLog -Message "WARNING: Failed to queue the Intune rename of '$($entry.IntuneName)' (Intune id: $($intuneDevice.id)) to '$expected' via POST beta/deviceManagement/managedDevices/.../setDeviceName. If the error is 403 Forbidden, the managed identity requires the 'DeviceManagementManagedDevices.PrivilegedOperations.All' application permission in Entra ID. Error: $($_.Exception.Message)" -NoDebugOnly
            }
            Start-Sleep -Milliseconds 200
        }
    }

    if ($entry.AutopilotAction -eq "Update") {
        if ($WhatIfMode) {
            $entry.AutopilotAction = "WouldUpdate"
            $autopilotUpdatedCount++
            $deviceChanged = $true
            Write-Output "DRY RUN: would set Autopilot name '$($entry.AutopilotName)' -> '$expected' (serial '$($entry.SerialNumber)')"
        }
        else {
            try {
                Invoke-GraphWriteRequest -Uri "https://graph.microsoft.com/beta/deviceManagement/windowsAutopilotDeviceIdentities/$($entry.AutopilotId)/updateDeviceProperties" -Body @{ displayName = $expected }
                $entry.AutopilotAction = "Updated"
                $autopilotUpdatedCount++
                $deviceChanged = $true
                Write-Output "Autopilot name updated: '$($entry.AutopilotName)' -> '$expected' (serial '$($entry.SerialNumber)')"
                Write-RjRbLog -Message "Autopilot display name updated for serial '$($entry.SerialNumber)' (Autopilot id: $($entry.AutopilotId)) -> '$expected'." -Verbose
            }
            catch {
                $entry.AutopilotAction = "UpdateFailed"
                $failedCount++
                Write-Output "ERROR: Autopilot name update for serial '$($entry.SerialNumber)' to '$expected' failed: $($_.Exception.Message)"
                Write-RjRbLog -Message "WARNING: Failed to update the Autopilot display name for serial '$($entry.SerialNumber)' (Autopilot id: $($entry.AutopilotId)) via POST beta/deviceManagement/windowsAutopilotDeviceIdentities/.../updateDeviceProperties. If the error is 403 Forbidden, the managed identity requires the 'DeviceManagementServiceConfig.ReadWrite.All' application permission in Entra ID. Error: $($_.Exception.Message)" -NoDebugOnly
            }
            Start-Sleep -Milliseconds 200
        }
    }

    if ($deviceChanged) {
        $changedDeviceCount++
    }
}

if ($limitReachedCount -gt 0) {
    Write-Output ""
    Write-Output "INFO: The limit of $MaxChangesPerRun changed devices was reached. $limitReachedCount further device(s) are processed in a later run."
}

# --- Summary ---
Write-Output ""
Write-Output "Summary"
Write-Output "---------------------"
Write-Output "Autopilot devices total: $($autopilotDevices.Count)"
Write-Output "Autopilot devices in scope: $($results.Count)"
if ($keepNamePatterns.Count -gt 0) {
    Write-Output "Devices that keep their current name (keep pattern): $keptNameCount"
}
Write-Output "Devices with nothing to write: $noChangeCount"
Write-Output "Devices not enrolled in Intune (Autopilot record only): $notEnrolledCount"
if ($WhatIfMode) {
    Write-Output "Intune renames that would be queued: $renameQueuedCount"
    Write-Output "Autopilot names that would be updated: $autopilotUpdatedCount"
}
else {
    Write-Output "Intune renames queued: $renameQueuedCount"
    Write-Output "Autopilot names updated: $autopilotUpdatedCount"
}
Write-Output "Intune renames already pending from an earlier run: $renamePendingCount"
Write-Output "Skipped Intune rename, renaming enrolled devices is off: $renameDisabledCount"
Write-Output "Skipped Intune rename, not corporate-owned: $notCompanyOwnedCount"
Write-Output "Skipped Intune rename, hybrid joined or Entra registered: $notEntraJoinedCount"
Write-Output "Skipped Intune rename, name in use by another device: $nameInUseCount"
Write-Output "Skipped, no valid name (unusable values, too long, invalid, collision, no free random name): $invalidNameCount"
Write-Output "Not processed, change limit reached: $limitReachedCount"
Write-Output "Failed writes: $failedCount"
Write-RjRbLog -Message "Run complete. Changed devices: $changedDeviceCount, renames queued: $renameQueuedCount, Autopilot updated: $autopilotUpdatedCount, failed: $failedCount, dry run: $WhatIfMode." -Verbose

if ($failedCount -gt 0) {
    Write-Error "$failedCount write(s) to Intune or Autopilot failed. See the device table and the job log for details." -ErrorAction Continue
}

#endregion

########################################################
#region     Structured Output (Output Data)
########################################################

# Emitted last on purpose so the tables are not interleaved with the progress output. Every table gets its
# own RjTableTitle marker and its own column set. A marker is only written when rows follow it, because
# the portal applies the name to the next table it receives.
Write-Output ""

# Table 1: summary counters
$summaryValues = [ordered]@{
    "Autopilot devices total"                                  = $autopilotDevices.Count
    "Without group tag (ignored)"                              = $noGroupTagCount
    "Excluded by group tag filter"                             = $filteredOutCount
    "Excluded by the exclude list"                             = $excludedByListCount
    "In scope"                                                 = $results.Count
    "Devices with nothing to write"                            = $noChangeCount
    "Devices not enrolled in Intune (Autopilot record only)"   = $notEnrolledCount
    "Intune renames already pending from an earlier run"       = $renamePendingCount
    "Skipped Intune rename, renaming enrolled devices is off"  = $renameDisabledCount
    "Skipped Intune rename, not corporate-owned"               = $notCompanyOwnedCount
    "Skipped Intune rename, hybrid joined or Entra registered" = $notEntraJoinedCount
    "Skipped Intune rename, name in use by another device"     = $nameInUseCount
    "Skipped, no valid name"                                   = $invalidNameCount
    "Not processed, change limit reached"                      = $limitReachedCount
    "Failed writes"                                            = $failedCount
}
if ($keepNamePatterns.Count -gt 0) {
    $summaryValues["Keep their current name (keep pattern)"] = $keptNameCount
}
if ($WhatIfMode) {
    $summaryValues["Devices that would change"] = $changedDeviceCount
    $summaryValues["Intune renames that would be queued"] = $renameQueuedCount
    $summaryValues["Autopilot names that would be updated"] = $autopilotUpdatedCount
}
else {
    $summaryValues["Devices changed"] = $changedDeviceCount
    $summaryValues["Intune renames queued"] = $renameQueuedCount
    $summaryValues["Autopilot names updated"] = $autopilotUpdatedCount
}
$summaryRows = @(foreach ($metric in $summaryValues.Keys) {
        [PSCustomObject]@{ Metric = $metric; Value = [int]$summaryValues[$metric] }
    })
Write-Output ([PSCustomObject]@{ RjTableTitle = "Summary" })
Write-Output $summaryRows

# Tables 2-4: devices by outcome
$changedRows = [System.Collections.Generic.List[object]]::new()
$skippedRows = [System.Collections.Generic.List[object]]::new()
$alreadyNamedRows = [System.Collections.Generic.List[object]]::new()
foreach ($entry in $results) {
    switch (Get-DeviceOutcome -Entry $entry) {
        "Changed" {
            $changedRows.Add([PSCustomObject]@{
                    SerialNumber    = $entry.SerialNumber
                    GroupTag        = $entry.GroupTag
                    IntuneName      = $entry.IntuneName
                    AutopilotName   = $entry.AutopilotName
                    NewName         = $entry.ExpectedName
                    IntuneAction    = $entry.IntuneAction
                    AutopilotAction = $entry.AutopilotAction
                })
        }
        "AlreadyNamed" {
            $enrolled = "Yes"
            if ($entry.IntuneAction -eq "NotEnrolled") { $enrolled = "No" }
            $alreadyNamedRows.Add([PSCustomObject]@{
                    SerialNumber = $entry.SerialNumber
                    GroupTag     = $entry.GroupTag
                    DeviceName   = $entry.ExpectedName
                    Enrolled     = $enrolled
                })
        }
        default {
            # Reason carries the name problem or the change limit; otherwise the Intune action that blocked the rename.
            $reason = $entry.Reason
            if ($reason -eq "") { $reason = $entry.IntuneAction }
            $skippedRows.Add([PSCustomObject]@{
                    SerialNumber    = $entry.SerialNumber
                    GroupTag        = $entry.GroupTag
                    ExpectedName    = $entry.ExpectedName
                    IntuneName      = $entry.IntuneName
                    AutopilotName   = $entry.AutopilotName
                    IntuneAction    = $entry.IntuneAction
                    AutopilotAction = $entry.AutopilotAction
                    Reason          = $reason
                })
        }
    }
}

if ($results.Count -eq 0) {
    Write-Output "No Autopilot devices in scope."
}

$changesTitle = "Applied changes"
if ($WhatIfMode) { $changesTitle = "Planned changes (dry run)" }
if ($changedRows.Count -gt 0) {
    Write-Output "$($changedRows.Count) device(s) with changes:"
    Write-Output ([PSCustomObject]@{ RjTableTitle = $changesTitle })
    Write-Output $changedRows.ToArray()
}
elseif ($results.Count -gt 0) {
    Write-Output "No device changes."
}

if ($skippedRows.Count -gt 0) {
    Write-Output "$($skippedRows.Count) skipped device(s):"
    Write-Output ([PSCustomObject]@{ RjTableTitle = "Skipped devices" })
    Write-Output $skippedRows.ToArray()
}
elseif ($results.Count -gt 0) {
    Write-Output "No skipped devices."
}

if ($alreadyNamedRows.Count -gt 0) {
    Write-Output "$($alreadyNamedRows.Count) device(s) already named:"
    Write-Output ([PSCustomObject]@{ RjTableTitle = "Devices already named" })
    Write-Output $alreadyNamedRows.ToArray()
}
elseif ($results.Count -gt 0) {
    Write-Output "No devices already named."
}

#endregion

########################################################
#region     Cleanup
########################################################

Write-Output ""
Write-Output "Cleanup"
Write-Output "---------------------"

try {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
    Write-RjRbLog -Message "Disconnected from Microsoft Graph." -Verbose
}
catch {
    Write-Warning "Could not cleanly disconnect from Microsoft Graph: $_"
}

Write-Output ""
Write-Output "Done!"

#endregion
