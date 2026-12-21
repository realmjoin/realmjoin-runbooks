<#
	.SYNOPSIS
	Email users before their Entra ID password expires

	.DESCRIPTION
	Emails enabled member users on the chosen days before their password expires, calculated from the last password change and the expiry policy of their domain. Users synced from an on-premises Active Directory are skipped by default, because their password usually expires by the on-premises policy, which Entra ID does not know. If they are included, only the Entra ID policy counts and an earlier on-premises expiry is missed. External users, users of federated domains and passwords that never expire are skipped as well.

	.PARAMETER NotificationDays
	Users get an email when their password expires in exactly this many days. Separate several values with commas, for example 14,7,3,1. Schedule the runbook daily so that no notification day is missed.

	.PARAMETER IncludeSyncedUsers
	Also checks users synced from an on-premises Active Directory whose password expiry is enforced by Entra ID. Their expiry date follows the Entra ID policy only; an earlier expiry by the on-premises policy is not detected.

	.PARAMETER IncludeUserGroup
	Only members of this group are checked, nested groups included. Leave empty to check all enabled member users.

	.PARAMETER ExcludeUserGroup
	Members of this group are never notified, nested groups included, for example service accounts. Leave empty to exclude nobody.

	.PARAMETER OverrideEmailRecipient
	Sends every email to these addresses instead of the users, separated by commas. Use it for tests and pilots. Leave empty to email the users directly.

	.PARAMETER WhatIfMode
	Only reports which users would get an email and at which address, without sending any. Use it for a first run before scheduling.

	.PARAMETER MailLanguage
	Language of the email, English or German. A custom subject or text from the runbook customization replaces the built-in one; dates, the service desk block and the footer still follow this language.

	.PARAMETER AccountSecurityUrl
	Page linked in the email where users change their password. Set it in the runbook customization when users change their password elsewhere; leave empty to omit the link.

	.PARAMETER CustomMailSubject
	Subject of the email in place of the built-in one. Set in the runbook customization; placeholders such as {ExpiryDate} and {DaysLeft} are filled in per user.

	.PARAMETER CustomMailBody
	Markdown text of the email in place of the built-in one. Set in the runbook customization; placeholders such as {DisplayName}, {ExpiryDate} and {PasswordChangeUrl} are filled in per user.

	.PARAMETER EmailFrom
	Sender address of the notification email. Taken from the tenant setting RJReport.EmailSender.

	.PARAMETER BrandingHeaderImageUrl
	Header image of the report email (HTTPS URL, PNG/JPEG/GIF, max 200 KB). Taken from the tenant setting RJReport.Branding.HeaderImageUrl; the default RealmJoin header is used when empty.

	.PARAMETER BrandingFooterImageUrl
	Footer image of the report email (HTTPS URL, PNG/JPEG/GIF, max 200 KB). Taken from the tenant setting RJReport.Branding.FooterImageUrl; the default RealmJoin footer is used when empty.

	.PARAMETER BrandingFooterLink
	Link behind the footer image of the report email. Taken from the tenant setting RJReport.Branding.FooterLink; realmjoin.com is used when empty.

	.PARAMETER BrandingAccentColor
	Accent color of the report email as a 6-digit hex value. Taken from the tenant setting RJReport.Branding.AccentColor; the RealmJoin default is used when empty or invalid.

	.PARAMETER BrandingTextColor
	Text color of the report email as a 6-digit hex value. Taken from the tenant setting RJReport.Branding.TextColor; the RealmJoin default is used when empty or invalid.

	.PARAMETER ServiceDeskDisplayName
	Service desk name shown in the email. Taken from the tenant setting RJReport.ServiceDesk_DisplayName.

	.PARAMETER ServiceDeskEmail
	Service desk email address shown in the email. Taken from the tenant setting RJReport.ServiceDesk_EMail.

	.PARAMETER ServiceDeskPhone
	Service desk phone number shown in the email. Taken from the tenant setting RJReport.ServiceDesk_Phone.

	.PARAMETER ServiceDeskPortalUrl
	Link to the service desk portal shown in the email. Taken from the tenant setting RJReport.ServiceDesk_PortalUrl.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"NotificationDays": {
				"DisplayName": "Notify this many days before expiry"
			},
			"IncludeSyncedUsers": {
				"DisplayName": "Include users synced from on-premises AD?"
			},
			"OverrideEmailRecipient": {
				"DisplayName": "Redirect all emails to"
			},
			"WhatIfMode": {
				"DisplayName": "Dry run?"
			},
			"MailLanguage": {
				"DisplayName": "Email language",
				"Select": {
					"Options": [
						{ "Display": "English", "ParameterValue": "English" },
						{ "Display": "German", "ParameterValue": "German" }
					],
					"ShowValue": false
				}
			},
			"AccountSecurityUrl": {
				"Hide": true
			},
			"CustomMailSubject": {
				"Hide": true
			},
			"CustomMailBody": {
				"Hide": true
			},
			"EmailFrom": {
				"Hide": true
			},
			"BrandingHeaderImageUrl": {
				"Hide": true
			},
			"BrandingFooterImageUrl": {
				"Hide": true
			},
			"BrandingFooterLink": {
				"Hide": true
			},
			"BrandingAccentColor": {
				"Hide": true
			},
			"BrandingTextColor": {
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
			"CallerName": {
				"Hide": true
			}
		}
	}
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }

param(
    [string]$NotificationDays = "14,7,3,1",
    [bool]$IncludeSyncedUsers = $false,
    [ValidateScript( { Use-RJInterface -Type Graph -Entity Group -DisplayName "Only notify members of this group" } )]
    [string]$IncludeUserGroup,
    [ValidateScript( { Use-RJInterface -Type Graph -Entity Group -DisplayName "Exclude members of this group" } )]
    [string]$ExcludeUserGroup,
    [string]$OverrideEmailRecipient,
    [bool]$WhatIfMode = $false,
    [ValidateSet('English', 'German')]
    [string]$MailLanguage = 'English',
    [string]$AccountSecurityUrl = "https://mysignins.microsoft.com/security-info",
    [string]$CustomMailSubject,
    [string]$CustomMailBody,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.EmailSender" } )]
    [string]$EmailFrom,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.HeaderImageUrl" } )]
    [string]$BrandingHeaderImageUrl,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.FooterImageUrl" } )]
    [string]$BrandingFooterImageUrl,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.FooterLink" } )]
    [string]$BrandingFooterLink,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.AccentColor" } )]
    [string]$BrandingAccentColor,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.TextColor" } )]
    [string]$BrandingTextColor,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.ServiceDesk_DisplayName" } )]
    [string]$ServiceDeskDisplayName,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.ServiceDesk_EMail" } )]
    [string]$ServiceDeskEmail,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.ServiceDesk_Phone" } )]
    [string]$ServiceDeskPhone,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.ServiceDesk_PortalUrl" } )]
    [string]$ServiceDeskPortalUrl,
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
Write-RjRbLog -Message "NotificationDays: $NotificationDays" -Verbose
Write-RjRbLog -Message "IncludeSyncedUsers: $IncludeSyncedUsers" -Verbose
Write-RjRbLog -Message "IncludeUserGroup: $IncludeUserGroup" -Verbose
Write-RjRbLog -Message "ExcludeUserGroup: $ExcludeUserGroup" -Verbose
Write-RjRbLog -Message "OverrideEmailRecipient: $OverrideEmailRecipient" -Verbose
Write-RjRbLog -Message "WhatIfMode: $WhatIfMode" -Verbose
Write-RjRbLog -Message "MailLanguage: $MailLanguage" -Verbose
Write-RjRbLog -Message "AccountSecurityUrl: $AccountSecurityUrl" -Verbose
Write-RjRbLog -Message "CustomMailSubject: $CustomMailSubject" -Verbose
Write-RjRbLog -Message "CustomMailBody set: $(-not [string]::IsNullOrWhiteSpace($CustomMailBody))" -Verbose
Write-RjRbLog -Message "EmailFrom: $EmailFrom" -Verbose
Write-RjRbLog -Message "BrandingHeaderImageUrl: $BrandingHeaderImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterImageUrl: $BrandingFooterImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterLink: $BrandingFooterLink" -Verbose
Write-RjRbLog -Message "BrandingAccentColor: $BrandingAccentColor" -Verbose
Write-RjRbLog -Message "BrandingTextColor: $BrandingTextColor" -Verbose
Write-RjRbLog -Message "ServiceDeskDisplayName: $ServiceDeskDisplayName" -Verbose
Write-RjRbLog -Message "ServiceDeskEmail: $ServiceDeskEmail" -Verbose
Write-RjRbLog -Message "ServiceDeskPhone: $ServiceDeskPhone" -Verbose
Write-RjRbLog -Message "ServiceDeskPortalUrl: $ServiceDeskPortalUrl" -Verbose

#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################

# A sender address is required before any mail can be sent
if (-not $EmailFrom) {
    Write-Error "The sender email address is missing. Configure the tenant setting RJReport.EmailSender in the runbook customization (https://docs.realmjoin.com/automation/runbooks/runbook-report-settings)." -ErrorAction Continue
    throw "Missing email sender configuration (RJReport.EmailSender)"
}

# Notification days: whole numbers between 0 and 365, separated by commas
$notificationDayList = @()
foreach ($dayText in @($NotificationDays -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
    $dayValue = 0
    if (-not [int]::TryParse($dayText, [ref]$dayValue) -or $dayValue -lt 0 -or $dayValue -gt 365) {
        Write-Error "'$dayText' in 'Notify this many days before expiry' is not a whole number between 0 and 365." -ErrorAction Continue
        throw "Invalid notification day '$dayText'"
    }
    $notificationDayList += $dayValue
}
$notificationDayList = @($notificationDayList | Sort-Object -Descending -Unique)
if ($notificationDayList.Count -eq 0) {
    Write-Error "'Notify this many days before expiry' is empty. Enter at least one number of days, for example 14,7,3,1." -ErrorAction Continue
    throw "No notification days given"
}
$maxNotificationDay = $notificationDayList[0]
$notificationDaysText = $notificationDayList -join ', '

if ($IncludeUserGroup -and $ExcludeUserGroup -and ($IncludeUserGroup -eq $ExcludeUserGroup)) {
    Write-Error "The same group is selected to include and to exclude users, so nobody would be notified." -ErrorAction Continue
    throw "Include and exclude group are identical"
}

# A redirect value that holds no valid address must stop the run: treating it as empty would email the users
$overrideActive = $false
if ($OverrideEmailRecipient) {
    $overrideAddresses = @($OverrideEmailRecipient -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $invalidOverrideAddresses = @($overrideAddresses | Where-Object { $_ -notmatch '^[^@\s;]+@[^@\s;]+\.[^@\s;]+$' })
    if ($overrideAddresses.Count -eq 0 -or $invalidOverrideAddresses.Count -gt 0) {
        Write-Error "'Redirect all emails to' does not hold valid email addresses: '$OverrideEmailRecipient'. Separate several addresses with commas, or leave the field empty to email the users." -ErrorAction Continue
        throw "Invalid redirect address"
    }
    $OverrideEmailRecipient = $overrideAddresses -join ', '
    $overrideActive = $true
}
$useCustomSubject = -not [string]::IsNullOrWhiteSpace($CustomMailSubject)
$useCustomBody = -not [string]::IsNullOrWhiteSpace($CustomMailBody)

#endregion Parameter Validation

########################################################
#region     Function Definitions
########################################################

function Get-GraphPagedResult {
    <#
        .SYNOPSIS
        Retrieves all items from a paginated Microsoft Graph API endpoint.

        .DESCRIPTION
        Takes an initial Microsoft Graph API URI and retrieves all items across multiple pages
        by following the @odata.nextLink property in the response. Logs progress for slow or
        large pulls and surfaces Graph errors with the failing URI for easier troubleshooting.

        .PARAMETER Uri
        The initial Microsoft Graph API endpoint URI to query. This should be a full URL,
        e.g., "https://graph.microsoft.com/v1.0/admin/serviceAnnouncement/healthOverviews".

        .EXAMPLE
        PS C:\> $allIssues = Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/admin/serviceAnnouncement/issues"
    #>
    param(
        [string]$Uri
    )

    $allResults = [System.Collections.Generic.List[object]]::new()
    $nextLink = $Uri
    $pageCount = 0

    do {
        try {
            $response = Invoke-MgGraphRequest -Uri $nextLink -Method GET -ErrorAction Stop
        }
        catch {
            Write-Error "Failed to retrieve paged data from '$nextLink': $($_.Exception.Message)" -ErrorAction Continue
            throw
        }

        $pageCount++
        if ($response.value) {
            $allResults.AddRange([object[]]$response.value)
        }

        if ($pageCount % 5 -eq 0) {
            Write-RjRbLog -Message "Pagination progress: $pageCount pages, $($allResults.Count) items retrieved so far" -Verbose
        }

        $nextLink = $response.'@odata.nextLink'
    } while ($nextLink)

    if ($pageCount -gt 1) {
        Write-RjRbLog -Message "Pagination complete: $pageCount pages, $($allResults.Count) total items" -Verbose
    }

    return $allResults.ToArray()
}

function Get-GroupMemberUserIdSet {
    <#
        .SYNOPSIS
        Returns the IDs of all users in a group, nested groups included, and the group's display name.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [string]$GroupId
    )

    try {
        $group = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupId)?`$select=id,displayName" -Method GET -ErrorAction Stop
        $members = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$($GroupId)/transitiveMembers?`$select=id&`$top=999")
    }
    catch {
        Write-Error "Failed to read the members of group '$GroupId': $($_.Exception.Message). The managed identity needs the GroupMember.Read.All permission." -ErrorAction Continue
        throw
    }

    $userIds = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($member in $members) {
        if ($member.'@odata.type' -eq '#microsoft.graph.user') {
            [void]$userIds.Add($member.id)
        }
    }

    return [PSCustomObject]@{
        DisplayName = $group.displayName
        UserIds     = $userIds
    }
}

function ConvertTo-UtcDateTime {
    <#
        .SYNOPSIS
        Converts a Graph date value (DateTime or ISO 8601 string) to a UTC DateTime; returns $null when empty.
    #>
    param(
        $Value
    )

    if ($null -eq $Value -or "$Value" -eq '') {
        return $null
    }
    if ($Value -is [datetime]) {
        if ($Value.Kind -eq [System.DateTimeKind]::Unspecified) {
            return [datetime]::SpecifyKind($Value, [System.DateTimeKind]::Utc)
        }
        return $Value.ToUniversalTime()
    }
    return [datetime]::Parse("$Value", [System.Globalization.CultureInfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::AdjustToUniversal -bor [System.Globalization.DateTimeStyles]::AssumeUniversal)
}

function Format-MailText {
    <#
        .SYNOPSIS
        Fills the per-user placeholders of a mail subject or body.
    #>
    param(
        [string]$Text,
        [hashtable]$Values
    )

    $result = $Text
    foreach ($key in $Values.Keys) {
        $result = $result.Replace("{$key}", "$($Values[$key])")
    }
    return $result
}

function Get-MailTemplate {
    <#
        .SYNOPSIS
        Returns the built-in email texts of the selected language.
    #>
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('English', 'German')]
        [string]$Language,
        [string]$ChangeUrl
    )

    $hasChangeUrl = -not [string]::IsNullOrWhiteSpace($ChangeUrl)

    if ($Language -eq 'German') {
        $howTo = if ($hasChangeUrl) {
            @"
## So ändern Sie Ihr Kennwort

1. Öffnen Sie [{PasswordChangeUrl}]({PasswordChangeUrl}) und melden Sie sich mit Ihrem Konto an.
2. Wählen Sie die Option zum Ändern des Kennworts und geben Sie erst Ihr aktuelles und dann ein neues Kennwort ein.
3. Melden Sie sich auf Ihren anderen Geräten und in Ihren Apps mit dem neuen Kennwort an, sobald Sie dazu aufgefordert werden.
"@
        }
        else {
            "Ändern Sie Ihr Kennwort wie gewohnt. Wenn Sie Hilfe brauchen, wenden Sie sich an Ihren Service Desk."
        }

        return @{
            Subject          = "Ihr Kennwort läuft am {ExpiryDate} ab"
            Body             = @"
# Ihr Kennwort läuft bald ab

Guten Tag {DisplayName},

das Kennwort Ihres Kontos **{UserPrincipalName}** läuft am **{ExpiryDate}** ab ({DaysLeftText}).

Bitte ändern Sie es vor diesem Datum. Ist es abgelaufen, müssen Sie bei der nächsten Anmeldung ein neues Kennwort festlegen, bevor Sie weiterarbeiten können.

$howTo
"@
            DateFormat       = 'dd.MM.yyyy'
            Today            = 'heute'
            Tomorrow         = 'morgen'
            InDays           = 'in {0} Tagen'
            ServiceDeskTitle = 'Kontakt zum Service Desk'
            EmailLabel       = 'E-Mail'
            PhoneLabel       = 'Telefon'
            PortalLabel      = 'Portal'
            RedirectNote     = '**Hinweis:** Alle Benachrichtigungen werden umgeleitet. Diese E-Mail war für **{0}** bestimmt.'
            Footer           = '*Diese E-Mail wurde automatisch generiert. Bitte antworten Sie nicht auf diese E-Mail.*'
        }
    }

    $howTo = if ($hasChangeUrl) {
        @"
## How to change your password

1. Open [{PasswordChangeUrl}]({PasswordChangeUrl}) and sign in with your account.
2. Choose to change your password, enter your current password and then a new one.
3. Sign in with the new password on your other devices and apps when they ask for it.
"@
    }
    else {
        "Change your password the way you usually do. If you need help, contact your service desk."
    }

    return @{
        Subject          = "Your password expires on {ExpiryDate}"
        Body             = @"
# Your password expires soon

Hello {DisplayName},

The password of your account **{UserPrincipalName}** expires on **{ExpiryDate}** ({DaysLeftText}).

Please change it before that date. Once it has expired, you have to set a new password at your next sign-in before you can continue working.

$howTo
"@
        DateFormat       = 'yyyy-MM-dd'
        Today            = 'today'
        Tomorrow         = 'tomorrow'
        InDays           = 'in {0} days'
        ServiceDeskTitle = 'Service Desk Contact Information'
        EmailLabel       = 'Email'
        PhoneLabel       = 'Phone'
        PortalLabel      = 'Portal'
        RedirectNote     = '**Note:** All notifications are redirected. This email was meant for **{0}**.'
        Footer           = '*This email was automatically generated. Please do not reply to this email.*'
    }
}

#endregion Function Definitions

########################################################
#region     Connect Part
########################################################

Write-Output "Connecting to Microsoft Graph..."
try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph: $($_.Exception.Message)" -ErrorAction Continue
    throw
}

# Tenant display name for the email (needs Organization.Read.All)
Write-Output "Retrieving tenant information..."
$tenantDisplayName = "Unknown Tenant"
try {
    $organizationResponse = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/organization?`$select=displayName" -Method GET -ErrorAction Stop
    if ($organizationResponse.value -and $organizationResponse.value.Count -gt 0) {
        $tenantDisplayName = $organizationResponse.value[0].displayName
    }
    Write-Output "Tenant: $tenantDisplayName"
}
catch {
    Write-RjRbLog -Message "Failed to retrieve tenant information: $($_.Exception.Message)" -Verbose
}

#endregion Connect Part

########################################################
#region     Data Collection
########################################################

Write-Output ""
Write-Output "Settings"
Write-Output "---------------------"
Write-Output "Notification days before expiry: $notificationDaysText"
Write-Output "Users synced from on-premises AD: $(if ($IncludeSyncedUsers) { 'checked where Entra ID enforces the expiry' } else { 'skipped' })"
if ($overrideActive) {
    Write-Output "Test mode: every email goes to '$OverrideEmailRecipient' instead of the users."
}
if ($WhatIfMode) {
    Write-Output "Dry run: no email is sent, the results show who would get one."
}

# Password expiry policy per domain
Write-Output ""
Write-Output "## Reading the password expiry policy of each domain..."
try {
    $domains = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/domains")
}
catch {
    Write-Error "Failed to read the domains: $($_.Exception.Message). The managed identity needs the Domain.Read.All permission." -ErrorAction Continue
    throw
}
Write-Output "Retrieved $($domains.Count) domain(s)."

# Optional group scope
$includeScope = $null
$excludeScope = $null
if ($IncludeUserGroup) {
    $includeScope = Get-GroupMemberUserIdSet -GroupId $IncludeUserGroup
    Write-Output "Only members of '$($includeScope.DisplayName)' are checked: $($includeScope.UserIds.Count) user(s)."
}
if ($ExcludeUserGroup) {
    $excludeScope = Get-GroupMemberUserIdSet -GroupId $ExcludeUserGroup
    Write-Output "Members of '$($excludeScope.DisplayName)' are not notified: $($excludeScope.UserIds.Count) user(s)."
}

# Enabled member users with their password data
Write-Output ""
Write-Output "## Reading enabled member users. This may take a while in large tenants..."
$userFilter = [System.Uri]::EscapeDataString("accountEnabled eq true and userType eq 'Member'")
$userSelect = "id,displayName,userPrincipalName,mail,passwordPolicies,lastPasswordChangeDateTime,onPremisesSyncEnabled"
try {
    $users = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/users?`$filter=$($userFilter)&`$select=$($userSelect)&`$top=999")
}
catch {
    Write-Error "Failed to read the users: $($_.Exception.Message). The managed identity needs the User.Read.All permission." -ErrorAction Continue
    throw
}
Write-Output "Retrieved $($users.Count) enabled member user(s)."

#endregion Data Collection

########################################################
#region     Data Processing
########################################################

Write-Output ""
Write-Output "## Calculating password expiry dates..."

# Domain policies: Federated, never expires (2147483647), not set, or a number of days
$neverExpiresValue = 2147483647
$domainPolicies = @{}
foreach ($domain in $domains) {
    $validityDays = $domain.passwordValidityPeriodInDays
    $policyState = if ($domain.authenticationType -eq 'Federated') {
        'Federated'
    }
    elseif ($null -eq $validityDays) {
        'NotSet'
    }
    elseif ([long]$validityDays -ge $neverExpiresValue) {
        'NeverExpires'
    }
    else {
        'Expires'
    }
    $policyText = switch ($policyState) {
        'Federated' { "Set by the federated identity provider" }
        'NotSet' { "Not set - skipped" }
        'NeverExpires' { "Never expires" }
        'Expires' { "$validityDays days" }
    }
    $domainPolicies[$domain.id.ToLowerInvariant()] = [PSCustomObject]@{
        Domain         = $domain.id
        Authentication = $domain.authenticationType
        State          = $policyState
        ValidityDays   = if ($policyState -eq 'Expires') { [int]$validityDays } else { $null }
        PolicyText     = $policyText
        Users          = 0
    }
}

$todayUtc = (Get-Date).ToUniversalTime().Date
$expiringUsers = [System.Collections.Generic.List[object]]::new()
$expiredUsers = [System.Collections.Generic.List[object]]::new()
$counters = [ordered]@{
    UsersInScope       = 0
    NotInIncludeGroup  = 0
    InExcludeGroup     = 0
    ExternalUser       = 0
    UnknownDomain      = 0
    FederatedDomain    = 0
    Synced             = 0
    UserNeverExpires   = 0
    DomainNeverExpires = 0
    DomainNotSet       = 0
    NoChangeDate       = 0
    NotDueYet          = 0
}

foreach ($user in $users) {
    if ($includeScope -and -not $includeScope.UserIds.Contains($user.id)) {
        $counters.NotInIncludeGroup++
        continue
    }
    if ($excludeScope -and $excludeScope.UserIds.Contains($user.id)) {
        $counters.InExcludeGroup++
        continue
    }
    $counters.UsersInScope++

    # External users (B2B, also with the user type Member) sign in with the password of their home tenant
    if ($user.userPrincipalName -match '#EXT#') {
        $counters.ExternalUser++
        continue
    }

    $upnDomain = ($user.userPrincipalName -split '@')[-1].ToLowerInvariant()
    $policy = $domainPolicies[$upnDomain]
    if (-not $policy) {
        $counters.UnknownDomain++
        Write-RjRbLog -Message "Skipping '$($user.userPrincipalName)' - domain '$upnDomain' not found" -Verbose
        continue
    }
    $policy.Users++

    if ($policy.State -eq 'Federated') {
        $counters.FederatedDomain++
        continue
    }
    if ($user.onPremisesSyncEnabled -eq $true -and -not $IncludeSyncedUsers) {
        $counters.Synced++
        continue
    }
    if ("$($user.passwordPolicies)" -match 'DisablePasswordExpiration') {
        $counters.UserNeverExpires++
        continue
    }
    if ($policy.State -eq 'NeverExpires') {
        $counters.DomainNeverExpires++
        continue
    }
    if ($policy.State -eq 'NotSet') {
        $counters.DomainNotSet++
        continue
    }

    $lastChange = ConvertTo-UtcDateTime -Value $user.lastPasswordChangeDateTime
    if (-not $lastChange) {
        $counters.NoChangeDate++
        Write-RjRbLog -Message "Skipping '$($user.userPrincipalName)' - no last password change date" -Verbose
        continue
    }

    $expiresOn = $lastChange.AddDays($policy.ValidityDays)
    $daysLeft = ($expiresOn.Date - $todayUtc).Days
    $entry = [PSCustomObject]@{
        UserPrincipalName = $user.userPrincipalName
        DisplayName       = $user.displayName
        Mail              = $user.mail
        LastChange        = $lastChange
        ExpiresOn         = $expiresOn
        DaysLeft          = $daysLeft
        NotifyToday       = ($notificationDayList -contains $daysLeft)
        Result            = ""
    }

    if ($daysLeft -lt 0) {
        $expiredUsers.Add($entry)
    }
    elseif ($daysLeft -le $maxNotificationDay) {
        $expiringUsers.Add($entry)
    }
    else {
        $counters.NotDueYet++
    }
}

$usersToNotify = @($expiringUsers | Where-Object { $_.NotifyToday })

foreach ($policy in ($domainPolicies.Values | Where-Object { $_.State -eq 'NotSet' -and $_.Users -gt 0 })) {
    Write-Output "Domain '$($policy.Domain)' has no password expiry policy set. Its $($policy.Users) user(s) are skipped. Set the policy explicitly to have them checked."
}
Write-Output "Passwords expiring within $maxNotificationDay day(s): $($expiringUsers.Count)"
Write-Output "Users to notify today: $($usersToNotify.Count)"
Write-Output "Passwords already expired: $($expiredUsers.Count)"

#endregion Data Processing

########################################################
#region     Send Email Report
########################################################

Write-Output ""
if ($WhatIfMode) {
    Write-Output "## Dry run - listing the email notifications without sending them..."
}
else {
    Write-Output "## Sending email notifications..."
}

$emailsSent = 0
$emailsWouldSend = 0
$emailsFailed = 0
$noAddress = 0
$brandingMailParams = @{}

if ($usersToNotify.Count -gt 0) {
    # Resolve optional tenant email branding once per run (never fails the send); not needed in a dry run
    if (-not $WhatIfMode) {
        $brandingMailParams = Get-RjRbBrandingMailParams -HeaderImageUrl $BrandingHeaderImageUrl -FooterImageUrl $BrandingFooterImageUrl -FooterLink $BrandingFooterLink -AccentColor $BrandingAccentColor -TextColor $BrandingTextColor
    }

    # Built-in texts of the selected language; a custom subject or body replaces the built-in one
    $mailTemplate = Get-MailTemplate -Language $MailLanguage -ChangeUrl $AccountSecurityUrl

    # Service desk contact block from the RJReport.ServiceDesk_* settings
    $serviceDeskSection = ""
    if ($ServiceDeskDisplayName -or $ServiceDeskEmail -or $ServiceDeskPhone -or $ServiceDeskPortalUrl) {
        $serviceDeskSection = "`n`n### $($mailTemplate.ServiceDeskTitle)`n"
        if ($ServiceDeskDisplayName) {
            $serviceDeskSection += "`n $($ServiceDeskDisplayName)"
        }
        if ($ServiceDeskEmail) {
            $serviceDeskSection += "`n **$($mailTemplate.EmailLabel):** [$($ServiceDeskEmail)](mailto:$($ServiceDeskEmail))"
        }
        if ($ServiceDeskPhone) {
            $serviceDeskSection += "`n **$($mailTemplate.PhoneLabel):** [$($ServiceDeskPhone)](tel:$($ServiceDeskPhone))"
        }
        if ($ServiceDeskPortalUrl) {
            $serviceDeskSection += "`n **$($mailTemplate.PortalLabel):** [$($ServiceDeskPortalUrl)]($($ServiceDeskPortalUrl))"
        }
    }

    foreach ($entry in $usersToNotify) {
        # Checked before the redirect, so a redirected test run sends exactly the emails a live run would send
        if ([string]::IsNullOrWhiteSpace($entry.Mail)) {
            $entry.Result = "No email address"
            $noAddress++
            Write-Output "Skipping '$($entry.UserPrincipalName)' - the user has no email address."
            continue
        }
        $recipient = if ($overrideActive) { $OverrideEmailRecipient } else { $entry.Mail }

        $daysLeftText = switch ($entry.DaysLeft) {
            0 { $mailTemplate.Today }
            1 { $mailTemplate.Tomorrow }
            default { $mailTemplate.InDays -f $entry.DaysLeft }
        }
        $placeholderValues = @{
            DisplayName       = if ($entry.DisplayName) { $entry.DisplayName } else { $entry.UserPrincipalName }
            UserPrincipalName = $entry.UserPrincipalName
            ExpiryDate        = $entry.ExpiresOn.ToString($mailTemplate.DateFormat, [System.Globalization.CultureInfo]::InvariantCulture)
            DaysLeft          = $entry.DaysLeft
            DaysLeftText      = $daysLeftText
            PasswordChangeUrl = $AccountSecurityUrl
        }

        $emailSubject = Format-MailText -Text $(if ($useCustomSubject) { $CustomMailSubject } else { $mailTemplate.Subject }) -Values $placeholderValues
        $mailText = Format-MailText -Text $(if ($useCustomBody) { $CustomMailBody } else { $mailTemplate.Body }) -Values $placeholderValues

        $overrideNote = ""
        if ($overrideActive) {
            $emailSubject = "$emailSubject - $($entry.UserPrincipalName)"
            $overrideNote = ($mailTemplate.RedirectNote -f $entry.UserPrincipalName) + "`n`n"
        }

        $markdownContent = @"
$overrideNote$mailText$serviceDeskSection

---

$($mailTemplate.Footer)
"@

        if ($WhatIfMode) {
            $entry.Result = "Would be sent to $recipient"
            $emailsWouldSend++
            Write-Output "Would notify '$($entry.UserPrincipalName)' (expires $($entry.ExpiresOn.ToString('yyyy-MM-dd'))) - would be sent to $recipient"
            continue
        }

        try {
            $emailParams = @{
                EmailFrom             = $EmailFrom
                EmailTo               = $recipient
                Subject               = $emailSubject
                MarkdownContent       = $markdownContent
                TenantDisplayName     = $tenantDisplayName
                ReportVersion         = $Version
                UseNativeGraphRequest = $true
            }
            Send-RjRbReportEmail @emailParams @brandingMailParams
            $entry.Result = "Sent to $recipient"
            $emailsSent++
            Write-Output "Notified '$($entry.UserPrincipalName)' (expires $($entry.ExpiresOn.ToString('yyyy-MM-dd'))) - sent to $recipient"
        }
        catch {
            $entry.Result = "Failed: $($_.Exception.Message)"
            $emailsFailed++
            Write-Output "Failed to notify '$($entry.UserPrincipalName)': $($_.Exception.Message)"
            Write-RjRbLog -Message "Failed to send the email for '$($entry.UserPrincipalName)' to '$recipient': $($_.Exception.Message)" -Verbose
        }
    }
}
else {
    Write-Output "No password reaches a notification day today."
}

foreach ($entry in $expiringUsers) {
    if (-not $entry.NotifyToday) {
        $entry.Result = "Not a notification day"
    }
}

#endregion Send Email Report

########################################################
#region     Results
########################################################

$summaryRows = @(
    [PSCustomObject]@{ Metric = "Dry run"; Value = $(if ($WhatIfMode) { "Yes - no email sent" } else { "No" }) }
    [PSCustomObject]@{ Metric = "Notification days before expiry"; Value = $notificationDaysText }
    [PSCustomObject]@{ Metric = "Users checked"; Value = $counters.UsersInScope }
    [PSCustomObject]@{ Metric = $(if ($WhatIfMode) { "Emails that would be sent" } else { "Emails sent" }); Value = $(if ($WhatIfMode) { $emailsWouldSend } else { $emailsSent }) }
    [PSCustomObject]@{ Metric = "Emails failed"; Value = $emailsFailed }
    [PSCustomObject]@{ Metric = "Due today, no email address"; Value = $noAddress }
    [PSCustomObject]@{ Metric = "Expiring, not a notification day"; Value = @($expiringUsers | Where-Object { -not $_.NotifyToday }).Count }
    [PSCustomObject]@{ Metric = "Expiring later"; Value = $counters.NotDueYet }
    [PSCustomObject]@{ Metric = "Already expired"; Value = $expiredUsers.Count }
    [PSCustomObject]@{ Metric = "Skipped: external user"; Value = $counters.ExternalUser }
    [PSCustomObject]@{ Metric = "Skipped: synced from on-premises AD"; Value = $counters.Synced }
    [PSCustomObject]@{ Metric = "Skipped: federated domain"; Value = $counters.FederatedDomain }
    [PSCustomObject]@{ Metric = "Skipped: user password never expires"; Value = $counters.UserNeverExpires }
    [PSCustomObject]@{ Metric = "Skipped: domain password never expires"; Value = $counters.DomainNeverExpires }
    [PSCustomObject]@{ Metric = "Skipped: domain policy not set"; Value = $counters.DomainNotSet }
    [PSCustomObject]@{ Metric = "Skipped: no password change date"; Value = $counters.NoChangeDate }
    [PSCustomObject]@{ Metric = "Skipped: domain not found"; Value = $counters.UnknownDomain }
)
if ($includeScope) {
    $summaryRows += [PSCustomObject]@{ Metric = "Not in group '$($includeScope.DisplayName)'"; Value = $counters.NotInIncludeGroup }
}
if ($excludeScope) {
    $summaryRows += [PSCustomObject]@{ Metric = "Excluded by group '$($excludeScope.DisplayName)'"; Value = $counters.InExcludeGroup }
}

Write-Output ""
Write-Output "Summary"
Write-Output "---------------------"
foreach ($row in $summaryRows) {
    Write-Output "$($row.Metric): $($row.Value)"
}

# Output Data tables
if ($expiringUsers.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Expiring passwords' })
    Write-Output @($expiringUsers | Sort-Object DaysLeft, UserPrincipalName | ForEach-Object {
            [PSCustomObject]@{
                'User'                       = $_.UserPrincipalName
                'Display name'               = $_.DisplayName
                'Last password change (UTC)' = $_.LastChange.ToString('yyyy-MM-dd HH:mm:ss')
                'Expires (UTC)'              = $_.ExpiresOn.ToString('yyyy-MM-dd HH:mm:ss')
                'Days left'                  = $_.DaysLeft
                'Email'                      = $_.Result
            }
        })
}
if ($expiredUsers.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Expired passwords' })
    Write-Output @($expiredUsers | Sort-Object DaysLeft -Descending | ForEach-Object {
            [PSCustomObject]@{
                'User'                       = $_.UserPrincipalName
                'Display name'               = $_.DisplayName
                'Last password change (UTC)' = $_.LastChange.ToString('yyyy-MM-dd HH:mm:ss')
                'Expired (UTC)'              = $_.ExpiresOn.ToString('yyyy-MM-dd HH:mm:ss')
                'Days since expiry'          = [math]::Abs($_.DaysLeft)
            }
        })
}
$domainRows = @($domainPolicies.Values | Where-Object { $_.Users -gt 0 } | Sort-Object Domain | ForEach-Object {
        [PSCustomObject]@{
            'Domain'          = $_.Domain
            'Authentication'  = $_.Authentication
            'Password expiry' = $_.PolicyText
            'Users'           = $_.Users
        }
    })
if ($domainRows.Count -gt 0) {
    Write-Output ([PSCustomObject]@{ RjTableTitle = 'Domain policies' })
    Write-Output $domainRows
}
Write-Output ([PSCustomObject]@{ RjTableTitle = 'Summary' })
Write-Output $summaryRows

# A run in which every email failed (for example missing Mail.Send) must not look successful in the job history
if ($emailsFailed -gt 0 -and $emailsSent -eq 0) {
    Write-Error "All $emailsFailed notification email(s) failed. Check the sender address in RJReport.EmailSender and the Mail.Send permission of the managed identity." -ErrorAction Continue
}

#endregion Results

########################################################
#region     Cleanup
########################################################

foreach ($brandingKey in @('HeaderImage', 'FooterImage')) {
    if ($brandingMailParams -and $brandingMailParams.ContainsKey($brandingKey) -and (Test-Path -LiteralPath $brandingMailParams[$brandingKey])) {
        Remove-Item -LiteralPath $brandingMailParams[$brandingKey] -Force -ErrorAction SilentlyContinue
    }
}

Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
