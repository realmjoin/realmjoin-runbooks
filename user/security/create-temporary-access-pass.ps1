<#
	.SYNOPSIS
	Create a Temporary Access Pass for this user

	.DESCRIPTION
	Creates a Temporary Access Pass (TAP) for this user, so they can sign in and set up their authentication methods without a password. Any existing pass is removed first and the new pass is shown in the runbook output. Users with an Entra ID admin role, active or eligible, or in a role-assignable group are refused. For them, use the runbook of the same name in the category Privileged. Optionally the user is emailed the pass.

	.PARAMETER UserName
	User principal name of the user the runbook acts on. Set by the portal from the selected user.

	.PARAMETER LifetimeInMinutes
	How long the pass stays valid, between 60 and 480 minutes.

	.PARAMETER OneTimeUseOnly
	A one-time pass works for a single sign-in; otherwise it can be reused until it expires.

	.PARAMETER NotifyUser
	Whether the user is emailed the new pass, in German for usage location DE and otherwise in English. Preset in the runbook customization.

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

	.PARAMETER ServiceDeskTicketUrl
	Link to the ticket for this request, shown in the email. Preset per run or in the runbook customization; empty means no link.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"UserName": {
				"Hide": true
			},
			"NotifyUser": {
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
			"ServiceDeskTicketUrl": {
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
    [Parameter(Mandatory = $true)]
    [String]$UserName,
    [ValidateScript( { Use-RJInterface -Type Number -DisplayName "Lifetime (minutes)" } )]
    [ValidateRange(60, 480)]
    [int] $LifetimeInMinutes = 240,
    [ValidateScript( { Use-RJInterface -DisplayName "One-time use?" } )]
    [bool] $OneTimeUseOnly = $true,
    [bool] $NotifyUser = $false,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.EmailSender" } )]
    [string] $EmailFrom,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.HeaderImageUrl" } )]
    [string] $BrandingHeaderImageUrl,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.FooterImageUrl" } )]
    [string] $BrandingFooterImageUrl,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.FooterLink" } )]
    [string] $BrandingFooterLink,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.AccentColor" } )]
    [string] $BrandingAccentColor,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.Branding.TextColor" } )]
    [string] $BrandingTextColor,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.ServiceDesk_DisplayName" } )]
    [string] $ServiceDeskDisplayName,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.ServiceDesk_EMail" } )]
    [string] $ServiceDeskEmail,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.ServiceDesk_Phone" } )]
    [string] $ServiceDeskPhone,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.ServiceDesk_PortalUrl" } )]
    [string] $ServiceDeskPortalUrl,
    [string] $ServiceDeskTicketUrl = "",
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "2.0.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "Submitted parameters:" -Verbose
Write-RjRbLog -Message "UserName: $UserName" -Verbose
Write-RjRbLog -Message "LifetimeInMinutes: $LifetimeInMinutes" -Verbose
Write-RjRbLog -Message "OneTimeUseOnly: $OneTimeUseOnly" -Verbose
Write-RjRbLog -Message "NotifyUser: $NotifyUser" -Verbose
Write-RjRbLog -Message "EmailFrom: $EmailFrom" -Verbose
Write-RjRbLog -Message "ServiceDeskDisplayName: $ServiceDeskDisplayName" -Verbose
Write-RjRbLog -Message "ServiceDeskEmail: $ServiceDeskEmail" -Verbose
Write-RjRbLog -Message "ServiceDeskPhone: $ServiceDeskPhone" -Verbose
Write-RjRbLog -Message "ServiceDeskPortalUrl: $ServiceDeskPortalUrl" -Verbose
Write-RjRbLog -Message "ServiceDeskTicketUrl: $ServiceDeskTicketUrl" -Verbose
Write-RjRbLog -Message "BrandingHeaderImageUrl: $BrandingHeaderImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterImageUrl: $BrandingFooterImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterLink: $BrandingFooterLink" -Verbose
Write-RjRbLog -Message "BrandingAccentColor: $BrandingAccentColor" -Verbose
Write-RjRbLog -Message "BrandingTextColor: $BrandingTextColor" -Verbose

#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################

if ($LifetimeInMinutes -lt 60 -or $LifetimeInMinutes -gt 480) {
    Write-Error -Message "Invalid LifetimeInMinutes specified: $LifetimeInMinutes. The valid range is between 60 and 480 minutes." -ErrorAction Continue
    throw "Invalid LifetimeInMinutes: $LifetimeInMinutes. Valid range: 60-480."
}

if ($NotifyUser -and -not $EmailFrom) {
    Write-Error "The sender email address is required when NotifyUser is enabled. Configure the tenant setting RJReport.EmailSender, see https://docs.realmjoin.com/automation/runbooks/runbook-report-settings" -ErrorAction Continue
    throw "EmailFrom is not configured in the runbook customization."
}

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

function Test-LicenseError {
    # True when Graph refused a PIM request because the tenant has no Entra ID P2 license; without it no eligible
    # assignment can exist
    param(
        [System.Management.Automation.ErrorRecord]$ErrorRecord
    )

    return ("$($ErrorRecord.ErrorDetails.Message) $($ErrorRecord.Exception.Message)" -match 'AadPremiumLicenseRequired|licen[cs]e|premium')
}

function Get-RoleDefinitionName {
    # Returns the display name of an Entra ID role definition, or its ID when the name cannot be read
    param(
        [string]$RoleDefinitionId,
        [hashtable]$Cache
    )

    if (-not $Cache.ContainsKey($RoleDefinitionId)) {
        try {
            $roleDefinition = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleDefinitions/$($RoleDefinitionId)?`$select=displayName" -Method GET -ErrorAction Stop
            $Cache[$RoleDefinitionId] = $roleDefinition.displayName
        }
        catch {
            # The name is only for the output; the role counts in any case
            Write-RjRbLog -Message "Could not read the name of role definition '$($RoleDefinitionId)': $($_.Exception.Message)" -Verbose
            $Cache[$RoleDefinitionId] = $RoleDefinitionId
        }
    }

    return $Cache[$RoleDefinitionId]
}

function Get-PrivilegedAccountReason {
    # Lists why the user counts as an admin account: Entra ID roles assigned to the user, active or eligible, and
    # role-assignable groups the user is a member or owner of, also eligible through PIM for Groups. An empty list means
    # none applies. Throws when any part cannot be read, so an admin account is never treated as a regular user.
    param(
        [Parameter(Mandatory = $true)]
        [string]$UserId
    )

    $reasons = [System.Collections.Generic.List[string]]::new()
    $roleNameCache = @{}
    $encodedUserId = [uri]::EscapeDataString($UserId)

    # Active role assignments, including roles activated through PIM
    try {
        $activeAssignments = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleAssignments?`$filter=principalId eq '$($encodedUserId)'&`$select=roleDefinitionId")
    }
    catch {
        Write-Error "Failed to read the Entra ID role assignments of '$UserName': $($_.Exception.Message). The managed identity needs the Graph permission RoleManagement.Read.Directory." -ErrorAction Continue
        throw "Role assignment lookup failed."
    }
    $activeRoleIds = @($activeAssignments | ForEach-Object { $_.roleDefinitionId } | Where-Object { $_ } | Sort-Object -Unique)
    foreach ($roleDefinitionId in $activeRoleIds) {
        $reasons.Add("Entra ID role $(Get-RoleDefinitionName -RoleDefinitionId $roleDefinitionId -Cache $roleNameCache) (active)")
    }

    # Eligible role assignments (PIM). The catch decides and reports, so 2>$null keeps the pager's own error record out
    try {
        $eligibleAssignments = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleEligibilityScheduleInstances?`$filter=principalId eq '$($encodedUserId)'&`$select=roleDefinitionId" 2>$null)
        $eligibleRoleIds = @($eligibleAssignments | ForEach-Object { $_.roleDefinitionId } | Where-Object { $_ -and $_ -notin $activeRoleIds } | Sort-Object -Unique)
        foreach ($roleDefinitionId in $eligibleRoleIds) {
            $reasons.Add("Entra ID role $(Get-RoleDefinitionName -RoleDefinitionId $roleDefinitionId -Cache $roleNameCache) (eligible)")
        }
    }
    catch {
        if (-not (Test-LicenseError -ErrorRecord $_)) {
            Write-Error "Failed to read the eligible Entra ID role assignments of '$UserName': $($_.Exception.Message). The managed identity needs the Graph permission RoleManagement.Read.Directory." -ErrorAction Continue
            throw "Eligible role assignment lookup failed."
        }
        Write-RjRbLog -Message "Eligible role assignments are not available in this tenant (no Entra ID P2): $($_.Exception.Message)" -Verbose
    }

    # Role-assignable groups: only a Privileged Role Administrator or Global Administrator can change their members, so
    # membership or ownership counts whether or not a role is assigned to the group
    try {
        $roleAssignableGroups = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=isAssignableToRole eq true&`$select=id,displayName&`$top=999")
    }
    catch {
        Write-Error "Failed to list the role-assignable groups: $($_.Exception.Message). The managed identity needs the Graph permission GroupMember.Read.All." -ErrorAction Continue
        throw "Role-assignable group lookup failed."
    }

    if ($roleAssignableGroups.Count -eq 0) {
        return , $reasons.ToArray()
    }

    $groupNames = @{}
    foreach ($group in $roleAssignableGroups) {
        $groupNames[$group.id] = $group.displayName
    }
    $groupIds = @($roleAssignableGroups | ForEach-Object { $_.id })

    # Membership, also through nested groups; checkMemberGroups takes at most 20 group IDs per call
    for ($offset = 0; $offset -lt $groupIds.Count; $offset += 20) {
        $groupIdChunk = @($groupIds[$offset..([Math]::Min($offset + 19, $groupIds.Count - 1))])
        try {
            $memberCheck = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$($encodedUserId)/checkMemberGroups" -Method POST -Body (@{ groupIds = $groupIdChunk } | ConvertTo-Json -Depth 3) -ContentType "application/json" -ErrorAction Stop
        }
        catch {
            Write-Error "Failed to check the membership of '$UserName' in role-assignable groups: $($_.Exception.Message). The managed identity needs the Graph permissions GroupMember.Read.All and User.Read.All." -ErrorAction Continue
            throw "Role-assignable group membership check failed."
        }
        foreach ($memberGroupId in @($memberCheck.value)) {
            $reasons.Add("member of the role-assignable group '$($groupNames[$memberGroupId])'")
        }
    }

    # Ownership: an owner can add themselves as a member
    $ownerRequests = @(for ($index = 0; $index -lt $groupIds.Count; $index++) {
            @{
                id     = "$($index + 1)"
                method = "GET"
                url    = "/groups/$($groupIds[$index])/owners?`$select=id"
            }
        })
    $ownerResponses = @(Invoke-RjRbGraphBatch -Requests $ownerRequests -ProgressLabel "role-assignable group owners")
    $groupOwners = @{}
    foreach ($response in $ownerResponses) {
        $requestIndex = [int]$response.id - 1
        if ($response.status -ne 200 -or $requestIndex -lt 0 -or $requestIndex -ge $groupIds.Count) {
            continue
        }
        $owners = @($response.body.value)
        if ($response.body.'@odata.nextLink') {
            try {
                $owners += @(Get-GraphPagedResult -Uri $response.body.'@odata.nextLink' 2>$null)
            }
            catch {
                continue
            }
        }
        $groupOwners[$groupIds[$requestIndex]] = $owners
    }

    # Lookups the batch left unanswered are repeated one at a time. RealmJoin.RunbookHelper 0.8.10 retries a batch
    # sub-request only on 429, so a short 503 or 504 from Graph would otherwise stop the runbook; Invoke-MgGraphRequest
    # retries 429, 503 and 504 itself. Remove this block when the runbook moves to RealmJoin.RunbookHelper 0.8.11,
    # whose Invoke-RjRbGraphBatch retries 503 and 504 with backoff; a lookup that still fails then keeps stopping the runbook.
    $failedOwnerLookups = [System.Collections.Generic.List[string]]::new()
    foreach ($groupId in @($groupIds | Where-Object { -not $groupOwners.ContainsKey($_) })) {
        try {
            $groupOwners[$groupId] = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/groups/$($groupId)/owners?`$select=id" 2>$null)
        }
        catch {
            $failedOwnerLookups.Add("'$($groupNames[$groupId])' ($($_.Exception.Message))")
        }
    }
    if ($failedOwnerLookups.Count -gt 0) {
        Write-Error "Failed to read the owners of the role-assignable group(s) $($failedOwnerLookups -join ', '). The managed identity needs the Graph permission GroupMember.Read.All." -ErrorAction Continue
        throw "Role-assignable group owner lookup failed."
    }
    foreach ($groupId in $groupIds) {
        if (@($groupOwners[$groupId] | Where-Object { $_.id -eq $UserId }).Count -gt 0) {
            $reasons.Add("owner of the role-assignable group '$($groupNames[$groupId])'")
        }
    }

    # Eligible membership or ownership through PIM for Groups. The catch decides and reports, so 2>$null keeps the
    # pager's own error record out
    try {
        $groupEligibilities = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/identityGovernance/privilegedAccess/group/eligibilityScheduleInstances?`$filter=principalId eq '$($encodedUserId)'&`$select=groupId,accessId" 2>$null)
        foreach ($eligibility in $groupEligibilities) {
            if ($eligibility.groupId -and $groupNames.ContainsKey($eligibility.groupId)) {
                $reasons.Add("eligible $($eligibility.accessId) of the role-assignable group '$($groupNames[$eligibility.groupId])'")
            }
        }
    }
    catch {
        if (-not (Test-LicenseError -ErrorRecord $_)) {
            Write-Error "Failed to read the PIM for Groups eligibilities of '$UserName': $($_.Exception.Message). The managed identity needs the Graph permission PrivilegedEligibilitySchedule.Read.AzureADGroup." -ErrorAction Continue
            throw "PIM for Groups eligibility lookup failed."
        }
        Write-RjRbLog -Message "PIM for Groups is not available in this tenant (no Entra ID P2): $($_.Exception.Message)" -Verbose
    }

    return , @($reasons | Select-Object -Unique)
}

#endregion Function Definitions

########################################################
#region     Connect Part
########################################################

try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph: $($_.Exception.Message)" -ErrorAction Continue
    throw
}

#endregion Connect Part

########################################################
#region     StatusQuo & Preflight-Check Part
########################################################

Write-Output "## Create a Temporary Access Pass for '$UserName'"

try {
    $targetUser = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$([uri]::EscapeDataString($UserName))?`$select=id,userPrincipalName,mail,usageLocation" -Method GET -ErrorAction Stop
}
catch {
    Write-Error "Failed to read the user '$UserName': $($_.Exception.Message). The managed identity needs the Graph permission User.Read.All." -ErrorAction Continue
    throw
}
$userEmail = if ($targetUser.mail) { $targetUser.mail } else { $targetUser.userPrincipalName }
$userLanguage = if ($targetUser.usageLocation -eq "DE") { "DE" } else { "EN" }
Write-RjRbLog -Message "User email: $userEmail, Usage location: $($targetUser.usageLocation), Language: $userLanguage" -Verbose

Write-Output ""
Write-Output "Admin account check"
Write-Output "---------------------"
$privilegedReasons = Get-PrivilegedAccountReason -UserId $targetUser.id
if ($privilegedReasons.Count -gt 0) {
    Write-Output "'$UserName' counts as an admin account:"
    foreach ($reason in $privilegedReasons) {
        Write-Output "- $reason"
    }
    Write-Error "No Temporary Access Pass was created, because '$UserName' counts as an admin account. Use the runbook 'Create Temporary Access Pass' in the category 'Privileged' for this account." -ErrorAction Continue
    throw "'$UserName' counts as an admin account."
}
Write-Output "'$UserName' holds no Entra ID role and is in no role-assignable group."

try {
    $existingPasses = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/authentication/temporaryAccessPassMethods")
}
catch {
    Write-Error "Failed to read the existing Temporary Access Passes of '$UserName': $($_.Exception.Message). The managed identity needs the Graph permission UserAuthenticationMethod.ReadWrite.All." -ErrorAction Continue
    throw
}

#endregion StatusQuo & Preflight-Check Part

########################################################
#region     Main Part
########################################################

Write-Output ""
Write-Output "Temporary Access Pass"
Write-Output "---------------------"

# Only one Temporary Access Pass can exist per user, so an existing one is removed first
foreach ($existingPass in $existingPasses) {
    try {
        Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/authentication/temporaryAccessPassMethods/$($existingPass.id)" -Method DELETE -ErrorAction Stop | Out-Null
    }
    catch {
        Write-Error "Failed to remove the existing Temporary Access Pass of '$UserName': $($_.Exception.Message)" -ErrorAction Continue
        throw
    }
}
if ($existingPasses.Count -gt 0) {
    Write-Output "Removed the existing Temporary Access Pass."
}

$passBody = @{
    lifetimeInMinutes = $LifetimeInMinutes
    isUsableOnce      = $OneTimeUseOnly
}
try {
    $pass = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$($targetUser.id)/authentication/temporaryAccessPassMethods" -Method POST -Body ($passBody | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
}
catch {
    Write-Error "Failed to create the Temporary Access Pass for '$UserName': $($_.Exception.Message). The Temporary Access Pass policy needs to include '$UserName' and, when 'One-time use?' is off, allow a reusable pass." -ErrorAction Continue
    throw
}

Write-Output "New Temporary Access Pass for '$UserName' with a lifetime of $LifetimeInMinutes minutes:"
Write-Output ""
Write-Output "$($pass.temporaryAccessPass)"

#region Email Notification

$brandingMailParams = @{}
if ($NotifyUser) {
    # Build Service Desk contact information section
    $serviceDeskSection = ""
    if ($ServiceDeskDisplayName -or $ServiceDeskEmail -or $ServiceDeskPhone -or $ServiceDeskPortalUrl -or $ServiceDeskTicketUrl) {
        if ($userLanguage -eq "DE") {
            $serviceDeskSection = "`n`n---`n`n### Service Desk Kontaktinformationen`n"
        }
        else {
            $serviceDeskSection = "`n`n---`n`n### Service Desk Contact Information`n"
        }
        if ($ServiceDeskDisplayName) {
            $serviceDeskSection += "`n$($ServiceDeskDisplayName)"
        }
        if ($ServiceDeskEmail) {
            $serviceDeskSection += "`n**Email:** [$($ServiceDeskEmail)](mailto:$($ServiceDeskEmail))"
        }
        if ($ServiceDeskPhone) {
            if ($userLanguage -eq "DE") {
                $serviceDeskSection += "`n**Telefon:** [$($ServiceDeskPhone)](tel:$($ServiceDeskPhone))"
            }
            else {
                $serviceDeskSection += "`n**Phone:** [$($ServiceDeskPhone)](tel:$($ServiceDeskPhone))"
            }
        }
        if ($ServiceDeskPortalUrl) {
            $serviceDeskSection += "`n**Portal:** [$($ServiceDeskPortalUrl)]($($ServiceDeskPortalUrl))"
        }
        if ($ServiceDeskTicketUrl) {
            $serviceDeskSection += "`n**Ticket:** [$($ServiceDeskTicketUrl)]($($ServiceDeskTicketUrl))"
        }
    }

    # Build email content based on user's usage location
    if ($userLanguage -eq "DE") {
        $emailSubject = "Ein Temporary Access Pass wurde für Ihr Konto erstellt"
        $markdownContent = @"
# Temporary Access Pass

Hallo,

für Ihr Konto **$UserName** wurde ein neuer **Temporary Access Pass (TAP)** erstellt. Dieser ist **$LifetimeInMinutes Minuten** gültig und kann zur Anmeldung an Ihrem Konto verwendet werden.

Falls Sie davon nichts wissen oder nicht eingebunden waren, wenden Sie sich bitte umgehend an Ihren IT Support.$($serviceDeskSection)

---

*Diese E-Mail wurde automatisch generiert. Bitte antworten Sie nicht auf diese E-Mail.*
"@
    }
    else {
        $emailSubject = "A Temporary Access Pass has been created for your account"
        $markdownContent = @"
# Temporary Access Pass

Hello,

a new **Temporary Access Pass (TAP)** has been created for your account **$UserName**. This pass is valid for **$LifetimeInMinutes minutes** and can be used to sign in to your account.

If you are not aware of this or were not involved, please contact your IT support immediately.$($serviceDeskSection)

---

*This email was automatically generated. Please do not reply to this email.*
"@
    }

    # Resolve optional tenant email branding once per run (never fails the send)
    $brandingMailParams = Get-RjRbBrandingMailParams -HeaderImageUrl $BrandingHeaderImageUrl -FooterImageUrl $BrandingFooterImageUrl -FooterLink $BrandingFooterLink -AccentColor $BrandingAccentColor -TextColor $BrandingTextColor

    try {
        Send-RjRbReportEmail -EmailFrom $EmailFrom -EmailTo $userEmail -Subject $emailSubject -MarkdownContent $markdownContent -ReportVersion $Version -UseNativeGraphRequest @brandingMailParams
        Write-Output ""
        Write-Output "Notification email sent to '$userEmail'."
    }
    catch {
        # The pass exists at this point; a failed notification does not fail the run
        Write-RjRbLog -Message "WARNING: Failed to send the notification email to '$userEmail': $($_.Exception.Message)"
    }
}

#endregion Email Notification

#endregion Main Part

########################################################
#region     Cleanup
########################################################

foreach ($brandingKey in @('HeaderImage', 'FooterImage')) {
    if ($brandingMailParams -and $brandingMailParams.ContainsKey($brandingKey) -and (Test-Path -LiteralPath $brandingMailParams[$brandingKey])) {
        Remove-Item -LiteralPath $brandingMailParams[$brandingKey] -Force -ErrorAction SilentlyContinue
    }
}

if (Get-MgContext -ErrorAction SilentlyContinue) {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
