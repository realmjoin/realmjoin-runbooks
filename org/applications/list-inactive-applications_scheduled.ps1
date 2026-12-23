<#
	.SYNOPSIS
	List unused or ownerless applications, optionally critical ones only

	.DESCRIPTION
	Lists applications that nobody has signed in to for a given number of days, or that have no enabled user as owner. The check can be limited to own, third-party or Microsoft apps and to apps holding critical API permissions or Entra ID roles. Nothing is changed. Usage data needs a Microsoft Entra ID P1 or P2 license. The report can be sent by email or provided as a download link.

	.PARAMETER AppOrigin
	Own apps are registered in this tenant, third-party apps in other organizations. "All apps including Microsoft" adds the service principals of Microsoft applications, which have no owner and can rarely be removed.

	.PARAMETER PermissionFilter
	"Any permissions" checks every application in scope. "Only apps with critical permissions or roles" checks only applications holding at least one entry of "Critical API permissions" or "Critical Entra ID roles".

	.PARAMETER CriticalApiPermissions
	Application permissions that make an app critical, separated by commas; for APIs other than Microsoft Graph write the API name and a slash first. Taken from the tenant setting CriticalAppAccess.ApiPermissions or a built-in list. Enter none to skip.

	.PARAMETER CriticalEntraRoles
	Entra ID roles that make an app critical when assigned to it for the whole tenant, by name or template ID, separated by commas. Taken from the tenant setting CriticalAppAccess.EntraRoles or a built-in list. Enter none to skip.

	.PARAMETER OwnerFilter
	"Ignore owner" lists inactive apps. "Only apps without owner" lists own apps without an enabled user as owner, whatever their usage. "Inactive or without owner" lists inactive apps and own apps without owner. Owners are checked for own apps only.

	.PARAMETER Days
	Applications with no sign-in for at least this many days, or none at all, count as inactive. With 0 the usage is not checked and the other filters alone decide.

	.PARAMETER EmailFrom
	Sender address of the report email. Taken from the tenant setting RJReport.EmailSender.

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

	.PARAMETER SendEmailReport
	Send the report to the recipient email address.

	.PARAMETER EmailTo
	Send the report to these addresses. Separate several with commas; each recipient gets a separate email.

	.PARAMETER ReportFileFormat
	Deliver the report as CSV, as an Excel workbook, or both.

	.PARAMETER CreateDownloadLink
	Also upload the report and return a download link that expires after a few days.

	.PARAMETER ContainerName
	Storage container the report files are uploaded to. Set per runbook.

	.PARAMETER ResourceGroupName
	Resource group of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.ResourceGroup.

	.PARAMETER StorageAccountName
	Storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.StorageAccountName.

	.PARAMETER SubscriptionId
	Subscription ID of the storage account for report uploads. Taken from the tenant setting RJReport.StorageAccount.SubscriptionId; the subscription the managed identity signs in to is used when empty.

	.PARAMETER LinkExpiryDays
	Number of days a download link stays valid. Taken from the tenant setting RJReport.StorageAccount.LinkExpiryDays.

	.PARAMETER CallerName
	Name of the user who started the runbook. Set by the portal and recorded for auditing.

	.INPUTS
	RunbookCustomization: {
		"Parameters": {
			"AppOrigin": {
				"DisplayName": "Applications to check"
			},
			"PermissionFilter": {
				"DisplayName": "Permissions and roles",
				"Select": {
					"Options": [
						{
							"Display": "Any permissions",
							"ParameterValue": "Any permissions",
							"Customization": {
								"Hide": [ "CriticalApiPermissions", "CriticalEntraRoles" ]
							}
						},
						{
							"Display": "Only apps with critical permissions or roles",
							"ParameterValue": "Only apps with critical permissions or roles",
							"Customization": {
								"Show": [ "CriticalApiPermissions", "CriticalEntraRoles" ]
							}
						}
					],
					"ShowValue": false
				}
			},
			"CriticalApiPermissions": {
				"DisplayName": "Critical API permissions"
			},
			"CriticalEntraRoles": {
				"DisplayName": "Critical Entra ID roles"
			},
			"OwnerFilter": {
				"DisplayName": "Owner filter",
				"Select": {
					"Options": [
						{
							"Display": "Ignore owner",
							"ParameterValue": "Ignore owner",
							"Customization": {
								"Show": [ "Days" ]
							}
						},
						{
							"Display": "Only apps without owner",
							"ParameterValue": "Only apps without owner",
							"Customization": {
								"Hide": [ "Days" ]
							}
						},
						{
							"Display": "Inactive or without owner",
							"ParameterValue": "Inactive or without owner",
							"Customization": {
								"Show": [ "Days" ]
							}
						}
					],
					"ShowValue": false
				}
			},
			"Days": {
				"DisplayName": "Days without sign-in"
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
			"SendEmailReport": {
				"DisplayName": "Send the report by email?",
				"Hide": true
			},
			"EmailTo": {
				"DisplayName": "Recipient email address(es)",
				"Hide": true
			},
			"ReportFileFormat": {
				"DisplayName": "Report file format",
				"Hide": true,
				"Select": {
					"Options": [
						{
							"Display": "CSV & XLSX",
							"ParameterValue": "CSV & XLSX"
						},
						{
							"Display": "CSV only",
							"ParameterValue": "CSV only"
						},
						{
							"Display": "XLSX only",
							"ParameterValue": "XLSX only"
						}
					],
					"ShowValue": false
				}
			},
			"CreateDownloadLink": {
				"DisplayName": "Create a download link?",
				"Hide": true
			},
			"ContainerName": {
				"Hide": true
			},
			"ResourceGroupName": {
				"Hide": true
			},
			"StorageAccountName": {
				"Hide": true
			},
			"SubscriptionId": {
				"Hide": true
			},
			"LinkExpiryDays": {
				"Hide": true
			},
			"CallerName": {
				"Hide": true
			}
		},
		"ParameterList": [
			{
				"DisplayName": "Report delivery",
				"DisplayAfter": "Days",
				"Select": {
					"Options": [
						{
							"Display": "Output Data only",
							"ParameterValue": "Output Data only",
							"Customization": {
								"Default": { "SendEmailReport": false, "CreateDownloadLink": false },
								"Hide": [ "EmailTo", "ReportFileFormat" ]
							}
						},
						{
							"Display": "Also email the report",
							"ParameterValue": "Also email the report",
							"Customization": {
								"Default": { "SendEmailReport": true, "CreateDownloadLink": false },
								"Show": [ "EmailTo", "ReportFileFormat" ],
								"Mandatory": [ "EmailTo" ]
							}
						},
						{
							"Display": "Also create a download link",
							"ParameterValue": "Also create a download link",
							"Customization": {
								"Default": { "SendEmailReport": false, "CreateDownloadLink": true },
								"Show": [ "ReportFileFormat" ],
								"Hide": [ "EmailTo" ]
							}
						},
						{
							"Display": "Also email & download link",
							"ParameterValue": "Also email & download link",
							"Customization": {
								"Default": { "SendEmailReport": true, "CreateDownloadLink": true },
								"Show": [ "EmailTo", "ReportFileFormat" ],
								"Mandatory": [ "EmailTo" ]
							}
						}
					]
				},
				"Default": "Output Data only"
			}
		]
	}

#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "Microsoft.Graph.Authentication"; ModuleVersion = "2.41.2" }
#Requires -Modules @{ModuleName = "Az.Accounts"; ModuleVersion = "5.5.2" }

param(
    [ValidateSet('Own apps only', 'Own and third-party apps', 'All apps including Microsoft')]
    [string]$AppOrigin = 'Own and third-party apps',

    [ValidateSet('Any permissions', 'Only apps with critical permissions or roles')]
    [string]$PermissionFilter = 'Any permissions',

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "CriticalAppAccess.ApiPermissions" } )]
    [object]$CriticalApiPermissions = "Application.ReadWrite.All, AppRoleAssignment.ReadWrite.All, Directory.ReadWrite.All, Domain.ReadWrite.All, Policy.ReadWrite.PermissionGrant, PrivilegedAccess.ReadWrite.AzureADGroup, PrivilegedAssignmentSchedule.ReadWrite.AzureADGroup, PrivilegedEligibilitySchedule.ReadWrite.AzureADGroup, RoleAssignmentSchedule.ReadWrite.Directory, RoleEligibilitySchedule.ReadWrite.Directory, RoleManagement.ReadWrite.Directory, UserAuthenticationMethod.ReadWrite.All",

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "CriticalAppAccess.EntraRoles" } )]
    [object]$CriticalEntraRoles = "Global Administrator, Privileged Role Administrator, Privileged Authentication Administrator, Application Administrator, Cloud Application Administrator, Hybrid Identity Administrator",

    [ValidateSet('Ignore owner', 'Only apps without owner', 'Inactive or without owner')]
    [string]$OwnerFilter = 'Ignore owner',

    [ValidateRange(0, 3650)]
    [int]$Days = 90,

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

    [bool]$SendEmailReport = $false,

    [string]$EmailTo,

    [ValidateSet('CSV only', 'CSV & XLSX', 'XLSX only')]
    [string]$ReportFileFormat = 'CSV & XLSX',

    [bool]$CreateDownloadLink = $false,

    [string]$ContainerName = "list-inactive-applications",

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.ResourceGroup" } )]
    [string]$ResourceGroupName,

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.StorageAccountName" } )]
    [string]$StorageAccountName,

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.SubscriptionId" } )]
    [string]$SubscriptionId,

    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "RJReport.StorageAccount.LinkExpiryDays" } )]
    [ValidateRange(1, 3650)]
    [int]$LinkExpiryDays = 6,

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

# The RealmJoin API returns the job streams to its caller, not the job exception. PowerShell runs this block for every
# terminating error that no try/catch handles: it writes the reason to the error stream as well, unless the runbook
# wrote the same text with Write-Error right before, and 'break' then ends the job with the original error as before.
trap {
    $trapError = $_
    $trapReason = $trapError.Exception.Message
    # $Error[0] is the error that fired the trap; only the errors before it count as already written
    $alreadyWritten = @($Error | Select-Object -Skip 1 -First 5 | Where-Object {
            (-not [object]::ReferenceEquals($_, $trapError)) -and
            ($_.Exception -is [Microsoft.PowerShell.Commands.WriteErrorException]) -and ($_.Exception.Message -eq $trapReason)
        }).Count -gt 0
    if (-not $alreadyWritten) {
        if ($trapError.ErrorDetails -and $trapError.ErrorDetails.Message) { $trapReason = "$trapReason $($trapError.ErrorDetails.Message)" }
        Write-Error -Message $trapReason -ErrorAction Continue
    }
    break
}

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "Submitted parameters:" -Verbose
Write-RjRbLog -Message "AppOrigin: $AppOrigin" -Verbose
Write-RjRbLog -Message "PermissionFilter: $PermissionFilter" -Verbose
Write-RjRbLog -Message "CriticalApiPermissions: $(@($CriticalApiPermissions) -join ', ')" -Verbose
Write-RjRbLog -Message "CriticalEntraRoles: $(@($CriticalEntraRoles) -join ', ')" -Verbose
Write-RjRbLog -Message "OwnerFilter: $OwnerFilter" -Verbose
Write-RjRbLog -Message "Days: $Days" -Verbose
Write-RjRbLog -Message "EmailFrom: $EmailFrom" -Verbose
Write-RjRbLog -Message "BrandingHeaderImageUrl: $BrandingHeaderImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterImageUrl: $BrandingFooterImageUrl" -Verbose
Write-RjRbLog -Message "BrandingFooterLink: $BrandingFooterLink" -Verbose
Write-RjRbLog -Message "BrandingAccentColor: $BrandingAccentColor" -Verbose
Write-RjRbLog -Message "BrandingTextColor: $BrandingTextColor" -Verbose
Write-RjRbLog -Message "SendEmailReport: $SendEmailReport" -Verbose
Write-RjRbLog -Message "EmailTo: $EmailTo" -Verbose
Write-RjRbLog -Message "ReportFileFormat: $ReportFileFormat" -Verbose
Write-RjRbLog -Message "CreateDownloadLink: $CreateDownloadLink" -Verbose
if ($CreateDownloadLink) {
    Write-RjRbLog -Message "ContainerName: $ContainerName" -Verbose
    Write-RjRbLog -Message "ResourceGroupName: $ResourceGroupName" -Verbose
    Write-RjRbLog -Message "StorageAccountName: $StorageAccountName" -Verbose
    Write-RjRbLog -Message "SubscriptionId: $SubscriptionId" -Verbose
    Write-RjRbLog -Message "LinkExpiryDays: $LinkExpiryDays" -Verbose
}

#endregion RJ Log Part

########################################################
#region     Parameter Validation
########################################################

Write-Output ""
Write-Output "Parameter Validation"
Write-Output "---------------------"

# Email delivery needs a recipient
if ($SendEmailReport -and -not $EmailTo) {
    Write-Error "Email delivery is selected but no recipient email address was provided." -ErrorAction Continue
    throw "Missing recipient email address (EmailTo)"
}

# A configured sender address is required before any mail can be sent
if ($SendEmailReport -and -not $EmailFrom) {
    Write-Error "The sender email address is missing. Configure the tenant setting RJReport.EmailSender in the runbook customization (https://docs.realmjoin.com/automation/runbooks/runbook-report-settings)." -ErrorAction Continue
    throw "Missing email sender configuration (RJReport.EmailSender)"
}

# A target storage account is required to create a download link
if ($CreateDownloadLink -and ((-not $ResourceGroupName) -or (-not $StorageAccountName))) {
    Write-Error "A target storage account is required to create a download link. Configure the RJReport.StorageAccount.* tenant settings in the runbook customization (https://docs.realmjoin.com/automation/runbooks/runbook-report-settings) or pass ResourceGroupName and StorageAccountName when starting the runbook." -ErrorAction Continue
    throw "Missing storage account configuration (RJReport.StorageAccount.ResourceGroup / RJReport.StorageAccount.StorageAccountName)"
}

# "Inactive or without owner" needs a usage threshold: at 0 days the usage is not checked at all
if ($OwnerFilter -eq 'Inactive or without owner' -and $Days -lt 1) {
    Write-Error "The owner filter 'Inactive or without owner' needs at least 1 day in 'Days without sign-in'. To list every application without an owner regardless of its usage, choose 'Only apps without owner' with 0 days." -ErrorAction Continue
    throw "Days must be at least 1 for the owner filter 'Inactive or without owner'"
}

# Critical permission and role lists. A tenant setting can hold a comma separated text or a JSON array, which
# arrives as an array or as its JSON text; entries are separated by commas, semicolons or line breaks.
# "none" skips the list; an empty field passes nothing, so the built-in default list applies.
$permissionFilterActive = ($PermissionFilter -eq 'Only apps with critical permissions or roles')
$criticalApiEntries = @()
$criticalRoleEntries = @()
if ($permissionFilterActive) {
    $listInputs = [ordered]@{ Api = $CriticalApiPermissions; Role = $CriticalEntraRoles }
    $listEntries = @{}
    foreach ($listName in @($listInputs.Keys)) {
        $listValue = $listInputs[$listName]
        $listText = ''
        if ($null -ne $listValue -and $listValue -isnot [string] -and $listValue -is [System.Collections.IEnumerable]) {
            # JSON array from a tenant setting, passed as an array
            $listText = (@($listValue | ForEach-Object { [string]$_ }) -join ',')
        }
        elseif ($null -ne $listValue) {
            $listText = ([string]$listValue).Trim()
        }
        $rawEntries = @()
        if ($listText -ieq 'none') {
            $rawEntries = @()
        }
        elseif ($listText.StartsWith('[')) {
            try {
                $rawEntries = @($listText | ConvertFrom-Json -ErrorAction Stop | ForEach-Object { [string]$_ })
            }
            catch {
                $rawEntries = @($listText.Trim('[', ']') -split '[,;\r\n]+' | ForEach-Object { $_.Trim().Trim('"') })
            }
        }
        else {
            $rawEntries = @($listText -split '[,;\r\n]+')
        }
        $seenEntries = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
        $listEntries[$listName] = @($rawEntries | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $seenEntries.Add($_) })
    }
    $criticalApiEntries = @($listEntries['Api'])
    $criticalRoleEntries = @($listEntries['Role'])

    if ($criticalApiEntries.Count -eq 0 -and $criticalRoleEntries.Count -eq 0) {
        Write-Error "'Only apps with critical permissions or roles' is selected, but 'Critical API permissions' and 'Critical Entra ID roles' are both set to none. Enter at least one permission or role." -ErrorAction Continue
        throw "No critical permissions or roles given"
    }
}

# "Only apps without owner" lists own applications without owner whatever their usage: the threshold does not apply
$usageDays = $Days
if ($OwnerFilter -eq 'Only apps without owner') {
    $usageDays = 0
}
$usageText = if ($OwnerFilter -eq 'Only apps without owner') { 'Not checked (Only apps without owner)' } elseif ($Days -gt 0) { "$Days" } else { '0 (usage not checked)' }

Write-Output "Applications to check: $AppOrigin"
Write-Output "Permissions and roles: $PermissionFilter"
Write-Output "Owner filter: $OwnerFilter"
Write-Output "Days without sign-in: $usageText"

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

function ConvertTo-OwnerEntry {
    <#
        .SYNOPSIS
        Turns an owner directory object into a display label and states whether it counts as a responsible owner.

        .DESCRIPTION
        Only enabled users count as owners. Disabled users and applications (service principals) are shown
        with a marker but do not count. Deleted users are no longer returned by Graph as owners.

        .PARAMETER Owner
        The owner object as returned by the owners endpoint.
    #>
    param(
        [object]$Owner
    )

    $ownerType = [string]$Owner.'@odata.type'
    $ownerName = if ($Owner.userPrincipalName) { [string]$Owner.userPrincipalName } elseif ($Owner.displayName) { [string]$Owner.displayName } else { [string]$Owner.id }

    if ($ownerType -eq '#microsoft.graph.user') {
        if ($Owner.accountEnabled -eq $false) {
            return [PSCustomObject]@{ Id = [string]$Owner.id; Label = "$ownerName (disabled)"; Counts = $false }
        }
        return [PSCustomObject]@{ Id = [string]$Owner.id; Label = $ownerName; Counts = $true }
    }
    if ($ownerType -eq '#microsoft.graph.servicePrincipal') {
        return [PSCustomObject]@{ Id = [string]$Owner.id; Label = "$ownerName (app)"; Counts = $false }
    }
    return [PSCustomObject]@{ Id = [string]$Owner.id; Label = $ownerName; Counts = $false }
}

function Invoke-OwnerLookup {
    <#
        .SYNOPSIS
        Reads the owners of many applications with Graph batch requests and adds them to the application entries.

        .DESCRIPTION
        Each lookup holds the application entry and the relative owners URL. A 404 response means the object
        has no owners to read (for example an own app whose registration was deleted); any other error marks
        the owner state of the application as unknown instead of "no owner".

        .PARAMETER Lookups
        Objects with the properties Application (the application entry) and Url (relative Graph URL).
    #>
    param(
        [object[]]$Lookups
    )

    if (@($Lookups).Count -eq 0) {
        return
    }

    $requests = [System.Collections.Generic.List[object]]::new()
    $applicationByRequestId = @{}
    $requestIndex = 0
    foreach ($lookup in $Lookups) {
        $requestIndex++
        $requestId = [string]$requestIndex
        $requests.Add(@{ id = $requestId; method = 'GET'; url = $lookup.Url })
        $applicationByRequestId[$requestId] = $lookup.Application
    }

    $responses = @(Invoke-RjRbGraphBatch -Requests $requests.ToArray() -ProgressLabel 'owner lookups')

    foreach ($response in $responses) {
        $application = $applicationByRequestId[[string]$response.id]
        if (-not $application) {
            continue
        }

        $status = [int]$response.status
        if ($status -eq 404) {
            continue
        }
        if ($status -ne 200) {
            $application.OwnerLookupFailed = $true
            continue
        }

        foreach ($owner in @($response.body.value)) {
            if ($null -eq $owner) {
                continue
            }
            $ownerId = [string]$owner.id
            if (@($application.OwnerEntries | Where-Object { $_.Id -eq $ownerId }).Count -gt 0) {
                continue
            }
            $application.OwnerEntries.Add((ConvertTo-OwnerEntry -Owner $owner))
        }
    }
}

#endregion Function Definitions

########################################################
#region     Connect Part
########################################################

Write-Output ""
Write-Output "Connecting to Microsoft Graph..."
try {
    Connect-MgGraph -Identity -NoWelcome -ErrorAction Stop
}
catch {
    Write-Error "Failed to connect to Microsoft Graph. Ensure the managed identity is configured correctly. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw
}

# The tenant ID tells own applications from third-party ones; the display name goes into the report email
$tenantId = ""
$mgContext = Get-MgContext -ErrorAction SilentlyContinue
if ($mgContext -and $mgContext.TenantId) {
    $tenantId = [string]$mgContext.TenantId
}

$tenantDisplayName = "Unknown Tenant"
try {
    $organizationResponse = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/organization?`$select=id,displayName" -Method GET -ErrorAction Stop
    if ($organizationResponse.value -and @($organizationResponse.value).Count -gt 0) {
        if (-not $tenantId) {
            $tenantId = [string]$organizationResponse.value[0].id
        }
        if ($organizationResponse.value[0].displayName) {
            $tenantDisplayName = [string]$organizationResponse.value[0].displayName
        }
    }
}
catch {
    Write-RjRbLog -Message "Failed to retrieve tenant information: $($_.Exception.Message)" -Verbose
}

if (-not $tenantId) {
    Write-Error "The tenant ID could not be determined, so own and third-party applications cannot be told apart." -ErrorAction Continue
    throw "Tenant ID not available"
}

#endregion Connect Part

########################################################
#region     Data Collection
########################################################

Write-Output ""
Write-Output "Data Collection"
Write-Output "---------------------"
Write-Output "Retrieving applications (this may take a while in large tenants)..."

#region Applications

# Microsoft's own applications are registered in these tenants
$microsoftTenantIds = @(
    'f8cdef31-a31e-4b4a-93e4-5f571e91255a'
    '72f988bf-86f1-41af-91ab-2d7cd011db47'
)

try {
    $allServicePrincipals = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/servicePrincipals?`$select=id,appId,appDisplayName,displayName,appOwnerOrganizationId,servicePrincipalType,servicePrincipalNames&`$top=999")
}
catch {
    Write-Error "Listing the service principals failed. Ensure the managed identity holds Directory.Read.All. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw
}

# Every application has a service principal in this tenant: it holds the granted permissions and the sign-ins.
# Managed identities and social identity providers are no applications in this sense and are skipped.
$applications = [System.Collections.Generic.List[object]]::new()
$originCounts = @{ 'Own' = 0; 'Third-party' = 0; 'Microsoft' = 0 }
foreach ($servicePrincipal in $allServicePrincipals) {
    $servicePrincipalType = [string]$servicePrincipal.servicePrincipalType
    if ($servicePrincipalType -eq 'ManagedIdentity' -or $servicePrincipalType -eq 'SocialIdp') {
        continue
    }

    $ownerOrganizationId = [string]$servicePrincipal.appOwnerOrganizationId
    $origin = 'Third-party'
    if ($servicePrincipal.servicePrincipalNames -contains 'urn:p2p_cert') {
        # Entra ID creates P2P Server (device registration) in every tenant, with another appId each time
        $origin = 'Microsoft'
    }
    elseif ($ownerOrganizationId -and $ownerOrganizationId -eq $tenantId) {
        $origin = 'Own'
    }
    elseif ($ownerOrganizationId -and $microsoftTenantIds -contains $ownerOrganizationId) {
        $origin = 'Microsoft'
    }
    $originCounts[$origin]++

    $inScope = switch ($AppOrigin) {
        'Own apps only' { $origin -eq 'Own' }
        'Own and third-party apps' { $origin -ne 'Microsoft' }
        default { $true }
    }
    if (-not $inScope) {
        continue
    }

    $displayName = [string]$servicePrincipal.appId
    if ($servicePrincipal.appDisplayName) {
        $displayName = [string]$servicePrincipal.appDisplayName
    }
    elseif ($servicePrincipal.displayName) {
        $displayName = [string]$servicePrincipal.displayName
    }

    $applications.Add([PSCustomObject]@{
            ServicePrincipalId     = [string]$servicePrincipal.id
            AppId                  = [string]$servicePrincipal.appId
            AppDisplayName         = $displayName
            Origin                 = $origin
            CriticalApiPermissions = [System.Collections.Generic.List[string]]::new()
            CriticalEntraRoles     = [System.Collections.Generic.List[string]]::new()
            LastSignInUtc          = $null
            UsageState             = 'NotChecked'
            OwnerEntries           = [System.Collections.Generic.List[object]]::new()
            OwnerLookupFailed      = $false
            OwnerStatus            = ''
        })
}

$scopeCount = $applications.Count
Write-Output "Found $($originCounts['Own']) own, $($originCounts['Third-party']) third-party and $($originCounts['Microsoft']) Microsoft application(s); $scopeCount in scope."

#endregion Applications

#region Critical permissions and roles

$unresolvedEntries = [System.Collections.Generic.List[string]]::new()

if ($permissionFilterActive -and $scopeCount -gt 0) {
    $applicationById = @{}
    foreach ($application in $applications) {
        $applicationById[$application.ServicePrincipalId] = $application
    }

    if ($criticalApiEntries.Count -gt 0) {
        Write-Output "Reading the granted API permissions..."

        # "Permission" refers to Microsoft Graph, "API name/Permission" to another API
        $wantedValuesByApi = @{}
        foreach ($entry in $criticalApiEntries) {
            $separatorIndex = $entry.LastIndexOf('/')
            $apiName = 'Microsoft Graph'
            $permissionValue = $entry
            if ($separatorIndex -ge 0) {
                $apiName = $entry.Substring(0, $separatorIndex).Trim()
                $permissionValue = $entry.Substring($separatorIndex + 1).Trim()
            }
            if (-not $apiName -or -not $permissionValue) {
                $unresolvedEntries.Add($entry)
                continue
            }
            if (-not $wantedValuesByApi.ContainsKey($apiName)) {
                $wantedValuesByApi[$apiName] = [System.Collections.Generic.List[string]]::new()
            }
            $wantedValuesByApi[$apiName].Add($permissionValue)
        }

        foreach ($apiName in @($wantedValuesByApi.Keys)) {
            # Microsoft Graph is matched by its well-known app ID, other APIs by display name or app ID
            if ($apiName -eq 'Microsoft Graph') {
                $resourceServicePrincipals = @($allServicePrincipals | Where-Object { [string]$_.appId -eq '00000003-0000-0000-c000-000000000000' })
            }
            else {
                $resourceServicePrincipals = @($allServicePrincipals | Where-Object { [string]$_.displayName -eq $apiName -or [string]$_.appId -eq $apiName })
            }

            $foundValues = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
            foreach ($resourceServicePrincipal in $resourceServicePrincipals) {
                try {
                    $resourceDetails = Invoke-MgGraphRequest -Uri "https://graph.microsoft.com/v1.0/servicePrincipals/$($resourceServicePrincipal.id)?`$select=id,displayName,appRoles" -Method GET -ErrorAction Stop
                }
                catch {
                    Write-Error "Reading the permissions of the API '$apiName' failed. Ensure the managed identity holds Directory.Read.All. Error: $($_.Exception.Message)" -ErrorAction Continue
                    throw
                }

                # App role ID -> permission name as the API spells it
                $permissionById = @{}
                foreach ($permissionValue in $wantedValuesByApi[$apiName]) {
                    $appRole = @($resourceDetails.appRoles | Where-Object { [string]$_.value -eq $permissionValue }) | Select-Object -First 1
                    if ($appRole) {
                        $permissionById[[string]$appRole.id] = [string]$appRole.value
                        [void]$foundValues.Add($permissionValue)
                    }
                }
                if ($permissionById.Count -eq 0) {
                    continue
                }

                try {
                    $assignments = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/servicePrincipals/$($resourceServicePrincipal.id)/appRoleAssignedTo")
                }
                catch {
                    Write-Error "Reading the granted permissions of the API '$apiName' failed. Ensure the managed identity holds Directory.Read.All. Error: $($_.Exception.Message)" -ErrorAction Continue
                    throw
                }

                foreach ($assignment in $assignments) {
                    if ([string]$assignment.principalType -ne 'ServicePrincipal') {
                        continue
                    }
                    $appRoleId = [string]$assignment.appRoleId
                    if (-not $permissionById.ContainsKey($appRoleId)) {
                        continue
                    }
                    $application = $applicationById[[string]$assignment.principalId]
                    if (-not $application) {
                        continue
                    }
                    $permissionLabel = $permissionById[$appRoleId]
                    if ($apiName -ne 'Microsoft Graph') {
                        $permissionLabel = "$($resourceDetails.displayName)/$($permissionById[$appRoleId])"
                    }
                    if (-not $application.CriticalApiPermissions.Contains($permissionLabel)) {
                        $application.CriticalApiPermissions.Add($permissionLabel)
                    }
                }
            }

            foreach ($permissionValue in $wantedValuesByApi[$apiName]) {
                if (-not $foundValues.Contains($permissionValue)) {
                    $unresolvedEntries.Add($(if ($apiName -eq 'Microsoft Graph') { $permissionValue } else { "$apiName/$permissionValue" }))
                }
            }
        }
    }

    if ($criticalRoleEntries.Count -gt 0) {
        Write-Output "Reading the Entra ID role assignments..."

        try {
            $roleDefinitions = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleDefinitions?`$select=id,displayName,templateId")
        }
        catch {
            Write-Error "Reading the Entra ID role definitions failed. Ensure the managed identity holds Directory.Read.All. Error: $($_.Exception.Message)" -ErrorAction Continue
            throw
        }

        foreach ($roleEntry in $criticalRoleEntries) {
            $roleDefinition = @($roleDefinitions | Where-Object { [string]$_.displayName -eq $roleEntry -or [string]$_.id -eq $roleEntry -or [string]$_.templateId -eq $roleEntry }) | Select-Object -First 1
            if (-not $roleDefinition) {
                $unresolvedEntries.Add($roleEntry)
                continue
            }

            # Only assignments for the whole tenant count; roles scoped to one app or administrative unit do not
            $roleFilter = [uri]::EscapeDataString("roleDefinitionId eq '$($roleDefinition.id)'")
            try {
                $roleAssignments = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/v1.0/roleManagement/directory/roleAssignments?`$filter=$($roleFilter)&`$select=principalId,directoryScopeId")
            }
            catch {
                Write-Error "Reading the assignments of the role '$($roleDefinition.displayName)' failed. Ensure the managed identity holds Directory.Read.All. Error: $($_.Exception.Message)" -ErrorAction Continue
                throw
            }

            foreach ($roleAssignment in $roleAssignments) {
                if ([string]$roleAssignment.directoryScopeId -ne '/') {
                    continue
                }
                $application = $applicationById[[string]$roleAssignment.principalId]
                if ($application -and -not $application.CriticalEntraRoles.Contains([string]$roleDefinition.displayName)) {
                    $application.CriticalEntraRoles.Add([string]$roleDefinition.displayName)
                }
            }
        }
    }

    if ($unresolvedEntries.Count -gt 0) {
        $unresolvedMessage = "These permissions or roles were not found in this tenant and are skipped: $($unresolvedEntries -join ', ')"
        Write-RjRbLog -Message "WARNING: $unresolvedMessage"
        Write-Output "WARNING: $unresolvedMessage"
    }

    # Keep only the applications holding at least one critical permission or role
    $applications = [System.Collections.Generic.List[object]]::new([object[]]@($applications | Where-Object { $_.CriticalApiPermissions.Count -gt 0 -or $_.CriticalEntraRoles.Count -gt 0 }))
    Write-Output "$($applications.Count) application(s) hold at least one critical permission or role."
}

#endregion Critical permissions and roles

#region Sign-in activity

# Last sign-in per application from the Microsoft Entra "Service principal sign-in activity" report. It keeps the
# last activity per application (delegated and app-only, as client and as resource) independent of the retention
# of the sign-in logs, so long thresholds are as reliable as short ones.
$usageDataAvailable = $true
$lastSignInByAppId = @{}
if ($applications.Count -gt 0) {
    Write-Output "Reading the sign-in activity of the applications..."
    # 2>$null: a failed read is reported in the catch block below (or tolerated at 0 days), not by the pager
    try {
        $signInActivities = @(Get-GraphPagedResult -Uri "https://graph.microsoft.com/beta/reports/servicePrincipalSignInActivities" 2>$null)
        foreach ($activity in $signInActivities) {
            $activityAppId = [string]$activity.appId
            $lastSignInValue = $activity.lastSignInActivity.lastSignInDateTime
            if ($activityAppId -and $lastSignInValue) {
                $lastSignInByAppId[$activityAppId] = $lastSignInValue
            }
        }
    }
    catch {
        if ($usageDays -gt 0) {
            Write-Error "Reading the service principal sign-in activity report failed. The report needs the AuditLog.Read.All permission and a Microsoft Entra ID P1 or P2 license. Error: $($_.Exception.Message)" -ErrorAction Continue
            throw
        }
        # At 0 days the usage is informational only, so the report goes on without it
        $usageDataAvailable = $false
        $usageMessage = "The sign-in activity report could not be read, so the report shows no usage data. It needs the AuditLog.Read.All permission and a Microsoft Entra ID P1 or P2 license."
        Write-RjRbLog -Message "WARNING: $usageMessage Error: $($_.Exception.Message)"
        Write-Output "WARNING: $usageMessage"
    }
}

$nowUtc = (Get-Date).ToUniversalTime()
$thresholdUtc = $nowUtc.AddDays(-$usageDays)

foreach ($application in $applications) {
    $lastSignInUtc = $null
    if ($application.AppId -and $lastSignInByAppId.ContainsKey($application.AppId)) {
        $rawLastSignIn = $lastSignInByAppId[$application.AppId]
        if ($rawLastSignIn -is [datetime]) {
            $lastSignInUtc = ([datetime]$rawLastSignIn).ToUniversalTime()
        }
        else {
            $parsedLastSignIn = [datetime]::MinValue
            if ([datetime]::TryParse([string]$rawLastSignIn, [cultureinfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::RoundtripKind, [ref]$parsedLastSignIn)) {
                $lastSignInUtc = $parsedLastSignIn.ToUniversalTime()
            }
            else {
                Write-RjRbLog -Message "Unreadable last sign-in date '$($rawLastSignIn)' for application $($application.AppId) - counted as never used" -Verbose
            }
        }
    }

    $application.LastSignInUtc = $lastSignInUtc
    if (-not $usageDataAvailable) {
        $application.UsageState = 'Unknown'
    }
    elseif ($null -eq $lastSignInUtc) {
        $application.UsageState = 'NeverUsed'
    }
    elseif ($lastSignInUtc -le $thresholdUtc) {
        $application.UsageState = 'Inactive'
    }
    else {
        $application.UsageState = 'Active'
    }
}

#endregion Sign-in activity

#region Owners

# Report candidates: the applications the usage filter leaves in the report. "Inactive or without owner" keeps every
# application in scope, because an active own application without owner is listed as well.
if ($OwnerFilter -eq 'Inactive or without owner') {
    $reportCandidates = @($applications)
}
else {
    $reportCandidates = @($applications | Where-Object { $usageDays -eq 0 -or $_.UsageState -eq 'Inactive' -or $_.UsageState -eq 'NeverUsed' })
}

# Owners are only checked for own applications. Third-party and Microsoft applications get no owner in this tenant
# when they are consented, so almost all of them would count as without owner.
$ownApplicationsToCheck = @($reportCandidates | Where-Object { $_.Origin -eq 'Own' })
foreach ($application in $reportCandidates) {
    if ($application.Origin -ne 'Own') {
        $application.OwnerStatus = 'Not checked'
    }
}

if ($ownApplicationsToCheck.Count -gt 0) {
    Write-Output "Reading the owners of $($ownApplicationsToCheck.Count) own application(s)..."
    $ownerQuery = '$select=id,displayName,userPrincipalName,accountEnabled&$top=999'

    try {
        # Step 1: the owners of the app registration
        $firstLookups = foreach ($application in $ownApplicationsToCheck) {
            [PSCustomObject]@{ Application = $application; Url = ("/applications(appId='{0}')/owners?{1}" -f $application.AppId, $ownerQuery) }
        }
        Invoke-OwnerLookup -Lookups @($firstLookups)

        # Step 2: applications without an enabled user as owner of the app registration also count the owners of
        # their enterprise application
        $secondLookups = foreach ($application in $ownApplicationsToCheck) {
            if (@($application.OwnerEntries | Where-Object { $_.Counts }).Count -eq 0) {
                [PSCustomObject]@{ Application = $application; Url = ("/servicePrincipals/{0}/owners?{1}" -f $application.ServicePrincipalId, $ownerQuery) }
            }
        }
        Invoke-OwnerLookup -Lookups @($secondLookups)
    }
    catch {
        Write-Error "Reading the application owners failed. Ensure the managed identity holds Directory.Read.All. Error: $($_.Exception.Message)" -ErrorAction Continue
        throw
    }

    foreach ($application in $ownApplicationsToCheck) {
        if (@($application.OwnerEntries | Where-Object { $_.Counts }).Count -gt 0) {
            $application.OwnerStatus = 'Yes'
        }
        elseif ($application.OwnerLookupFailed) {
            $application.OwnerStatus = 'Unknown'
        }
        else {
            $application.OwnerStatus = 'No'
        }
    }
}

$ownerLookupFailedCount = @($ownApplicationsToCheck | Where-Object { $_.OwnerStatus -eq 'Unknown' }).Count
if ($ownerLookupFailedCount -gt 0) {
    $ownerMessage = "The owners of $ownerLookupFailedCount application(s) could not be read; they are shown with owner 'Unknown' and never count as without owner."
    Write-RjRbLog -Message "WARNING: $ownerMessage"
    Write-Output "WARNING: $ownerMessage"
}

#endregion Owners

#endregion Data Collection

########################################################
#region     Data Processing
########################################################

# Apply the owner filter. The usage filter is already applied to $reportCandidates, except for
# "Inactive or without owner", which keeps an application when either applies.
$reportRows = [System.Collections.Generic.List[object]]::new()
foreach ($application in $reportCandidates) {
    $isInactive = ($application.UsageState -eq 'Inactive' -or $application.UsageState -eq 'NeverUsed')
    $hasNoOwner = ($application.OwnerStatus -eq 'No')
    $keepApplication = switch ($OwnerFilter) {
        'Only apps without owner' { $hasNoOwner }
        'Inactive or without owner' { $isInactive -or $hasNoOwner }
        default { $true }
    }
    if (-not $keepApplication) {
        continue
    }

    $reportRows.Add([PSCustomObject]@{
            AppDisplayName         = $application.AppDisplayName
            AppId                  = $application.AppId
            Origin                 = $application.Origin
            LastSignInUtc          = $(if ($application.LastSignInUtc) { $application.LastSignInUtc.ToString('yyyy-MM-dd HH:mm:ss') } else { '' })
            DaysSinceLastSignIn    = $(if ($application.LastSignInUtc) { [int][Math]::Floor(($nowUtc - $application.LastSignInUtc).TotalDays) } else { $null })
            HasOwner               = $application.OwnerStatus
            Owners                 = (@($application.OwnerEntries | ForEach-Object { $_.Label }) -join '; ')
            CriticalApiPermissions = ($application.CriticalApiPermissions -join '; ')
            CriticalEntraRoles     = ($application.CriticalEntraRoles -join '; ')
            UsageState             = $application.UsageState
        })
}

# One table per finding; every table title is also the worksheet name (Excel limit: 31 characters)
$criticalColumns = @()
if ($permissionFilterActive) {
    $criticalColumns = @('CriticalApiPermissions', 'CriticalEntraRoles')
}

$resultTables = [System.Collections.Generic.List[object]]::new()
if ($usageDays -gt 0) {
    $resultTables.Add(@{
            Title    = 'Inactive applications'
            FileName = 'inactive-applications.csv'
            Rows     = @($reportRows | Where-Object { $_.UsageState -eq 'Inactive' } | Sort-Object -Property DaysSinceLastSignIn -Descending)
            Columns  = @('AppDisplayName', 'AppId', 'Origin', 'LastSignInUtc', 'DaysSinceLastSignIn', 'HasOwner', 'Owners') + $criticalColumns
        })
    $resultTables.Add(@{
            Title    = 'No sign-in recorded'
            FileName = 'never-used-applications.csv'
            Rows     = @($reportRows | Where-Object { $_.UsageState -eq 'NeverUsed' } | Sort-Object -Property AppDisplayName)
            Columns  = @('AppDisplayName', 'AppId', 'Origin', 'HasOwner', 'Owners') + $criticalColumns
        })
    if ($OwnerFilter -eq 'Inactive or without owner') {
        $resultTables.Add(@{
                Title    = 'Active without owner'
                FileName = 'active-applications-without-owner.csv'
                Rows     = @($reportRows | Where-Object { $_.UsageState -eq 'Active' } | Sort-Object -Property AppDisplayName)
                Columns  = @('AppDisplayName', 'AppId', 'Origin', 'LastSignInUtc', 'DaysSinceLastSignIn', 'Owners') + $criticalColumns
            })
    }
}
elseif ($OwnerFilter -eq 'Only apps without owner') {
    $resultTables.Add(@{
            Title    = 'Own apps without owner'
            FileName = 'own-applications-without-owner.csv'
            Rows     = @($reportRows | Sort-Object -Property AppDisplayName)
            Columns  = @('AppDisplayName', 'AppId', 'LastSignInUtc', 'DaysSinceLastSignIn', 'Owners') + $criticalColumns
        })
}
else {
    $resultTables.Add(@{
            Title    = 'Applications'
            FileName = 'applications.csv'
            Rows     = @($reportRows | Sort-Object -Property AppDisplayName)
            Columns  = @('AppDisplayName', 'AppId', 'Origin', 'LastSignInUtc', 'DaysSinceLastSignIn', 'HasOwner', 'Owners') + $criticalColumns
        })
}

$totalFound = $reportRows.Count

Write-Output ""
Write-Output "Summary"
Write-Output "---------------------"
Write-Output "Applications in scope ($($AppOrigin)): $scopeCount"
if ($permissionFilterActive) {
    Write-Output "With critical permissions or roles: $($applications.Count)"
}
foreach ($table in $resultTables) {
    Write-Output "$($table.Title): $(@($table.Rows).Count)"
}

#endregion Data Processing

########################################################
#region     Report File Export
########################################################

$reportFiles = @()
$xlsxPath = $null
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) "InactiveApplications_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
$fileName_Xlsx = "inactive-applications.xlsx"

# Report files are only needed when they are attached to an email and/or uploaded for a download link
if (($SendEmailReport -or $CreateDownloadLink) -and $totalFound -gt 0) {
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    Write-RjRbLog -Message "Created temp directory: $tempDir" -Verbose

    if ($ReportFileFormat -ne 'XLSX only') {
        foreach ($table in $resultTables) {
            if (@($table.Rows).Count -gt 0) {
                $csvPath = Join-Path $tempDir $table.FileName
                $table.Rows | Select-Object -Property $table.Columns | Export-Csv -Path $csvPath -NoTypeInformation -Encoding UTF8
                $reportFiles += $csvPath
                Write-RjRbLog -Message "Exported $(@($table.Rows).Count) row(s) to CSV: $csvPath" -Verbose
            }
        }
    }

    if ($ReportFileFormat -ne 'CSV only') {
        # One worksheet per non-empty table, named like the Output Data table, plus an "Info" cover sheet
        $xlsxPath = Join-Path $tempDir $fileName_Xlsx
        $worksheets = [ordered]@{}
        foreach ($table in $resultTables) {
            if (@($table.Rows).Count -gt 0) {
                $worksheets[$table.Title] = @($table.Rows | Select-Object -Property $table.Columns)
            }
        }
        $workbookCoverSheet = [ordered]@{
            Title                   = 'Inactive Applications'
            Generated               = "$((Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm')) UTC"
            'Runbook Version'       = $Version
            'Applications to check' = $AppOrigin
            'Permissions and roles' = $PermissionFilter
            'Days without sign-in'  = $usageText
            'Owner filter'          = $OwnerFilter
            'Applications listed'   = $totalFound
        }
        Export-RjRbXlsx -Worksheets $worksheets -Path $xlsxPath -CoverSheet $workbookCoverSheet
        $reportFiles += $xlsxPath
        Write-RjRbLog -Message "Exported the applications workbook to: $xlsxPath" -Verbose
    }

    Write-Output ""
    Write-Output "Report file export completed: $($reportFiles.Count) file(s) created."
}
elseif ($totalFound -eq 0) {
    Write-RjRbLog -Message "No applications match the filters - skipping the report file export" -Verbose
}

#endregion Report File Export

########################################################
#region     Upload / Download Link
########################################################

if ($CreateDownloadLink) {
    Write-Output ""
    if ($reportFiles.Count -gt 0) {
        Write-Output "## Uploading the report file(s) to the storage account..."

        # Publish-RjRbFilesToStorageContainer authenticates against Azure (Az.Accounts) and
        # transparently connects the managed identity if no Az context is active.
        try {
            $uploadResults = Publish-RjRbFilesToStorageContainer `
                -FilePaths $reportFiles `
                -ContainerName $ContainerName `
                -ResourceGroupName $ResourceGroupName `
                -StorageAccountName $StorageAccountName `
                -SubscriptionId $SubscriptionId `
                -LinkExpiryDays $LinkExpiryDays `
                -AddBlobNamePrefix $true
        }
        catch {
            Write-Error "Failed to upload the report file(s) to storage account '$StorageAccountName': $($_.Exception.Message). The managed identity needs the 'Reader and Data Access' role on the storage account." -ErrorAction Continue
            throw
        }

        foreach ($uploadResult in $uploadResults) {
            Write-Output ""
            Write-Output "Download link ($($uploadResult.BlobName)) - expires $($uploadResult.EndTime):"
            $uploadResult.SASLink | Out-String | Write-Output
        }
    }
    else {
        Write-Output "No applications match the filters - skipping the upload."
    }
}

#endregion Upload / Download Link

########################################################
#region     Send Email Report
########################################################

$brandingMailParams = @{}

if (-not $SendEmailReport) {
    Write-RjRbLog -Message "Email delivery not selected - email report skipped" -Verbose
}
else {
    Write-Output ""
    Write-Output "## Sending the email report to '$EmailTo'..."

    $filterTable = @"
| Filter | Value |
|--------|-------|
| **Applications to check** | $AppOrigin |
| **Permissions and roles** | $PermissionFilter |
| **Days without sign-in** | $usageText |
| **Owner filter** | $OwnerFilter |
"@
    $countLines = ($resultTables | ForEach-Object { "| **$($_.Title)** | $(@($_.Rows).Count) |" }) -join "`n"

    if ($totalFound -eq 0) {
        $markdownContent = @"
# Inactive Applications Report

## Summary

**No applications match the filters** in your tenant.

$filterTable

---

*This email was automatically generated. Please do not reply to this email.*
"@
        $emailSubject = "Inactive Applications Report - $tenantDisplayName - $(Get-Date -Format 'yyyy-MM-dd')"
    }
    else {
        $markdownContent = @"
# Inactive Applications Report

## Summary

This report lists the applications in your tenant that match the filters below. Usage is taken from the Microsoft Entra service principal sign-in activity report.

| Result | Count |
|--------|-------|
$countLines

$filterTable

## Data Files

The report files are attached to this email: one CSV file per result list and/or an Excel workbook with one worksheet per list.

---

*This email was automatically generated. Please do not reply to this email.*
"@
        $emailSubject = "Inactive Applications Report - $tenantDisplayName - $(Get-Date -Format 'yyyy-MM-dd')"
    }

    # Resolve optional tenant email branding once per run (never fails the send)
    $brandingMailParams = Get-RjRbBrandingMailParams -HeaderImageUrl $BrandingHeaderImageUrl -FooterImageUrl $BrandingFooterImageUrl -FooterLink $BrandingFooterLink -AccentColor $BrandingAccentColor -TextColor $BrandingTextColor

    # Send email (attachment size guarded; "CSV & XLSX" falls back to the workbook alone when the CSVs are too large)
    try {
        # -UseNativeGraphRequest reuses the native Connect-MgGraph context established above
        $emailParams = @{
            EmailFrom             = $EmailFrom
            EmailTo               = $EmailTo
            Subject               = $emailSubject
            MarkdownContent       = $markdownContent
            TenantDisplayName     = $tenantDisplayName
            ReportVersion         = $Version
            UseNativeGraphRequest = $true
        }
        if ($reportFiles.Count -gt 0) {
            $markdownFallback = @"
# Inactive Applications Report

## Summary

| Result | Count |
|--------|-------|
$countLines

$filterTable

## Data Files

- **$($fileName_Xlsx)**: Formatted Excel workbook with one worksheet per result list

> **Note:** The CSV files were not attached because they exceed the email attachment size limit. The Excel workbook contains the complete data. Enable the download link option to obtain the raw CSV files.

---

*This email was automatically generated. Please do not reply to this email.*
"@

            if ($ReportFileFormat -eq 'CSV & XLSX' -and $xlsxPath -and (Test-Path -Path $xlsxPath)) {
                Send-RjRbReportEmail @emailParams @brandingMailParams -Attachments $reportFiles -FallbackAttachments @($xlsxPath) -FallbackMarkdownContent $markdownFallback
            }
            else {
                Send-RjRbReportEmail @emailParams @brandingMailParams -Attachments $reportFiles
            }
        }
        else {
            Send-RjRbReportEmail @emailParams @brandingMailParams
        }
        Write-RjRbLog -Message "Email report sent to: $EmailTo" -Verbose
        Write-Output "Email report sent to '$EmailTo'."
    }
    catch {
        Write-Error "Failed to send the email report: $($_.Exception.Message)" -ErrorAction Continue
        throw
    }
}

#endregion Send Email Report

########################################################
#region     Structured Output (Output Data)
########################################################

# Emitted last so the tables are not interleaved with the progress output. Every table has its own
# RjTableTitle marker and its own column set; a marker is only written when rows follow it.
Write-Output ""

$summaryRows = [System.Collections.Generic.List[object]]::new()
$summaryRows.Add([PSCustomObject]@{ Metric = "Applications to check"; Value = $AppOrigin })
$summaryRows.Add([PSCustomObject]@{ Metric = "Applications in scope"; Value = "$scopeCount" })
$summaryRows.Add([PSCustomObject]@{ Metric = "Permissions and roles"; Value = $PermissionFilter })
if ($permissionFilterActive) {
    $summaryRows.Add([PSCustomObject]@{ Metric = "Critical API permissions checked"; Value = ($criticalApiEntries -join ', ') })
    $summaryRows.Add([PSCustomObject]@{ Metric = "Critical Entra ID roles checked"; Value = ($criticalRoleEntries -join ', ') })
    if ($unresolvedEntries.Count -gt 0) {
        $summaryRows.Add([PSCustomObject]@{ Metric = "Not found in this tenant"; Value = ($unresolvedEntries -join ', ') })
    }
    $summaryRows.Add([PSCustomObject]@{ Metric = "With critical permissions or roles"; Value = "$($applications.Count)" })
}
$summaryRows.Add([PSCustomObject]@{ Metric = "Days without sign-in"; Value = $usageText })
if (-not $usageDataAvailable) {
    $summaryRows.Add([PSCustomObject]@{ Metric = "Usage data"; Value = "Not available (Microsoft Entra ID P1 or P2 needed)" })
}
$summaryRows.Add([PSCustomObject]@{ Metric = "Owner filter"; Value = $OwnerFilter })
if ($ownerLookupFailedCount -gt 0) {
    $summaryRows.Add([PSCustomObject]@{ Metric = "Owner lookups failed"; Value = "$ownerLookupFailedCount" })
}
foreach ($table in $resultTables) {
    $summaryRows.Add([PSCustomObject]@{ Metric = $table.Title; Value = "$(@($table.Rows).Count)" })
}
Write-Output ([PSCustomObject]@{ RjTableTitle = "Summary" })
Write-Output $summaryRows.ToArray()

foreach ($table in $resultTables) {
    $total = @($table.Rows).Count
    if ($total -gt 0) {
        Write-Output "$total application(s): $($table.Title)"
        Write-Output ([PSCustomObject]@{ RjTableTitle = $table.Title })
        Write-Output @($table.Rows | Select-Object -Property $table.Columns)
    }
    else {
        Write-Output "No applications: $($table.Title)."
    }
}

#endregion Structured Output (Output Data)

########################################################
#region     Cleanup
########################################################

# Remove the downloaded branding images, if any were used.
foreach ($brandingKey in @('HeaderImage', 'FooterImage')) {
    if ($brandingMailParams -and $brandingMailParams.ContainsKey($brandingKey) -and (Test-Path -LiteralPath $brandingMailParams[$brandingKey])) {
        Remove-Item -LiteralPath $brandingMailParams[$brandingKey] -Force -ErrorAction SilentlyContinue
    }
}

# Remove the temporary report files (email and download link)
if ($tempDir -and (Test-Path -Path $tempDir)) {
    Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    Write-RjRbLog -Message "Removed temporary export directory: $tempDir" -Verbose
}

if (Get-MgContext -ErrorAction SilentlyContinue) {
    Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
}

Write-Output ""
Write-Output "Done!"

#endregion Cleanup
