<#
    .SYNOPSIS
    Remove this user's app, phone, OATH and FIDO2 MFA methods

    .DESCRIPTION
    Removes the authenticator app, phone, software OATH token and FIDO2 security key methods of this user, so they have to register MFA again at the next sign-in. Optionally the user gets an email about the reset.

    .PARAMETER UserName
    User principal name of the user the runbook acts on. Set by the portal from the selected user.

    .PARAMETER NotifyUser
    Whether the user is emailed about the reset. Preset in the runbook customization.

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

    .PARAMETER LanguageOverride
    Forces the email language, DE or EN. Empty picks the language from the user's usage location. Preset in the runbook customization.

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
            "LanguageOverride": {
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

    # LanguageOverride allows forcing a specific notification email language ('DE' or 'EN'); empty = auto-detect from usage location
    [ValidateSet('', 'DE', 'EN')]
    [string]$LanguageOverride = "",

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.4.0"
Write-RjRbLog -Message "Version: $Version" -Verbose
Write-RjRbLog -Message "UserName: $UserName" -Verbose
Write-RjRbLog -Message "NotifyUser: $NotifyUser" -Verbose
Write-RjRbLog -Message "LanguageOverride: $LanguageOverride" -Verbose
Write-RjRbLog -Message "BrandingHeaderImageUrl: $BrandingHeaderImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterImageUrl: $BrandingFooterImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterLink: $BrandingFooterLink" -Verbose
Write-RjRbLog -Message "BrandingAccentColor: $BrandingAccentColor" -Verbose
Write-RjRbLog -Message "BrandingTextColor: $BrandingTextColor" -Verbose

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

Write-Output ""
Write-Output "Get StatusQuo"
Write-Output "---------------------"

try {
    # usageLocation is not part of the default user properties; it picks the language of the notification email
    $statusQuo = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/users/$([uri]::EscapeDataString($UserName))?`$select=id,displayName,userPrincipalName,mail,usageLocation" -Method GET -ErrorAction Stop
}
catch {
    Write-Error "User '$UserName' could not be resolved. Verify the User Principal Name is correct. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "User lookup failed."
}

$CurrentDisplayName = $statusQuo.displayName
$CurrentUpn = $statusQuo.userPrincipalName
$CurrentMail = $statusQuo.mail
$CurrentUsageLocation = $statusQuo.usageLocation

Write-Output "User:          $CurrentDisplayName <$CurrentUpn>"
Write-Output "Primary email: $(if ([string]::IsNullOrWhiteSpace($CurrentMail)) { '(none)' } else { $CurrentMail })"

if ($NotifyUser) {
    if ([string]::IsNullOrWhiteSpace($CurrentMail)) {
        Write-RjRbLog -Message "WARNING: NotifyUser is enabled but the target user has no primary email address. The notification email will be skipped."
    }
    if ([string]::IsNullOrWhiteSpace($EmailFrom)) {
        Write-Error "NotifyUser is enabled but the 'RJReport.EmailSender' tenant setting is empty. Configure a valid sender email address in RealmJoin settings or disable NotifyUser." -ErrorAction Continue
        throw "Sender email address not configured."
    }
}

#endregion

########################################################
#region     Email Branding Function
########################################################

#endregion

########################################################
#region     Main Part
########################################################

"## Trying to remove the authenticator app, phone, software OATH and FIDO2 methods of user '$UserName'"

$authenticationUri = "https://graph.microsoft.com/beta/users/$([uri]::EscapeDataString($UserName))/authentication"

# "Find phone auth. methods for user $UserName"
$phoneAMs = Get-GraphPagedResult -Uri "$authenticationUri/phoneMethods"

# "Find Authenticator App auth methods for user $UserName"
$appAMs = Get-GraphPagedResult -Uri "$authenticationUri/microsoftAuthenticatorMethods"

# "Find Classic OATH App auth methods for user $UserName"
$OATHAMs = Get-GraphPagedResult -Uri "$authenticationUri/softwareOathMethods"

# "Find FIDO2 auth methods for user $UserName"
$fido2AMs = Get-GraphPagedResult -Uri "$authenticationUri/fido2Methods"

[int]$count = 0
while (($count -le 3) -and (($phoneAMs) -or ($appAMs) -or ($OATHAMs) -or ($fido2AMs))) {
    $count++;

    $phoneAMs | ForEach-Object {
        "## Trying to remove mobile phone method, id: $($_.id)"
        try {
            Invoke-MgGraphRequest -Uri "$authenticationUri/phoneMethods/$($_.id)" -Method DELETE -ErrorAction Stop | Out-Null
        }
        catch {
            "## Failed or not found. "
            Write-RjRbLog -Message "Removing the mobile phone method failed: $($_.Exception.Message)" -Verbose
        }
    }

    $OATHAMs | ForEach-Object {
        "## Trying to remove OATH method, id: $($_.id)"
        try {
            Invoke-MgGraphRequest -Uri "$authenticationUri/softwareOathMethods/$($_.id)" -Method DELETE -ErrorAction Stop | Out-Null
        }
        catch {
            "## Failed or not found. "
            Write-RjRbLog -Message "Removing the OATH method failed: $($_.Exception.Message)" -Verbose
        }
    }

    $fido2AMs | ForEach-Object {
        "## Trying to remove FIDO2 method, id: $($_.id)"
        try {
            Invoke-MgGraphRequest -Uri "$authenticationUri/fido2Methods/$($_.id)" -Method DELETE -ErrorAction Stop | Out-Null
        }
        catch {
            "## Failed or not found. "
            Write-RjRbLog -Message "Removing the FIDO2 method failed: $($_.Exception.Message)" -Verbose
        }
    }

    $appAMs | ForEach-Object {
        "## Trying to remove app method, id: $($_.id)"
        try {
            Invoke-MgGraphRequest -Uri "$authenticationUri/microsoftAuthenticatorMethods/$($_.id)" -Method DELETE -ErrorAction Stop | Out-Null
        }
        catch {
            "## Failed or not found. "
            Write-RjRbLog -Message "Removing the app method failed: $($_.Exception.Message)" -Verbose
        }
    }

    "## Waiting 10 sec. (AuthMethod removal is not immediate)"
    Start-Sleep -Seconds 10

    # "Find phone auth. methods for user $UserName"
    $phoneAMs = Get-GraphPagedResult -Uri "$authenticationUri/phoneMethods"

    # "Find Authenticator App auth methods for user $UserName"
    $appAMs = Get-GraphPagedResult -Uri "$authenticationUri/microsoftAuthenticatorMethods"

    # "Find Classic OATH App auth methods for user $UserName"
    $OATHAMs = Get-GraphPagedResult -Uri "$authenticationUri/softwareOathMethods"

    # "Find FIDO2 auth methods for user $UserName"
    $fido2AMs = Get-GraphPagedResult -Uri "$authenticationUri/fido2Methods"

}

# Complete only when the last listing found none of the four method types
$removalComplete = -not (($phoneAMs) -or ($appAMs) -or ($OATHAMs) -or ($fido2AMs))
if ($removalComplete) {
    "## All App, OATH, FIDO2 and Mobile Phone MFA methods for '$UserName' successfully removed."
}
else {
    "## Could not remove all MFA methods for '$UserName'. Please review."
}

# Other sign-in methods stay registered (for example Windows Hello for Business or a Temporary Access Pass); list them
# so the requester knows what the user can still sign in with. A failed listing does not affect the reset.
$removedMethodTypes = @(
    '#microsoft.graph.passwordAuthenticationMethod',
    '#microsoft.graph.phoneAuthenticationMethod',
    '#microsoft.graph.microsoftAuthenticatorAuthenticationMethod',
    '#microsoft.graph.softwareOathAuthenticationMethod',
    '#microsoft.graph.fido2AuthenticationMethod'
)
$methodNames = @{
    '#microsoft.graph.emailAuthenticationMethod'                              = 'Email (password reset)'
    '#microsoft.graph.temporaryAccessPassAuthenticationMethod'                = 'Temporary Access Pass'
    '#microsoft.graph.windowsHelloForBusinessAuthenticationMethod'            = 'Windows Hello for Business'
    '#microsoft.graph.platformCredentialAuthenticationMethod'                 = 'Platform credential (macOS)'
    '#microsoft.graph.hardwareOathAuthenticationMethod'                       = 'Hardware OATH token'
    '#microsoft.graph.passwordlessMicrosoftAuthenticatorAuthenticationMethod' = 'Microsoft Authenticator passwordless sign-in'
    '#microsoft.graph.qrCodePinAuthenticationMethod'                          = 'QR code sign-in'
    '#microsoft.graph.externalAuthenticationMethod'                           = 'External authentication method'
}
try {
    $otherMethods = @(Get-GraphPagedResult -Uri "$authenticationUri/methods" | Where-Object { $_.'@odata.type' -notin $removedMethodTypes })
    if ($otherMethods.Count -gt 0) {
        $otherMethodNames = @($otherMethods | ForEach-Object {
                $methodType = [string]$_.'@odata.type'
                if ($methodNames.ContainsKey($methodType)) { $methodNames[$methodType] } else { $methodType -replace '^#microsoft\.graph\.', '' -replace 'AuthenticationMethod$', '' }
            } | Sort-Object | Group-Object | ForEach-Object { if ($_.Count -gt 1) { "$($_.Name) ($($_.Count))" } else { $_.Name } })
        "## Not part of this reset and still registered: $($otherMethodNames -join ', ')"
    }
    else {
        "## No other sign-in methods are registered apart from the password."
    }
}
catch {
    Write-RjRbLog -Message "WARNING: The other sign-in methods of '$UserName' could not be listed: $($_.Exception.Message)"
}

#endregion

########################################################
#region     Notify User
########################################################

Write-Output ""
Write-Output "Notify User"
Write-Output "---------------------"

$brandingMailParams = @{}
if (-not $NotifyUser) {
    Write-Output "NotifyUser is disabled - no notification email sent."
}
elseif (-not $removalComplete) {
    Write-Output "Skipped: not all MFA methods were removed, so no notification email is sent."
}
elseif ([string]::IsNullOrWhiteSpace($CurrentMail)) {
    Write-Output "Skipped: target user has no primary email address."
}
else {
    $tenantDisplayName = "your organization"
    try {
        $tenantInfo = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/organization?`$select=displayName" -Method GET -ErrorAction Stop
        $tenantObj = @($tenantInfo.value)[0]
        if ($tenantObj -and $tenantObj.displayName) {
            $tenantDisplayName = $tenantObj.displayName
        }
    }
    catch {
        Write-RjRbLog -Message "WARNING: Could not retrieve tenant display name. Falling back to a generic value. Error: $($_.Exception.Message)"
    }

    $useGerman = if (-not [string]::IsNullOrWhiteSpace($LanguageOverride)) { $LanguageOverride -eq 'DE' } else { $CurrentUsageLocation -eq 'DE' }

    $serviceDeskSection = ""
    if ($ServiceDeskDisplayName -or $ServiceDeskEmail -or $ServiceDeskPhone -or $ServiceDeskPortalUrl -or $ServiceDeskTicketUrl) {
        if ($useGerman) {
            $serviceDeskSection = "`n`n### Service Desk Kontaktinformationen`n"
        }
        else {
            $serviceDeskSection = "`n`n### Service Desk Contact Information`n"
        }
        if ($ServiceDeskDisplayName) {
            $serviceDeskSection += "`n $($ServiceDeskDisplayName)"
        }
        if ($ServiceDeskEmail) {
            $serviceDeskSection += "`n **Email:** [$($ServiceDeskEmail)](mailto:$($ServiceDeskEmail))"
        }
        if ($ServiceDeskPhone) {
            if ($useGerman) {
                $serviceDeskSection += "`n **Telefon:** [$($ServiceDeskPhone)](tel:$($ServiceDeskPhone))"
            }
            else {
                $serviceDeskSection += "`n **Phone:** [$($ServiceDeskPhone)](tel:$($ServiceDeskPhone))"
            }
        }
        if ($ServiceDeskPortalUrl) {
            $serviceDeskSection += "`n **Portal:** [$($ServiceDeskPortalUrl)]($($ServiceDeskPortalUrl))"
        }
        if ($ServiceDeskTicketUrl) {
            $serviceDeskSection += "`n **Ticket:** [$($ServiceDeskTicketUrl)]($($ServiceDeskTicketUrl))"
        }
    }

    if ($useGerman) {
        $subject = "Ihre MFA-Methoden wurden von einem Administrator zurückgesetzt"
        $markdownContent = @"
Hallo $CurrentDisplayName,

Dies ist eine automatische Benachrichtigung von $tenantDisplayName.

Ein Administrator hat Ihre Multi-Faktor-Authentifizierungsmethoden (MFA) über das RealmJoin-Portal zurückgesetzt: Authenticator-App, Telefonnummern, Software-OATH-Token und FIDO2-Sicherheitsschlüssel wurden entfernt. Sie werden bei der nächsten Anmeldung aufgefordert, Ihre MFA-Methoden neu zu registrieren.

Falls Sie diesen Vorgang nicht erwartet haben oder Fragen haben, wenden Sie sich bitte an Ihre IT-Administration.$serviceDeskSection

Durchgeführt von: $CallerName
Datum (UTC):      $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

Mit freundlichen Grüßen,
IT-Administration

---

*Diese E-Mail wurde automatisch generiert. Bitte antworten Sie nicht auf diese E-Mail.*
"@
    }
    else {
        $subject = "Your MFA methods have been reset by an administrator"
        $markdownContent = @"
Hello $CurrentDisplayName,

This is an automated notification from $tenantDisplayName.

An administrator has reset your multi-factor authentication (MFA) methods through the RealmJoin portal: your authenticator app, phone numbers, software OATH tokens and FIDO2 security keys were removed. You will be prompted to re-enroll your MFA methods the next time you sign in.

If you did not expect this action or have any questions, please contact your IT administrator.$serviceDeskSection

Action performed by: $CallerName
Date (UTC):          $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

Regards,
IT Administration

---

*This email was automatically generated. Please do not reply to this email.*
"@
    }

    # Resolve optional tenant email branding once per run (never fails the send)
    $brandingMailParams = Get-RjRbBrandingMailParams -HeaderImageUrl $BrandingHeaderImageUrl -FooterImageUrl $BrandingFooterImageUrl -FooterLink $BrandingFooterLink -AccentColor $BrandingAccentColor -TextColor $BrandingTextColor

    try {
        Send-RjRbReportEmail -EmailFrom $EmailFrom -EmailTo $CurrentMail -Subject $subject -MarkdownContent $markdownContent -TenantDisplayName $tenantDisplayName -ReportVersion $Version -UseNativeGraphRequest @brandingMailParams
        Write-Output "Notification email sent to $CurrentMail."
    }
    catch {
        Write-Error "Failed to send notification email to '$CurrentMail'. Verify the managed identity has the 'Mail.Send' application permission and that the sender '$EmailFrom' is a valid mailbox in this tenant. Error: $($_.Exception.Message)" -ErrorAction Continue
        throw "Notification email send failed."
    }
}

#endregion

########################################################
#region     Cleanup
########################################################

if (Get-MgContext -ErrorAction SilentlyContinue) {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
}

if (-not $removalComplete) {
    Write-Error "Not all MFA methods of '$UserName' could be removed. Review the remaining methods of the user in the Entra admin center and run the runbook again." -ErrorAction Continue
    throw "MFA reset for '$UserName' is incomplete."
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
