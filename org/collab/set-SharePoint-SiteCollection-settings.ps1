<#
    .SYNOPSIS
    Change settings of a SharePoint site collection

    .DESCRIPTION
    Changes one or more settings of a SharePoint site collection or OneDrive, given by its URL, with Set-PnPTenantSite. Only the settings that are filled in are changed; all other settings keep their current value. The current and the new value of every changed setting are shown in the output.

    .PARAMETER SiteUrl
    Full URL of the site collection or OneDrive, e.g. https://contoso.sharepoint.com/sites/project.

    .PARAMETER AllowFileArchive
    Enables or disables file-level archiving for the site. This setting only takes effect if the tenant-level setting AllowFileArchive is enabled. Leave on "Keep current value" to not change it.

    .PARAMETER AnonymousLinkExpirationInDays
    Specifies all anonymous/anyone links that have been created (or will be created) will expire after the set number of days. Only applies if OverrideTenantAnonymousLinkExpirationPolicy is set to true, which the runbook does automatically. To remove the expiration requirement, set the value to zero (0). Leave at -1 to not change it.

    .PARAMETER ClearGroupId
    This parameter allows you to remove the assigned Microsoft 365 group ID on a site, when the group is permanently deleted.

    .PARAMETER DisableCompanyWideSharingLinks
    Determines whether company-wide sharing links are disabled in collection. Leave on "Keep current value" to not change it.

    .PARAMETER DisableFlows
    Determines whether flows are disabled in the site collection. Leave on "Keep current value" to not change it.

    .PARAMETER ExternalUserExpirationInDays
    Specifies number of days the external users remain active on the site. Only applies if OverrideTenantExternalUserExpirationPolicy is set to true, which the runbook does automatically. Leave at -1 to not change it.

    .PARAMETER IsAuthoritative
    Marks the site collection as authoritative or not authoritative. Leave on "Keep current value" to not change it.

    .PARAMETER LockState
    Sets the lockState of a site. Possible values: Unlock, NoAccess, ReadOnly. Leave on "Keep current value" to not change it.

    .PARAMETER MediaTranscription
    When the feature is enabled, videos can have transcripts generated on demand or generated automatically in certain scenarios. This is the default because the policy is default on. If a video owner decides they don't want the transcript, they can always hide or delete it from that video. Leave on "Keep current value" to not change it.

    .PARAMETER Owners
    Specifies owner(s) to add as site collection administrators. They will be added as additional site collection administrators. Existing administrators will stay. Can be both users and groups. Separate multiple owners by commas. Leave empty to not add owners.

    .PARAMETER PrimarySiteCollectionAdmin
    Specifies the user to set as the primary site collection administrator. This will replace the current primary site collection administrator. To add additional site collection administrators, use the Owners parameter. Leave empty to not change it.

    .PARAMETER RemoveLabel
    Remove the assigned sensitivity label of a site. Cannot be combined with SensitivityLabel.

    .PARAMETER RequestFilesLinkEnabled
    Enables or disables the Request Files link on the site. Leave on "Keep current value" to not change it.

    .PARAMETER RestrictContentOrgWideSearch
    To restrict content from being searchable organization-wide and Copilot. Leave on "Keep current value" to not change it.

    .PARAMETER RestrictedContentDiscoveryForCopilotAndAgents
    Restricts content discovery for Copilot and agents on the site collection. Leave on "Keep current value" to not change it.

    .PARAMETER SensitivityLabel
    Set the sensitivity label. Use the ID (GUID) of the label. Leave empty to not change it. Cannot be combined with RemoveLabel.

    .PARAMETER SharingCapability
    Specifies what the sharing capabilities are for the site. Possible values: Disabled, ExternalUserSharingOnly, ExternalUserAndGuestSharing, ExistingExternalUserSharingOnly. Leave on "Keep current value" to not change it.

    .PARAMETER ShowPeoplePickerSuggestionsForGuestUsers
    To enable the option to search for existing guest users at Site Collection Level, set this parameter to true. Leave on "Keep current value" to not change it.

    .PARAMETER StorageQuota
    Specifies the storage quota for this site collection in megabytes. This value must not exceed the company's available quota. Leave at -1 to not change it. Cannot be combined with StorageQuotaReset.

    .PARAMETER StorageQuotaReset
    Resets the OneDrive for Business storage quota to the tenant's new default storage space. Cannot be combined with StorageQuota or StorageQuotaWarningLevel.

    .PARAMETER StorageQuotaWarningLevel
    Specifies the warning level for the storage quota in megabytes. This value must not exceed the values set for the StorageQuota parameter. Leave at -1 to not change it.

    .PARAMETER Title
    Specifies the title of the site. Leave empty to not change it.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "SiteUrl": {
                "DisplayName": "Site URL"
            },
            "AllowFileArchive": {
                "DisplayName": "Allow file archive",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Enabled": "True",
                    "Disabled": "False"
                }
            },
            "AnonymousLinkExpirationInDays": {
                "DisplayName": "Anonymous link expiration in days (-1 = keep, 0 = no expiration)"
            },
            "ClearGroupId": {
                "DisplayName": "Clear Microsoft 365 group ID?",
                "SelectSimple": {
                    "No": false,
                    "Yes - remove the ID of a permanently deleted group": true
                }
            },
            "DisableCompanyWideSharingLinks": {
                "DisplayName": "Company-wide sharing links",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Disabled": "Disabled",
                    "Not disabled": "NotDisabled"
                }
            },
            "DisableFlows": {
                "DisplayName": "Flows",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Disabled": "Disabled",
                    "Not disabled": "NotDisabled"
                }
            },
            "ExternalUserExpirationInDays": {
                "DisplayName": "External user expiration in days (-1 = keep)"
            },
            "IsAuthoritative": {
                "DisplayName": "Authoritative site",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Authoritative": "True",
                    "Not authoritative": "False"
                }
            },
            "LockState": {
                "DisplayName": "Lock state",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Unlock": "Unlock",
                    "Read-only": "ReadOnly",
                    "No access": "NoAccess"
                }
            },
            "MediaTranscription": {
                "DisplayName": "Media transcription",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Enabled": "Enabled",
                    "Disabled": "Disabled"
                }
            },
            "Owners": {
                "DisplayName": "Additional site collection admins (comma-separated)"
            },
            "PrimarySiteCollectionAdmin": {
                "DisplayName": "Primary site collection admin"
            },
            "RemoveLabel": {
                "DisplayName": "Remove sensitivity label?",
                "SelectSimple": {
                    "No": false,
                    "Yes - remove the assigned sensitivity label": true
                }
            },
            "RequestFilesLinkEnabled": {
                "DisplayName": "Request files link",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Enabled": "True",
                    "Disabled": "False"
                }
            },
            "RestrictContentOrgWideSearch": {
                "DisplayName": "Restrict content from org-wide search and Copilot",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Restricted": "True",
                    "Not restricted": "False"
                }
            },
            "RestrictedContentDiscoveryForCopilotAndAgents": {
                "DisplayName": "Restricted content discovery for Copilot and agents",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Restricted": "True",
                    "Not restricted": "False"
                }
            },
            "SensitivityLabel": {
                "DisplayName": "Sensitivity label ID"
            },
            "SharingCapability": {
                "DisplayName": "External sharing",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Anyone (ExternalUserAndGuestSharing)": "ExternalUserAndGuestSharing",
                    "New and existing guests (ExternalUserSharingOnly)": "ExternalUserSharingOnly",
                    "Existing guests only (ExistingExternalUserSharingOnly)": "ExistingExternalUserSharingOnly",
                    "Only people in your organization (Disabled)": "Disabled"
                }
            },
            "ShowPeoplePickerSuggestionsForGuestUsers": {
                "DisplayName": "People picker suggestions for guest users",
                "SelectSimple": {
                    "Keep current value": "Keep",
                    "Enabled": "True",
                    "Disabled": "False"
                }
            },
            "StorageQuota": {
                "DisplayName": "Storage quota in MB (-1 = keep)"
            },
            "StorageQuotaReset": {
                "DisplayName": "Reset OneDrive storage quota to tenant default?",
                "SelectSimple": {
                    "No": false,
                    "Yes - reset to the tenant default": true
                }
            },
            "StorageQuotaWarningLevel": {
                "DisplayName": "Storage quota warning level in MB (-1 = keep)"
            },
            "Title": {
                "DisplayName": "Title"
            },
            "CallerName": {
                "Hide": true
            }
        }
    }
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "PnP.PowerShell"; ModuleVersion = "3.4.1" }

param(
    [Parameter(Mandatory = $true)]
    [string]$SiteUrl,

    [ValidateSet("Keep", "True", "False")]
    [string]$AllowFileArchive = "Keep",

    [ValidateRange(-1, 730)]
    [int]$AnonymousLinkExpirationInDays = -1,

    [bool]$ClearGroupId = $false,

    [ValidateSet("Keep", "Disabled", "NotDisabled")]
    [string]$DisableCompanyWideSharingLinks = "Keep",

    [ValidateSet("Keep", "Disabled", "NotDisabled")]
    [string]$DisableFlows = "Keep",

    [ValidateRange(-1, 730)]
    [int]$ExternalUserExpirationInDays = -1,

    [ValidateSet("Keep", "True", "False")]
    [string]$IsAuthoritative = "Keep",

    [ValidateSet("Keep", "Unlock", "ReadOnly", "NoAccess")]
    [string]$LockState = "Keep",

    [ValidateSet("Keep", "Enabled", "Disabled")]
    [string]$MediaTranscription = "Keep",

    [string]$Owners = "",

    [ValidateScript({ Use-RjRbInterface -Type Graph -Entity User -Attribute userPrincipalName })]
    [string]$PrimarySiteCollectionAdmin = "",

    [bool]$RemoveLabel = $false,

    [ValidateSet("Keep", "True", "False")]
    [string]$RequestFilesLinkEnabled = "Keep",

    [ValidateSet("Keep", "True", "False")]
    [string]$RestrictContentOrgWideSearch = "Keep",

    [ValidateSet("Keep", "True", "False")]
    [string]$RestrictedContentDiscoveryForCopilotAndAgents = "Keep",

    [string]$SensitivityLabel = "",

    [ValidateSet("Keep", "Disabled", "ExternalUserSharingOnly", "ExternalUserAndGuestSharing", "ExistingExternalUserSharingOnly")]
    [string]$SharingCapability = "Keep",

    [ValidateSet("Keep", "True", "False")]
    [string]$ShowPeoplePickerSuggestionsForGuestUsers = "Keep",

    [ValidateRange(-1, 26214400)]
    [long]$StorageQuota = -1,

    [bool]$StorageQuotaReset = $false,

    [ValidateRange(-1, 26214400)]
    [long]$StorageQuotaWarningLevel = -1,

    [string]$Title = "",

    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string]$CallerName
)

########################################################
#region     Function Definitions
########################################################

# Returns the first property of the site object that exists, so the output works even if a
# PnP version names a property differently or does not return it at all.
function Get-SiteSettingValue {
    param(
        [Parameter(Mandatory = $true)]
        $Site,
        [Parameter(Mandatory = $true)]
        [string[]]$PropertyNames
    )
    foreach ($name in $PropertyNames) {
        $property = $Site.PSObject.Properties[$name]
        if ($property) {
            if ($null -eq $property.Value -or [string]$property.Value -eq "") { return "(empty)" }
            return [string]$property.Value
        }
    }
    return "(not readable)"
}

#endregion

########################################################
#region     RJ Log Part
########################################################

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.0"
Write-RjRbLog -Message "Version: $Version" -Verbose

Write-RjRbLog -Message "SiteUrl: $SiteUrl" -Verbose
Write-RjRbLog -Message "AllowFileArchive: $AllowFileArchive" -Verbose
Write-RjRbLog -Message "AnonymousLinkExpirationInDays: $AnonymousLinkExpirationInDays" -Verbose
Write-RjRbLog -Message "ClearGroupId: $ClearGroupId" -Verbose
Write-RjRbLog -Message "DisableCompanyWideSharingLinks: $DisableCompanyWideSharingLinks" -Verbose
Write-RjRbLog -Message "DisableFlows: $DisableFlows" -Verbose
Write-RjRbLog -Message "ExternalUserExpirationInDays: $ExternalUserExpirationInDays" -Verbose
Write-RjRbLog -Message "IsAuthoritative: $IsAuthoritative" -Verbose
Write-RjRbLog -Message "LockState: $LockState" -Verbose
Write-RjRbLog -Message "MediaTranscription: $MediaTranscription" -Verbose
Write-RjRbLog -Message "Owners: $Owners" -Verbose
Write-RjRbLog -Message "PrimarySiteCollectionAdmin: $PrimarySiteCollectionAdmin" -Verbose
Write-RjRbLog -Message "RemoveLabel: $RemoveLabel" -Verbose
Write-RjRbLog -Message "RequestFilesLinkEnabled: $RequestFilesLinkEnabled" -Verbose
Write-RjRbLog -Message "RestrictContentOrgWideSearch: $RestrictContentOrgWideSearch" -Verbose
Write-RjRbLog -Message "RestrictedContentDiscoveryForCopilotAndAgents: $RestrictedContentDiscoveryForCopilotAndAgents" -Verbose
Write-RjRbLog -Message "SensitivityLabel: $SensitivityLabel" -Verbose
Write-RjRbLog -Message "SharingCapability: $SharingCapability" -Verbose
Write-RjRbLog -Message "ShowPeoplePickerSuggestionsForGuestUsers: $ShowPeoplePickerSuggestionsForGuestUsers" -Verbose
Write-RjRbLog -Message "StorageQuota: $StorageQuota" -Verbose
Write-RjRbLog -Message "StorageQuotaReset: $StorageQuotaReset" -Verbose
Write-RjRbLog -Message "StorageQuotaWarningLevel: $StorageQuotaWarningLevel" -Verbose
Write-RjRbLog -Message "Title: $Title" -Verbose

#endregion

########################################################
#region     Parameter Validation
########################################################

$SiteUrl = $SiteUrl.Trim().TrimEnd('/')
if ($SiteUrl -notmatch '^https://[a-zA-Z0-9-]+(-my)?\.sharepoint\.com(/.*)?$') {
    Write-Error "'$SiteUrl' is not a valid SharePoint URL. Expected the full URL of a site collection, e.g. https://contoso.sharepoint.com/sites/project." -ErrorAction Continue
    throw "Invalid SiteUrl"
}
if ($SiteUrl -match '-admin\.sharepoint\.com') {
    Write-Error "'$SiteUrl' is the SharePoint admin center. Provide the URL of the site collection that should be changed." -ErrorAction Continue
    throw "Invalid SiteUrl"
}

$Owners = $Owners.Trim()
$PrimarySiteCollectionAdmin = $PrimarySiteCollectionAdmin.Trim()
$SensitivityLabel = $SensitivityLabel.Trim()
$Title = $Title.Trim()

$ownerList = @($Owners -split '[,;]' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })

if ($SensitivityLabel -ne "" -and $RemoveLabel) {
    Write-Error "SensitivityLabel and RemoveLabel cannot be combined. Either set a label or remove the assigned label." -ErrorAction Continue
    throw "Conflicting parameters: SensitivityLabel and RemoveLabel"
}

if ($SensitivityLabel -ne "") {
    $labelGuid = [guid]::Empty
    if (-not [guid]::TryParse($SensitivityLabel, [ref]$labelGuid)) {
        Write-Error "SensitivityLabel '$SensitivityLabel' is not a valid label ID. Provide the ID (GUID) of the sensitivity label." -ErrorAction Continue
        throw "Invalid SensitivityLabel"
    }
}

if ($StorageQuotaReset -and ($StorageQuota -ge 0 -or $StorageQuotaWarningLevel -ge 0)) {
    Write-Error "StorageQuotaReset cannot be combined with StorageQuota or StorageQuotaWarningLevel. Either reset the quota to the tenant default or set explicit values." -ErrorAction Continue
    throw "Conflicting parameters: StorageQuotaReset and StorageQuota/StorageQuotaWarningLevel"
}

if ($StorageQuota -ge 0 -and $StorageQuotaWarningLevel -ge 0 -and $StorageQuotaWarningLevel -gt $StorageQuota) {
    Write-Error "StorageQuotaWarningLevel ($StorageQuotaWarningLevel MB) must not exceed StorageQuota ($StorageQuota MB)." -ErrorAction Continue
    throw "StorageQuotaWarningLevel exceeds StorageQuota"
}

# Collect the parameters for the "Set Properties" parameter set of Set-PnPTenantSite.
# LockState belongs to its own parameter set and is applied in a separate call.
$propertyParams = [ordered]@{}

if ($AllowFileArchive -ne "Keep") { $propertyParams["AllowFileArchive"] = [bool]::Parse($AllowFileArchive) }
if ($AnonymousLinkExpirationInDays -ge 0) {
    # The site value only applies when the tenant policy is overridden.
    $propertyParams["OverrideTenantAnonymousLinkExpirationPolicy"] = $true
    $propertyParams["AnonymousLinkExpirationInDays"] = $AnonymousLinkExpirationInDays
}
if ($ClearGroupId) { $propertyParams["ClearGroupId"] = $true }
if ($DisableCompanyWideSharingLinks -ne "Keep") { $propertyParams["DisableCompanyWideSharingLinks"] = $DisableCompanyWideSharingLinks }
if ($DisableFlows -ne "Keep") { $propertyParams["DisableFlows"] = $DisableFlows }
if ($ExternalUserExpirationInDays -ge 0) {
    # The site value only applies when the tenant policy is overridden.
    $propertyParams["OverrideTenantExternalUserExpirationPolicy"] = $true
    $propertyParams["ExternalUserExpirationInDays"] = $ExternalUserExpirationInDays
}
if ($IsAuthoritative -ne "Keep") { $propertyParams["IsAuthoritative"] = [bool]::Parse($IsAuthoritative) }
if ($MediaTranscription -ne "Keep") { $propertyParams["MediaTranscription"] = $MediaTranscription }
if ($ownerList.Count -gt 0) { $propertyParams["Owners"] = [System.Collections.Generic.List[string]]$ownerList }
if ($PrimarySiteCollectionAdmin -ne "") { $propertyParams["PrimarySiteCollectionAdmin"] = $PrimarySiteCollectionAdmin }
if ($RemoveLabel) { $propertyParams["RemoveLabel"] = $true }
if ($RequestFilesLinkEnabled -ne "Keep") { $propertyParams["RequestFilesLinkEnabled"] = [bool]::Parse($RequestFilesLinkEnabled) }
if ($RestrictContentOrgWideSearch -ne "Keep") { $propertyParams["RestrictContentOrgWideSearch"] = [bool]::Parse($RestrictContentOrgWideSearch) }
if ($RestrictedContentDiscoveryForCopilotAndAgents -ne "Keep") { $propertyParams["RestrictedContentDiscoveryForCopilotAndAgents"] = [bool]::Parse($RestrictedContentDiscoveryForCopilotAndAgents) }
if ($SensitivityLabel -ne "") { $propertyParams["SensitivityLabel"] = $SensitivityLabel }
if ($SharingCapability -ne "Keep") { $propertyParams["SharingCapability"] = $SharingCapability }
if ($ShowPeoplePickerSuggestionsForGuestUsers -ne "Keep") { $propertyParams["ShowPeoplePickerSuggestionsForGuestUsers"] = [bool]::Parse($ShowPeoplePickerSuggestionsForGuestUsers) }
if ($StorageQuota -ge 0) { $propertyParams["StorageQuota"] = $StorageQuota }
if ($StorageQuotaReset) { $propertyParams["StorageQuotaReset"] = $true }
if ($StorageQuotaWarningLevel -ge 0) { $propertyParams["StorageQuotaWarningLevel"] = $StorageQuotaWarningLevel }
if ($Title -ne "") { $propertyParams["Title"] = $Title }

if ($propertyParams.Count -eq 0 -and $LockState -eq "Keep") {
    Write-Error "No setting was selected. Fill in at least one setting that should be changed on '$SiteUrl'." -ErrorAction Continue
    throw "No setting selected"
}

# Newer parameters (e.g. IsAuthoritative, RestrictedContentDiscoveryForCopilotAndAgents) are missing
# in older PnP.PowerShell versions. Fail early with a clear message instead of a parameter binding error.
$setCommand = Get-Command -Name Set-PnPTenantSite -Module PnP.PowerShell -ErrorAction Stop
$unsupportedParams = @($propertyParams.Keys | Where-Object { -not $setCommand.Parameters.ContainsKey($_) })
if ($unsupportedParams.Count -gt 0) {
    Write-Error "The installed PnP.PowerShell version ($($setCommand.Version)) does not support: $($unsupportedParams -join ', '). Update the PnP.PowerShell module in the Automation Account." -ErrorAction Continue
    throw "Unsupported Set-PnPTenantSite parameters"
}

#endregion

########################################################
#region     Connect Part
########################################################

Write-Output ""
Write-Output "Connect to SharePoint Online"
Write-Output "---------------------"

# The admin center URL is derived from the site URL itself, so no Graph call is needed.
$tenantHost = ([uri]$SiteUrl).Host -replace '-my\.sharepoint\.com$', '.sharepoint.com'
$sharePointAdminUrl = "https://" + $tenantHost.Replace(".sharepoint.com", "-admin.sharepoint.com")
Write-RjRbLog -Message "SharePointAdminUrl: $sharePointAdminUrl" -Verbose

try {
    $VerbosePreference = "SilentlyContinue"
    Connect-PnPOnline -Url $sharePointAdminUrl -ManagedIdentity -ErrorAction Stop
    $VerbosePreference = "Continue"
    Write-Output "Connected to $sharePointAdminUrl"
}
catch {
    $VerbosePreference = "Continue"
    Write-Error "Failed to connect to the SharePoint admin center '$sharePointAdminUrl'. The managed identity needs the 'Sites.FullControl.All' application permission on the Office 365 SharePoint Online API (AppId 00000003-0000-0ff1-ce00-000000000000). Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "Could not connect to SharePoint Online"
}

#endregion

########################################################
#region     StatusQuo & Preflight-Check Part
########################################################

Write-Output ""
Write-Output "Get StatusQuo"
Write-Output "---------------------"

try {
    $siteBefore = Get-PnPTenantSite -Identity $SiteUrl -Detailed -ErrorAction Stop
}
catch {
    Write-Error "Site collection '$SiteUrl' was not found or cannot be read. Check the URL - it must point to the root of a site collection or OneDrive, not to a subsite or library. Error: $($_.Exception.Message)" -ErrorAction Continue
    throw "Site collection not found"
}

if (-not $siteBefore) {
    Write-Error "Site collection '$SiteUrl' was not found." -ErrorAction Continue
    throw "Site collection not found"
}

Write-Output "Site: $($siteBefore.Url)"
Write-Output "Title: $($siteBefore.Title)"
Write-Output "Template: $($siteBefore.Template)"
Write-Output "Lock state: $($siteBefore.LockState)"

# Property names on the object returned by Get-PnPTenantSite, used to show the value before and after.
$readBackProperties = @{
    AllowFileArchive                              = @("AllowFileArchive")
    AnonymousLinkExpirationInDays                 = @("AnonymousLinkExpirationInDays")
    ClearGroupId                                  = @("GroupId")
    DisableCompanyWideSharingLinks                = @("DisableCompanyWideSharingLinks")
    DisableFlows                                  = @("DisableFlows")
    ExternalUserExpirationInDays                  = @("ExternalUserExpirationInDays")
    IsAuthoritative                               = @("IsAuthoritative")
    LockState                                     = @("LockState")
    MediaTranscription                            = @("MediaTranscription")
    OverrideTenantAnonymousLinkExpirationPolicy   = @("OverrideTenantAnonymousLinkExpirationPolicy")
    OverrideTenantExternalUserExpirationPolicy    = @("OverrideTenantExternalUserExpirationPolicy")
    Owners                                        = @()
    PrimarySiteCollectionAdmin                    = @("OwnerLoginName", "OwnerEmail", "Owner")
    RemoveLabel                                   = @("SensitivityLabel")
    RequestFilesLinkEnabled                       = @("RequestFilesLinkEnabled")
    RestrictContentOrgWideSearch                  = @("RestrictContentOrgWideSearch")
    RestrictedContentDiscoveryForCopilotAndAgents = @("RestrictedContentDiscoveryForCopilotAndAgents", "RestrictedContentDiscoveryforCopilotAndAgents")
    SensitivityLabel                              = @("SensitivityLabel")
    SharingCapability                             = @("SharingCapability")
    ShowPeoplePickerSuggestionsForGuestUsers      = @("ShowPeoplePickerSuggestionsForGuestUsers")
    StorageQuota                                  = @("StorageQuota")
    StorageQuotaReset                             = @("StorageQuota")
    StorageQuotaWarningLevel                      = @("StorageQuotaWarningLevel")
    Title                                         = @("Title")
}

$changedSettings = @($propertyParams.Keys)
if ($LockState -ne "Keep") { $changedSettings += "LockState" }
$changedSettings = @($changedSettings | Sort-Object)

$valuesBefore = @{}
foreach ($setting in $changedSettings) {
    $names = $readBackProperties[$setting]
    $valuesBefore[$setting] = if ($names -and $names.Count -gt 0) { Get-SiteSettingValue -Site $siteBefore -PropertyNames $names } else { "-" }
}

#endregion

########################################################
#region     Main Part
########################################################

Write-Output ""
Write-Output "Change site collection settings"
Write-Output "---------------------"

$failed = $false

# A locked site rejects property changes. When unlocking, unlock first; otherwise change the
# properties first and lock afterwards.
$applyLockFirst = ($LockState -eq "Unlock")

$setLockState = {
    try {
        Write-Output "Setting lock state to '$LockState' ..."
        Set-PnPTenantSite -Identity $SiteUrl -LockState $LockState -Wait -ErrorAction Stop
        Write-Output "Lock state set to '$LockState'."
    }
    catch {
        $script:failed = $true
        Write-Error "Failed to set the lock state of '$SiteUrl' to '$LockState'. Error: $($_.Exception.Message)" -ErrorAction Continue
    }
}

if ($LockState -ne "Keep" -and $applyLockFirst) {
    . $setLockState
}

if ($propertyParams.Count -gt 0) {
    if (-not $applyLockFirst -and [string]$siteBefore.LockState -in @("ReadOnly", "NoAccess")) {
        Write-Output "Note: the site is currently locked ($($siteBefore.LockState)). Property changes may be rejected; select 'Unlock' as lock state to unlock the site first."
    }
    try {
        Write-Output "Setting $($propertyParams.Count) propert$(if ($propertyParams.Count -eq 1) { 'y' } else { 'ies' }): $($propertyParams.Keys -join ', ') ..."
        Set-PnPTenantSite -Identity $SiteUrl @propertyParams -Wait -ErrorAction Stop
        Write-Output "Properties set."
    }
    catch {
        $failed = $true
        Write-Error "Failed to change the settings of '$SiteUrl'. Error: $($_.Exception.Message)" -ErrorAction Continue
    }
}

if ($LockState -ne "Keep" -and -not $applyLockFirst) {
    . $setLockState
}

#endregion

########################################################
#region     Report Part
########################################################

Write-Output ""
Write-Output "Result"
Write-Output "---------------------"

$siteAfter = $null
try {
    $siteAfter = Get-PnPTenantSite -Identity $SiteUrl -Detailed -ErrorAction Stop
}
catch {
    Write-Output "The site could not be read again after the change, so the new values cannot be shown. Error: $($_.Exception.Message)"
}

$result = foreach ($setting in $changedSettings) {
    $requested = if ($setting -eq "LockState") { $LockState } else { $propertyParams[$setting] }
    if ($requested -is [System.Collections.IEnumerable] -and $requested -isnot [string]) { $requested = ($requested -join ", ") }

    $names = $readBackProperties[$setting]
    $after = if (-not $siteAfter) { "(not readable)" }
    elseif ($names -and $names.Count -gt 0) { Get-SiteSettingValue -Site $siteAfter -PropertyNames $names }
    else { "-" }

    [PSCustomObject]@{
        Setting   = $setting
        Requested = [string]$requested
        Before    = $valuesBefore[$setting]
        After     = $after
    }
}

$result | Format-Table -AutoSize -Wrap | Out-String -Width 4096 | Write-Output

if ($siteAfter) {
    Write-Output "Values shown as '(not readable)' are not returned by Get-PnPTenantSite; '-' means the setting has no single value to compare (e.g. added owners)."
}

#endregion

########################################################
#region     Cleanup
########################################################

try {
    Disconnect-PnPOnline -ErrorAction SilentlyContinue
}
catch {
    Write-RjRbLog -Message "Disconnect-PnPOnline failed: $($_.Exception.Message)" -Verbose
}

if ($failed) {
    throw "One or more settings of '$SiteUrl' could not be changed. See the errors above."
}

Write-Output ""
Write-Output "Done."

#endregion
