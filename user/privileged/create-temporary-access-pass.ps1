<#
	.SYNOPSIS
	Create a Temporary Access Pass for this user, also for admin accounts

	.DESCRIPTION
	Creates a Temporary Access Pass (TAP) for this user, also when the user holds an Entra ID admin role or is in a role-assignable group. Only members of the group set for privileged runbooks in the tenant settings can run it; for anyone else it stops without a change. Any existing pass is removed first and the new pass is shown in the runbook output. Optionally the user is emailed the pass.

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

	.PARAMETER OperatorGroupId
	Object ID of the group whose members may run this runbook. Taken from the tenant setting RJPrivileged.OperatorGroupId; when it is empty, the runbook stops without a change.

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
			"OperatorGroupId": {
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
    [string]$UserName,
    [ValidateScript( { Use-RJInterface -Type Number -DisplayName "Lifetime (minutes)" } )]
    [ValidateRange(60, 480)]
    [int]$LifetimeInMinutes = 240,
    [ValidateScript( { Use-RJInterface -DisplayName "One-time use?" } )]
    [bool]$OneTimeUseOnly = $true,
    [bool]$NotifyUser = $false,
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
    [string]$ServiceDeskTicketUrl = "",
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJPrivileged.OperatorGroupId" } )]
    [string]$OperatorGroupId,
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
Write-RjRbLog -Message "LifetimeInMinutes: $LifetimeInMinutes" -Verbose
Write-RjRbLog -Message "OneTimeUseOnly: $OneTimeUseOnly" -Verbose
Write-RjRbLog -Message "NotifyUser: $NotifyUser" -Verbose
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
Write-RjRbLog -Message "ServiceDeskTicketUrl: $ServiceDeskTicketUrl" -Verbose
Write-RjRbLog -Message "OperatorGroupId: $OperatorGroupId" -Verbose

#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################

if ($LifetimeInMinutes -lt 60 -or $LifetimeInMinutes -gt 480) {
    Write-Error "Invalid LifetimeInMinutes specified: $LifetimeInMinutes. The valid range is between 60 and 480 minutes." -ErrorAction Continue
    throw "Invalid LifetimeInMinutes: $LifetimeInMinutes. Valid range: 60-480."
}

if ($NotifyUser -and -not $EmailFrom) {
    Write-Error "The sender email address is required when NotifyUser is enabled. Configure the tenant setting RJReport.EmailSender, see https://docs.realmjoin.com/automation/runbooks/runbook-report-settings" -ErrorAction Continue
    throw "EmailFrom is not configured in the runbook customization."
}

# Without a configured group nobody may run the runbook, so publishing it opens nothing in a tenant that has not set it up
if (-not $OperatorGroupId) {
    Write-Error "No group is set whose members may run privileged runbooks. Set the object ID of that group in the tenant setting RJPrivileged.OperatorGroupId; the runbook documentation on docs.realmjoin.com shows how." -ErrorAction Continue
    throw "The tenant setting RJPrivileged.OperatorGroupId is not set."
}

$parsedOperatorGroupId = [guid]::Empty
if (-not [guid]::TryParse($OperatorGroupId, [ref]$parsedOperatorGroupId)) {
    Write-Error "The tenant setting RJPrivileged.OperatorGroupId must hold the object ID of a group, not '$OperatorGroupId'." -ErrorAction Continue
    throw "The tenant setting RJPrivileged.OperatorGroupId is not a group object ID."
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

function Get-GraphStatusCode {
    # Returns the HTTP status code of a failed Invoke-MgGraphRequest call, or $null when it cannot be determined
    param(
        [System.Management.Automation.ErrorRecord]$ErrorRecord
    )

    try {
        $statusCode = $ErrorRecord.Exception.Response.StatusCode
        if ($null -ne $statusCode) {
            if ($statusCode.PSObject.Properties['value__']) { return [int]$statusCode.value__ }
            return [int]$statusCode
        }
    }
    catch {
        Write-RjRbLog -Message "The Graph error did not expose a status code." -Verbose
    }
    if ($ErrorRecord.Exception.Message -match '(?<!\d)(?<Status>4\d\d|5\d\d)(?!\d)') { return [int]$Matches.Status }
    return $null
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

Write-Output "## Create a Temporary Access Pass for '$UserName' (privileged)"

Write-Output ""
Write-Output "Caller check"
Write-Output "---------------------"

try {
    $operatorGroup = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/groups/$($parsedOperatorGroupId)?`$select=id,displayName" -Method GET -ErrorAction Stop
}
catch {
    if ((Get-GraphStatusCode -ErrorRecord $_) -eq 404) {
        Write-Error "The group '$OperatorGroupId' from the tenant setting RJPrivileged.OperatorGroupId does not exist." -ErrorAction Continue
        throw "The operator group '$OperatorGroupId' was not found."
    }
    Write-Error "Failed to read the group '$OperatorGroupId' from the tenant setting RJPrivileged.OperatorGroupId: $($_.Exception.Message). The managed identity needs the Graph permission GroupMember.Read.All." -ErrorAction Continue
    throw
}

# CallerName is the user principal name of the portal user who started the run; checkMemberGroups includes nested groups
try {
    $callerCheck = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$([uri]::EscapeDataString($CallerName))/checkMemberGroups" -Method POST -Body (@{ groupIds = @($operatorGroup.id) } | ConvertTo-Json -Depth 3) -ContentType "application/json" -ErrorAction Stop
}
catch {
    if ((Get-GraphStatusCode -ErrorRecord $_) -eq 404) {
        Write-Error "'$CallerName' is not a user of this tenant, so the membership in '$($operatorGroup.displayName)' cannot be checked. Only members of this group can run the runbook." -ErrorAction Continue
        throw "The caller '$CallerName' was not found in this tenant."
    }
    Write-Error "Failed to check whether '$CallerName' is a member of '$($operatorGroup.displayName)': $($_.Exception.Message). The managed identity needs the Graph permissions GroupMember.Read.All and User.Read.All." -ErrorAction Continue
    throw
}

if (@($callerCheck.value) -notcontains $operatorGroup.id) {
    Write-Error "No Temporary Access Pass was created, because '$CallerName' is not a member of '$($operatorGroup.displayName)', the group whose members may run privileged runbooks." -ErrorAction Continue
    throw "'$CallerName' may not run this runbook."
}
Write-Output "'$CallerName' is a member of '$($operatorGroup.displayName)'."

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

Write-Output "New Temporary Access Pass for '$UserName' with a lifetime of $LifetimeInMinutes minutes, created by '$CallerName':"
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
