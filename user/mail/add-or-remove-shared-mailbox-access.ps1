<#
	.SYNOPSIS
	Grant or remove this user's access to several shared mailboxes

	.DESCRIPTION
	Gives this user full access, Send As or Send on Behalf on the selected shared mailboxes in one run, or removes that access again. The current access is shown before and after the change, and a failure on one mailbox does not stop the others. Mailboxes that are not shared mailboxes are skipped, and explicit Deny entries are never changed.

	.PARAMETER UserName
	User principal name of the user the runbook acts on. Set by the portal from the selected user.

	.PARAMETER SharedMailboxes
	Shared mailboxes this user gets or loses access to. You can pick several at once; mailboxes of any other type are skipped.

	.PARAMETER Remove
	Grant access gives this user the selected permissions on every selected mailbox, Remove access takes them away.

	.PARAMETER FullAccess
	Full access lets this user open the shared mailboxes and read and manage their content.

	.PARAMETER AutoMapping
	Makes the shared mailboxes appear automatically in this user's Outlook. Applies only when full access is granted.

	.PARAMETER SendAs
	Send As lets this user send email that appears to come from the shared mailbox itself.

	.PARAMETER SendOnBehalf
	Send on Behalf lets this user send email for the shared mailbox. Recipients see this user's name "on behalf of" the mailbox.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"UserName": {
				"Hide": true
			},
			"Remove": {
				"DisplayName": "Action",
				"Default": false,
				"Select": {
					"Options": [
						{
							"Display": "Grant access",
							"ParameterValue": false,
							"Customization": {
								"Show": ["AutoMapping"]
							}
						},
						{
							"Display": "Remove access",
							"ParameterValue": true,
							"Customization": {
								"Hide": ["AutoMapping"]
							}
						}
					],
					"ShowValue": false
				}
			},
			"FullAccess": {
				"DisplayName": "Include full access?"
			},
			"AutoMapping": {
				"DisplayName": "Map the mailboxes in Outlook automatically?"
			},
			"SendAs": {
				"DisplayName": "Include Send As?"
			},
			"SendOnBehalf": {
				"DisplayName": "Include Send on Behalf?"
			},
			"CallerName": {
				"Hide": true
			}
		}
	}
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "ExchangeOnlineManagement"; ModuleVersion = "3.9.2" }

param(
    [Parameter(Mandatory = $true)]
    [string]$UserName,

    [Parameter(Mandatory = $true)]
    [ValidateScript( { Use-RJInterface -Type Graph -Entity User -Attribute userPrincipalName -DisplayName "Shared mailboxes" -Filter "userType eq 'Member' and accountEnabled eq false" } )]
    [string[]]$SharedMailboxes,

    [bool]$Remove = $false,

    [bool]$FullAccess = $true,

    [bool]$AutoMapping = $true,

    [bool]$SendAs = $false,

    [bool]$SendOnBehalf = $false,

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "Submitted parameters:" -Verbose
Write-RjRbLog -Message "UserName: $UserName" -Verbose
Write-RjRbLog -Message "SharedMailboxes: $($SharedMailboxes -join ', ')" -Verbose
Write-RjRbLog -Message "Remove: $Remove" -Verbose
Write-RjRbLog -Message "FullAccess: $FullAccess" -Verbose
Write-RjRbLog -Message "AutoMapping: $AutoMapping" -Verbose
Write-RjRbLog -Message "SendAs: $SendAs" -Verbose
Write-RjRbLog -Message "SendOnBehalf: $SendOnBehalf" -Verbose
Write-RjRbLog -Message "CallerName: $CallerName" -Verbose

#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################

Write-Output ""
Write-Output "Parameter Validation"
Write-Output "---------------------"

# The portal multi-select picker may pass empty entries. Sort-Object -Unique de-duplicates
# case-insensitively, Select-Object -Unique would keep "Sales@contoso.com" and "sales@contoso.com".
$mailboxList = @($SharedMailboxes | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.Trim() } | Sort-Object -Unique)

if ($mailboxList.Count -eq 0) {
    Write-Error "No shared mailbox was selected. Select at least one shared mailbox." -ErrorAction Continue
    throw "No shared mailbox selected."
}

# Permission types in a fixed order. The labels are used in the output and as column names.
$permissionTypes = @()
if ($FullAccess) { $permissionTypes += 'Full access' }
if ($SendAs) { $permissionTypes += 'Send As' }
if ($SendOnBehalf) { $permissionTypes += 'Send on Behalf' }

if ($permissionTypes.Count -eq 0) {
    Write-Error "No permission was selected. Turn on at least one of full access, Send As or Send on Behalf." -ErrorAction Continue
    throw "No permission type selected."
}

$actionLabel = if ($Remove) { "Remove access" } else { "Grant access" }

# AutoMapping only applies when full access is granted. The portal hides the field for "Remove access",
# so its default value arrives here as well and is ignored without a warning.
$useAutoMapping = $FullAccess -and (-not $Remove) -and $AutoMapping

Write-Output "Action: $actionLabel"
Write-Output "Permissions: $($permissionTypes -join ', ')"
if ($FullAccess -and (-not $Remove)) {
    Write-Output "Map the mailboxes in Outlook automatically: $AutoMapping"
}
Write-Output "Mailboxes selected: $($mailboxList.Count)"

#endregion Parameter Validation

########################################################
#region     Connect Part
########################################################

Write-Output ""
Write-Output "Connect to Exchange Online"
Write-Output "---------------------"

try {
    Connect-RjRbExchangeOnline
}
catch {
    Write-Error "Could not connect to Exchange Online: $($_.Exception.Message). Verify that the managed identity of the Automation account has the Exchange.ManageAsApp permission and the Exchange Administrator role." -ErrorAction Continue
    throw "Exchange Online connection could not be established: $($_.Exception.Message)"
}
Write-Output "Connected to Exchange Online."

#endregion Connect Part

########################################################
#region     StatusQuo & Preflight-Check Part
########################################################

#region Functions

function Test-AmbiguousIdentityError {
    param([string]$Message)
    return ($Message -like "*unique recipient*" -or $Message -like "*more than one*recipient*" -or $Message -like "*ambiguous*")
}

function Get-SendOnBehalfEntry {
    # Returns the trustees in GrantSendOnBehalfTo of a mailbox as trimmed strings.
    param([Parameter(Mandatory = $true)] [string]$MailboxIdentity)

    $mailboxWithTrustees = Get-EXOMailbox -Identity $MailboxIdentity -Properties GrantSendOnBehalfTo -ErrorAction Stop
    return @($mailboxWithTrustees.GrantSendOnBehalfTo | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { ([string]$_).Trim() })
}

function Get-AccessState {
    # Returns the access this user has on one mailbox for one permission type:
    # 'Yes', 'No', 'Deny' (an explicit Deny entry exists), 'Inherited' (only inherited entries) or
    # 'Unknown' (the state could not be read; Exchange Online then decides during the change).
    param(
        [Parameter(Mandatory = $true)] [string]$MailboxIdentity,
        [Parameter(Mandatory = $true)] [string]$PermissionType,
        [Parameter(Mandatory = $true)] [string]$UserIdentity,
        [Parameter(Mandatory = $true)] [string[]]$UserIdentifiers
    )

    try {
        switch ($PermissionType) {
            'Full access' {
                $entries = @(Get-MailboxPermission -Identity $MailboxIdentity -User $UserIdentity -ErrorAction Stop | Where-Object { [string]$_.AccessRights -match '\bFullAccess\b' })
                # Exchange Online may return Deny and IsInherited as the strings "True"/"False". Any non-empty
                # string is truthy in PowerShell, so the flags are compared as strings.
                if ($entries | Where-Object { [string]$_.Deny -eq 'True' }) { return 'Deny' }
                if ($entries | Where-Object { [string]$_.IsInherited -ne 'True' }) { return 'Yes' }
                if ($entries.Count -gt 0) { return 'Inherited' }
                return 'No'
            }
            'Send As' {
                $entries = @(Get-RecipientPermission -Identity $MailboxIdentity -Trustee $UserIdentity -AccessRights SendAs -ErrorAction Stop)
                if ($entries | Where-Object { [string]$_.AccessControlType -eq 'Deny' }) { return 'Deny' }
                if ($entries | Where-Object { [string]$_.IsInherited -ne 'True' }) { return 'Yes' }
                if ($entries.Count -gt 0) { return 'Inherited' }
                return 'No'
            }
            'Send on Behalf' {
                # GrantSendOnBehalfTo lists trustees by their Exchange name or another identity. An entry
                # belongs to this user when it equals one of the user's unique identifiers.
                $entries = @(Get-SendOnBehalfEntry -MailboxIdentity $MailboxIdentity)
                foreach ($entry in $entries) {
                    if ($UserIdentifiers -contains $entry) { return 'Yes' }
                }
                return 'No'
            }
        }
    }
    catch {
        Write-RjRbLog -Message "WARNING: Could not read the current $PermissionType state on '$MailboxIdentity': $($_.Exception.Message). Exchange Online decides during the change instead." -Verbose
        return 'Unknown'
    }
}

function Get-FailureHint {
    # Turns the common Exchange Online errors into a next step for the requestor.
    param([string]$Message)

    if (Test-AmbiguousIdentityError -Message $Message) {
        return "Exchange Online reports the identity as ambiguous. Check whether another recipient shares this address."
    }
    if ($Message -like "*inherited*" -or $Message -like "*cannot be removed*" -or $Message -like "*can't be modified*") {
        return "The permission is inherited, for example from a group, and cannot be removed on the mailbox. Adjust the group membership instead."
    }
    if ($Message -like "*couldn't be found*" -or $Message -like "*ObjectNotFound*" -or $Message -like "*management object type*") {
        return "The mailbox or this user could not be resolved in Exchange Online. After a recent creation or rename, directory replication can take a few hours."
    }
    if ($Message -like "*access rights*" -or $Message -like "*management role*" -or $Message -like "*Insufficient*") {
        return "The managed identity lacks the Exchange Online permissions for this change. Verify the Exchange Administrator role."
    }
    return $null
}

function Test-NoChangeError {
    # Errors that mean the requested state is already in place. Reached when the status quo could not be read.
    param(
        [string]$Message,
        [bool]$IsRemove
    )

    if ($IsRemove) {
        return ($Message -like "*no existing permission entry*" -or $Message -like "*isn't present on this object*" -or $Message -like "*not found on this object*" -or $Message -like "*no matching permission*" -or $Message -like "*ManagementObjectNotFoundException*")
    }
    return ($Message -like "*existing permission entry*" -or $Message -like "*already*exist*")
}

function Invoke-MailboxAccessChange {
    # Grants or removes one permission type for this user on one mailbox.
    # Returns an object with Outcome ('Changed', 'Unchanged' or 'Failed') and Detail.
    param(
        [Parameter(Mandatory = $true)] [string]$MailboxIdentity,
        [Parameter(Mandatory = $true)] [string]$PermissionType,
        [Parameter(Mandatory = $true)] [string]$CurrentState,
        [Parameter(Mandatory = $true)] [string]$UserIdentity,
        [bool]$IsRemove,
        [bool]$UseAutoMapping
    )

    # Explicit Deny entries are never changed: a grant would not take effect while the Deny entry exists,
    # and a removal has no access to take away.
    if ($CurrentState -eq 'Deny') {
        if ($IsRemove) {
            return [PSCustomObject]@{ Outcome = 'Unchanged'; Detail = "No access to remove. An explicit Deny entry exists and is left as it is." }
        }
        return [PSCustomObject]@{ Outcome = 'Failed'; Detail = "An explicit Deny entry blocks this permission. Remove the Deny entry in the Exchange admin center, then run the runbook again." }
    }
    if ((-not $IsRemove) -and $CurrentState -eq 'Yes') {
        return [PSCustomObject]@{ Outcome = 'Unchanged'; Detail = "Already granted." }
    }
    if ($IsRemove -and $CurrentState -eq 'No') {
        return [PSCustomObject]@{ Outcome = 'Unchanged'; Detail = "No access to remove." }
    }
    if ($IsRemove -and $CurrentState -eq 'Inherited') {
        return [PSCustomObject]@{ Outcome = 'Failed'; Detail = "The access is inherited, for example from a group, and cannot be removed on the mailbox. Adjust the group membership instead." }
    }

    # Remove-MailboxPermission and Remove-RecipientPermission warn that an access control entry "does not exist"
    # even when they remove the access successfully. The warnings go to the log only; the access read after the
    # change shows the real result.
    $exoWarnings = @()
    try {
        switch ($PermissionType) {
            'Full access' {
                if ($IsRemove) {
                    Remove-MailboxPermission -Identity $MailboxIdentity -User $UserIdentity -AccessRights FullAccess -InheritanceType All -Confirm:$false -WarningAction SilentlyContinue -WarningVariable exoWarnings -ErrorAction Stop | Out-Null
                    foreach ($exoWarning in $exoWarnings) {
                        Write-RjRbLog -Message "Exchange Online note while removing full access on '$MailboxIdentity': $($exoWarning.Message)" -Verbose
                    }
                    return [PSCustomObject]@{ Outcome = 'Changed'; Detail = "Full access removed." }
                }
                Add-MailboxPermission -Identity $MailboxIdentity -User $UserIdentity -AccessRights FullAccess -AutoMapping $UseAutoMapping -Confirm:$false -ErrorAction Stop | Out-Null
                $mappingNote = if ($UseAutoMapping) { " The mailbox is mapped in Outlook automatically." } else { "" }
                return [PSCustomObject]@{ Outcome = 'Changed'; Detail = "Full access granted.$mappingNote" }
            }
            'Send As' {
                if ($IsRemove) {
                    Remove-RecipientPermission -Identity $MailboxIdentity -Trustee $UserIdentity -AccessRights SendAs -Confirm:$false -WarningAction SilentlyContinue -WarningVariable exoWarnings -ErrorAction Stop | Out-Null
                    foreach ($exoWarning in $exoWarnings) {
                        Write-RjRbLog -Message "Exchange Online note while removing Send As on '$MailboxIdentity': $($exoWarning.Message)" -Verbose
                    }
                    return [PSCustomObject]@{ Outcome = 'Changed'; Detail = "Send As removed." }
                }
                Add-RecipientPermission -Identity $MailboxIdentity -Trustee $UserIdentity -AccessRights SendAs -Confirm:$false -ErrorAction Stop | Out-Null
                return [PSCustomObject]@{ Outcome = 'Changed'; Detail = "Send As granted." }
            }
            'Send on Behalf' {
                # Set-Mailbox reports no error when the trustee is already in the list, so the outcome is
                # taken from the number of trustees before and after the change. @{Add}/@{Remove} keeps all
                # other trustees of the mailbox.
                $trusteesBefore = @(Get-SendOnBehalfEntry -MailboxIdentity $MailboxIdentity)
                if ($IsRemove -and $trusteesBefore.Count -eq 0) {
                    return [PSCustomObject]@{ Outcome = 'Unchanged'; Detail = "No access to remove." }
                }
                $trusteeChange = if ($IsRemove) { @{ Remove = $UserIdentity } } else { @{ Add = $UserIdentity } }
                Set-Mailbox -Identity $MailboxIdentity -GrantSendOnBehalfTo $trusteeChange -Confirm:$false -WarningAction SilentlyContinue -ErrorAction Stop | Out-Null
                $trusteesAfter = @(Get-SendOnBehalfEntry -MailboxIdentity $MailboxIdentity)
                if ($trusteesAfter.Count -eq $trusteesBefore.Count) {
                    $unchangedDetail = if ($IsRemove) { "No access to remove." } else { "Already granted." }
                    return [PSCustomObject]@{ Outcome = 'Unchanged'; Detail = $unchangedDetail }
                }
                $changedDetail = if ($IsRemove) { "Send on Behalf removed." } else { "Send on Behalf granted." }
                return [PSCustomObject]@{ Outcome = 'Changed'; Detail = $changedDetail }
            }
        }
    }
    catch {
        $errorMessage = $_.Exception.Message
        if (Test-NoChangeError -Message $errorMessage -IsRemove $IsRemove) {
            $unchangedDetail = if ($IsRemove) { "No access to remove." } else { "Already granted." }
            return [PSCustomObject]@{ Outcome = 'Unchanged'; Detail = $unchangedDetail }
        }
        $hint = Get-FailureHint -Message $errorMessage
        $failureDetail = if ($hint) { "$hint Error: $errorMessage" } else { $errorMessage }
        return [PSCustomObject]@{ Outcome = 'Failed'; Detail = $failureDetail }
    }
}

function Get-AccessRow {
    # One row per mailbox with a column per selected permission type, for the console and the Output Data tab.
    param(
        [Parameter(Mandatory = $true)] [object]$Mailbox,
        [Parameter(Mandatory = $true)] [hashtable]$States,
        [Parameter(Mandatory = $true)] [string[]]$PermissionTypes
    )

    $row = [ordered]@{
        Mailbox = $Mailbox.DisplayName
        Address = $Mailbox.Address
    }
    foreach ($permissionType in $PermissionTypes) {
        $row[$permissionType] = $States[$permissionType]
    }
    return [PSCustomObject]$row
}

#endregion Functions

Write-Output ""
Write-Output "Preflight-Check"
Write-Output "---------------------"

Write-Output "Checking the mailbox of '$UserName'..."
try {
    $userMailbox = Get-EXOMailbox -Identity $UserName -ErrorAction Stop
}
catch {
    Write-Error "No mailbox was found for '$UserName': $($_.Exception.Message). The user may not be licensed for Exchange Online, or the mailbox is not provisioned yet." -ErrorAction Continue
    throw "Mailbox of '$UserName' not found in Exchange Online."
}

# The primary SMTP address is unique across all recipients and is used as this user's identity in every
# permission cmdlet. The Name in the Identity property is not, and a generic name fails as ambiguous.
$userIdentity = [string]$userMailbox.PrimarySmtpAddress
if ([string]::IsNullOrWhiteSpace($userIdentity)) {
    $userIdentity = $UserName
}
$userObjectId = [string]$userMailbox.ExternalDirectoryObjectId

# Identifiers that can appear in GrantSendOnBehalfTo for this user.
$userIdentifiers = @(
    $userMailbox.Name, $userMailbox.Identity, $userMailbox.DistinguishedName, $userMailbox.ExternalDirectoryObjectId,
    $userMailbox.Guid, $userMailbox.PrimarySmtpAddress, $userMailbox.UserPrincipalName
) | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { ([string]$_).Trim() }
$userIdentifiers = @($userIdentifiers)

Write-Output "User mailbox found: $($userMailbox.DisplayName) ($userIdentity)"

Write-Output ""
Write-Output "Checking the selected mailboxes..."

$targetMailboxes = @()
$skippedMailboxes = @()
$seenObjectIds = @()

foreach ($mailboxInput in $mailboxList) {
    $candidate = $null
    $skipReason = $null

    try {
        $candidate = Get-EXOMailbox -Identity $mailboxInput -ErrorAction Stop
    }
    catch {
        $lookupError = $_.Exception.Message
        if (Test-AmbiguousIdentityError -Message $lookupError) {
            $skipReason = "Matches more than one recipient in Exchange Online."
        }
        else {
            $skipReason = "No mailbox found in Exchange Online."
        }
        Write-RjRbLog -Message "Lookup of '$mailboxInput' failed: $lookupError" -Verbose
    }

    if ($candidate) {
        $candidateObjectId = [string]$candidate.ExternalDirectoryObjectId
        if (($candidateObjectId -and $candidateObjectId -eq $userObjectId) -or ([string]$candidate.PrimarySmtpAddress -ieq $userIdentity)) {
            $skipReason = "This is the mailbox of the selected user."
        }
        elseif ([string]$candidate.RecipientTypeDetails -ne 'SharedMailbox') {
            $skipReason = "Not a shared mailbox (mailbox type: $($candidate.RecipientTypeDetails))."
        }
        elseif ($candidateObjectId -and ($seenObjectIds -contains $candidateObjectId)) {
            # Two picker values can resolve to the same mailbox; it is processed once.
            Write-RjRbLog -Message "'$mailboxInput' resolves to a mailbox that is already in the list and is processed once." -Verbose
            continue
        }
    }

    if ($skipReason) {
        $skippedMailboxes += [PSCustomObject]@{
            Mailbox = $mailboxInput
            Reason  = $skipReason
        }
        Write-Output " - SKIPPED : '$mailboxInput' - $skipReason"
        Write-RjRbLog -Message "WARNING: Skipping '$mailboxInput': $skipReason" -Verbose
        continue
    }

    $seenObjectIds += $candidateObjectId
    $mailboxAddress = [string]$candidate.PrimarySmtpAddress
    if ([string]::IsNullOrWhiteSpace($mailboxAddress)) {
        $mailboxAddress = $candidateObjectId
    }
    $targetMailboxes += [PSCustomObject]@{
        DisplayName = [string]$candidate.DisplayName
        Address     = $mailboxAddress
    }
    Write-Output " - OK      : $($candidate.DisplayName) ($mailboxAddress)"
}

if ($targetMailboxes.Count -eq 0) {
    Write-Error "None of the selected mailboxes is a shared mailbox that can be processed. See the SKIPPED entries above." -ErrorAction Continue
    throw "No shared mailbox left to process."
}

Write-Output ""
Write-Output "Get StatusQuo"
Write-Output "---------------------"
Write-Output "Reading the current access of $userIdentity on $($targetMailboxes.Count) shared mailbox(es)..."

$StatusQuo = @{}
$accessBefore = @()

foreach ($mailbox in $targetMailboxes) {
    $states = @{}
    foreach ($permissionType in $permissionTypes) {
        $states[$permissionType] = Get-AccessState -MailboxIdentity $mailbox.Address -PermissionType $permissionType -UserIdentity $userIdentity -UserIdentifiers $userIdentifiers
    }
    $StatusQuo[$mailbox.Address] = $states
    $accessBefore += Get-AccessRow -Mailbox $mailbox -States $states -PermissionTypes $permissionTypes

    $stateText = ($permissionTypes | ForEach-Object { "$($_): $($states[$_])" }) -join ' | '
    Write-Output "$($mailbox.DisplayName) ($($mailbox.Address)) - $stateText"
}

#endregion StatusQuo & Preflight-Check Part

########################################################
#region     Main Part
########################################################

Write-Output ""
if ($Remove) {
    Write-Output "Removing access"
}
else {
    Write-Output "Granting access"
}
Write-Output "---------------------"

$changes = @()
$unchanged = @()
$failures = @()

foreach ($mailbox in $targetMailboxes) {
    foreach ($permissionType in $permissionTypes) {
        $changeParams = @{
            MailboxIdentity = $mailbox.Address
            PermissionType  = $permissionType
            CurrentState    = $StatusQuo[$mailbox.Address][$permissionType]
            UserIdentity    = $userIdentity
            IsRemove        = $Remove
            UseAutoMapping  = $useAutoMapping
        }
        $result = Invoke-MailboxAccessChange @changeParams

        switch ($result.Outcome) {
            'Changed' {
                $changes += [PSCustomObject]@{
                    Mailbox    = $mailbox.DisplayName
                    Address    = $mailbox.Address
                    Permission = $permissionType
                    Action     = if ($Remove) { "Removed" } else { "Granted" }
                }
                Write-Output " - CHANGED   : $($mailbox.DisplayName) - $($result.Detail)"
            }
            'Unchanged' {
                $unchanged += [PSCustomObject]@{
                    Mailbox    = $mailbox.DisplayName
                    Address    = $mailbox.Address
                    Permission = $permissionType
                    Reason     = $result.Detail
                }
                Write-Output " - UNCHANGED : $($mailbox.DisplayName) - $($permissionType): $($result.Detail)"
            }
            default {
                $failures += [PSCustomObject]@{
                    Mailbox    = $mailbox.DisplayName
                    Address    = $mailbox.Address
                    Permission = $permissionType
                    Reason     = $result.Detail
                }
                Write-Output " - FAILED    : $($mailbox.DisplayName) - $($permissionType)"
                Write-RjRbLog -Message "WARNING: $permissionType on '$($mailbox.Address)' failed: $($result.Detail)" -Verbose
            }
        }
    }
}

Write-Output ""
Write-Output "Result"
Write-Output "---------------------"
Write-Output "Access of $userIdentity after the change:"

$accessAfter = @()
foreach ($mailbox in $targetMailboxes) {
    $states = @{}
    foreach ($permissionType in $permissionTypes) {
        $states[$permissionType] = Get-AccessState -MailboxIdentity $mailbox.Address -PermissionType $permissionType -UserIdentity $userIdentity -UserIdentifiers $userIdentifiers
    }
    $accessAfter += Get-AccessRow -Mailbox $mailbox -States $states -PermissionTypes $permissionTypes

    $stateText = ($permissionTypes | ForEach-Object { "$($_): $($states[$_])" }) -join ' | '
    Write-Output "$($mailbox.DisplayName) ($($mailbox.Address)) - $stateText"
}

Write-Output ""
Write-Output "Summary: $($changes.Count) changed, $($unchanged.Count) unchanged, $($failures.Count) failed, $($skippedMailboxes.Count) mailbox(es) skipped."
foreach ($failure in $failures) {
    Write-Output " - $($failure.Mailbox) ($($failure.Permission)): $($failure.Reason)"
}

# Output Data tables, emitted last. A marker is only written when rows follow it.
Write-Output ([PSCustomObject]@{ RjTableTitle = 'Access before' })
Write-Output $accessBefore

Write-Output ([PSCustomObject]@{ RjTableTitle = 'Access after' })
Write-Output $accessAfter

if ($changes.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Changes' })
    Write-Output $changes
}

if ($unchanged.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Unchanged' })
    Write-Output $unchanged
}

if ($failures.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Failed' })
    Write-Output $failures
}

if ($skippedMailboxes.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Skipped mailboxes' })
    Write-Output $skippedMailboxes
}

Write-Output ([PSCustomObject]@{ RjTableTitle = 'Summary' })
Write-Output @(
    [PSCustomObject]@{ Metric = 'User'; Value = $userIdentity }
    [PSCustomObject]@{ Metric = 'Action'; Value = $actionLabel }
    [PSCustomObject]@{ Metric = 'Permissions'; Value = ($permissionTypes -join ', ') }
    [PSCustomObject]@{ Metric = 'Mailboxes processed'; Value = [string]$targetMailboxes.Count }
    [PSCustomObject]@{ Metric = 'Changed'; Value = [string]$changes.Count }
    [PSCustomObject]@{ Metric = 'Unchanged'; Value = [string]$unchanged.Count }
    [PSCustomObject]@{ Metric = 'Failed'; Value = [string]$failures.Count }
    [PSCustomObject]@{ Metric = 'Mailboxes skipped'; Value = [string]$skippedMailboxes.Count }
)

#endregion Main Part

########################################################
#region     Cleanup
########################################################

Write-Output ""
Write-Output "Disconnecting from Exchange Online..."
Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue | Out-Null

# A failed change fails the job after the session is closed, so a partial success does not show up as a
# clean run in the portal. Skipped mailboxes were reported above and do not fail the run on their own.
if ($failures.Count -gt 0) {
    Write-Error "$($failures.Count) of $($changes.Count + $unchanged.Count + $failures.Count) permission change(s) failed for $userIdentity. The Failed table and the WARNING messages above name the reason per mailbox." -ErrorAction Continue
    throw "$($failures.Count) permission change(s) failed for $userIdentity."
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
