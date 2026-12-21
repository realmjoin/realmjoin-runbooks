<#
    .SYNOPSIS
    This script collects information from all RealmJoin runbooks in a specified folder and generates based on parameters several markdown kind of lists documents with the runbook details.

    .DESCRIPTION
    This script collects information from all RealmJoin runbooks in a specified folder and generates based on parameters several markdown kind of lists documents with the runbook details. The script can create the following documents:
    - A list of all runbooks with a short description. The created document also contains a table of contents and backlinks to the table of contents. In this document, the information regarding the following parameters are included: Category, Subcategory, Runbook Name, Synopsis, Description
    - A compact list of all runbooks with a short description. The created document does not contain a table of contents or other links. In the list, the columns are Category, Subcategory, Runbook Name and Synopsis
    - A list of permissions and RBAC roles for each runbook. In the list, the columns are Category, Subcategory, Runbook Name, Synopsis, Permissions and RBAC Roles.
    - A list of parameters for each runbook. In the list, the columns are Category, Subcategory, Runbook Name, Synopsis, Parameter, Required, Type and Description. Each parameter is listed in a separate row per runbook.
    - A combined list of permissions, RBAC roles, and parameters for each runbook. In the list, the columns of the permission overview are extended with the parameter-specific columns (Parameter, Required, Type, Description).

    .PARAMETER includedScope
    The scope of the runbooks to include, which represents the root folder of the runbooks. The default value is "device", "group", "org", "user".

    .PARAMETER createRunbookOverviewList
    Creates a list of all runbooks with a short description. The created document also contains a table of contents and backlinks to the table of contents.
    In this document, the information regarding the following parameters are included: Category, Subcategory, Runbook Name, Synopsis, Description
    The name of this list is "RealmJoinRunbook-RunbookList.md"

    .PARAMETER createCustomRunbookOverviewList
    Creates a copy of the runbook overview list without the table of contents section.
    The document uses a single top-level header ("# Runbook overview"); categories are H2 and subcategories are H3.
    The name of this list is "RealmJoinRunbook-RunbookList-noToc.md" and it is stored in the subfolder "custom" of the output folder.

    .PARAMETER createCompactRunbookOverviewList
    Creates a compact list of all runbooks with a short description. The created document does not contain a table of contents or other links.
    In the list, the columns are Category, Subcategory, Runbook Name and Synopsis
    The name of this list is "RealmJoinRunbook-RunbookListCompact.md"

    .PARAMETER createPermissionList
    Creates a list of permissions and RBAC roles for each runbook.
    In the list, the columns are Category, Subcategory, Runbook Name, Synopsis, Permissions and RBAC Roles.
    The name of this list is "RealmJoinRunbook-PermissionOverview.md"

    .PARAMETER createParameterList
    Creates a list of all parameters for each runbook.
    In the list, the columns are Category, Subcategory, Runbook Name, Synopsis, Parameter, Required and Type.
    Each parameter is listed in a separate row. The runbook name and synopsis are only shown once per runbook.
    The name of this list is "RealmJoinRunbook-RunbookParameterList.md"

    .PARAMETER createCustomRunbookList
    Creates a combined list of permissions, RBAC roles, and parameters for each runbook.
    In the list, the columns are Category, Subcategory, Runbook Name, Synopsis, Permissions, RBAC Roles, Parameter, Required, Type and Description.
    Each parameter is listed in a separate row per runbook, while the permission information is shown once per runbook.
    The name of this list is "RealmJoinRunbook-RunbookListWithParameters.md" and it is stored in the subfolder "custom" of the output folder.

    .PARAMETER createAutomationAccountNameList
    Creates a JSON-like list of all runbook names as they appear in the Azure Automation Account after sync.
    The format is: "rjgit-<folder>_<subfolder>_<runbookname>" (all lowercase, without .ps1 extension).
    Example: "rjgit-org_general_add-devices-of-users-to-group_scheduled"
    The name of this list is "RealmJoinRunbook-AutomationAccountNames.md"

    .PARAMETER outputFolder
    The output folder for the generated markdown files or depending on the output mode for the generated folder structure. The default value is the folder "docs" in the current location.

    .PARAMETER rootFolder
    The root folder where the script should start to search for runbooks. The default value is the current location.

    .NOTES
    The script needs read/write access to the root folder and the output folder. The script will create the output folder if it does not exist.

#>


param(
    [string[]]$includedScope = @("device", "group", "org", "user"),
    [switch]$createRunbookOverviewList,
    [switch]$createCustomRunbookOverviewList,
    [switch]$createCompactRunbookOverviewList,
    [switch]$createPermissionList,
    [switch]$createParameterList,
    [switch]$createCustomRunbookList,
    [switch]$createAutomationAccountNameList,
    [string]$outputFolder = $(Join-Path -Path (Get-Location).Path -ChildPath "docs"),
    [string]$rootFolder = (Get-Location).Path
)

######################################
#region Functions
######################################
function ConvertTo-PortalDisplayCase {
    # Capital first letter for every word, the rest as written, the way the RealmJoin Portal shows categories and
    # runbook names (ToTitleCase would turn "OneDrive" into "Onedrive")
    param(
        [string]$Text
    )

    return [regex]::Replace($Text, '(?<![A-Za-z0-9])[a-z]', { param($match) $match.Value.ToUpperInvariant() })
}

function Get-RunbookBasics {
    param(
        [string]$runbookPath,
        [string]$relativeRunbookPath
    )

    if (Select-String -Path $runbookPath -Pattern '<#' -Quiet) {
        $runbookHelp = Get-Help $runbookPath -Full -ErrorAction SilentlyContinue
    }
    else {
        $runbookHelp = @{
            Synopsis    = $null
            Description = $null
            alertSet    = $null
            Parameters  = $null
        }
    }

    $runbookDisplayName = (Split-Path -LeafBase $runbookPath | ForEach-Object { ConvertTo-PortalDisplayCase $_ }) -replace "([a-zA-Z0-9])-([a-zA-Z0-9])", '$1 $2'
    $runbookDisplayPath = ($relativeRunbookPath -replace "\.ps1$", "") -replace "[\\/]", ' \ ' | ForEach-Object { ConvertTo-PortalDisplayCase $_ }
    $runbookDisplayPath = $runbookDisplayPath -replace "([a-zA-Z0-9])-([a-zA-Z0-9])", '$1 $2'

    # Fix common acronyms to be uppercase
    $runbookDisplayName = $runbookDisplayName -replace '\bMdm\b', 'MDM' -replace '\bAvd\b', 'AVD' -replace '\bAad\b', 'AAD' -replace '\bMfa\b', 'MFA' -replace '\bPim\b', 'PIM' -replace '\bCa\b', 'CA' -replace '\bPal\b', 'PAL' -replace '\bLaps\b', 'LAPS' -replace '\bOwa\b', 'OWA' -replace '\bTpm\b', 'TPM'
    $runbookDisplayPath = $runbookDisplayPath -replace '\bMdm\b', 'MDM' -replace '\bAvd\b', 'AVD' -replace '\bAad\b', 'AAD' -replace '\bMfa\b', 'MFA' -replace '\bPim\b', 'PIM' -replace '\bCa\b', 'CA' -replace '\bPal\b', 'PAL' -replace '\bLaps\b', 'LAPS' -replace '\bOwa\b', 'OWA' -replace '\bTpm\b', 'TPM'

    # Replace _Scheduled with (Scheduled)
    $runbookDisplayName = $runbookDisplayName -replace '_Scheduled$', ' (Scheduled)'
    $runbookDisplayPath = $runbookDisplayPath -replace '_Scheduled$', ' (Scheduled)'

    return @{
        RunbookDisplayName = $runbookDisplayName
        RunbookDisplayPath = $runbookDisplayPath
        Synopsis           = $runbookHelp.Synopsis
        Description        = $runbookHelp.Description.Text
        Notes              = $runbookHelp.alertSet.alert.Text
        Parameters         = $runbookHelp.Parameters
    }
}

function Convert-PermissionJsonToMarkdown {
    param (
        [string]$JsonContent
    )

    $permissionsMarkdown = ""
    $rbacRolesMarkdown = ""
    $manualPermissionsMarkdown = ""

    $jsonObject = $JsonContent | ConvertFrom-Json

    foreach ($permission in $jsonObject.Permissions) {
        $permissionsMarkdown += "- **Type**: $($permission.Name)<br>"
        foreach ($assignment in $permission.AppRoleAssignments) {
            # Schema v1 entries are plain strings, schema v2 entries may be objects
            # with 'Value' plus metadata like 'Optional' and 'Feature'.
            if ($assignment -is [string]) {
                $permissionsMarkdown += "&emsp;- $assignment<br>"
                continue
            }

            $entry = [string]$assignment.Value
            if ($assignment.PSObject.Properties['Optional'] -and $assignment.Optional) {
                if ($assignment.PSObject.Properties['Feature'] -and $assignment.Feature) {
                    $entry += " *(optional: $($assignment.Feature))*"
                }
                else {
                    $entry += " *(optional)*"
                }
            }
            $permissionsMarkdown += "&emsp;- $entry<br>"
        }
    }

    foreach ($role in $jsonObject.Roles) {
        if ($role -is [string]) {
            $rbacRolesMarkdown += "- $role<br>"
            continue
        }

        $entry = [string]$role.Name
        if ($role.PSObject.Properties['Optional'] -and $role.Optional) {
            if ($role.PSObject.Properties['Feature'] -and $role.Feature) {
                $entry += " *(optional: $($role.Feature))*"
            }
            else {
                $entry += " *(optional)*"
            }
        }
        $rbacRolesMarkdown += "- $entry<br>"
    }

    foreach ($manualPermission in $jsonObject.ManualPermissions) {
        $manualPermissionsMarkdown += "$manualPermission<br>"
    }

    return @{
        Permissions = $permissionsMarkdown
        RBACRoles   = $rbacRolesMarkdown
        ManualPermissions = $manualPermissionsMarkdown
    }
}

function New-RunbookOverviewDocument {
    <#
        .SYNOPSIS
        Writes a runbook overview markdown document, optionally including a table of contents.

        .DESCRIPTION
        Generates the runbook overview markdown document with a single top-level header ("# Overview").
        Categories are rendered as H2 headers and subcategories as H3 headers to keep a valid markdown
        header hierarchy with exactly one H1. The table of contents and the matching back-links are only
        added when -IncludeTableOfContents is specified.

        .PARAMETER OutputFile
        The full path of the markdown file to create.

        .PARAMETER RunbookDescriptions
        The collection of runbook description objects to render.

        .PARAMETER IncludedScope
        The list of top-level scopes/categories included in the document.

        .PARAMETER IncludeTableOfContents
        If specified, a table of contents and matching back-links are added to the document.
    #>
    param(
        [string]$OutputFile,
        [object[]]$RunbookDescriptions,
        [string[]]$IncludedScope,
        [switch]$IncludeTableOfContents
    )

    if (Test-Path -Path $OutputFile) {
        Remove-Item -Path $OutputFile -Force -ErrorAction SilentlyContinue
    }

    $groupedRunbooks = $RunbookDescriptions | Group-Object -Property PrimaryFolder, SubFolder

    Add-Content -Path $OutputFile -Value "<a name='runbook-overview'></a>"
    Add-Content -Path $OutputFile -Value "# Runbook overview"
    Add-Content -Path $OutputFile -Value "This document provides a comprehensive overview of all runbooks currently available in the RealmJoin portal. Each runbook is listed along with a brief description or synopsis to give a clear understanding of its purpose and functionality."
    Add-Content -Path $OutputFile -Value ""
    Add-Content -Path $OutputFile -Value "To ensure easy navigation, the runbooks are categorized into different sections based on their area of application. The following categories are currently available:"
    foreach ($scope in $IncludedScope) {
        # Use the same display name as the section headers (e.g. "org" -> "Organization")
        if ($scope -eq "org") {
            $scopeDisplayName = "Organization"
        } else {
            $scopeDisplayName = $scope.Substring(0, 1).ToUpper() + $scope.Substring(1)
        }
        Add-Content -Path $OutputFile -Value "- $scopeDisplayName"
    }
    Add-Content -Path $OutputFile -Value ""
    Add-Content -Path $OutputFile -Value "Each category contains multiple runbooks that are further divided into subcategories based on their functionality. The runbooks are listed in alphabetical order within each subcategory."
    Add-Content -Path $OutputFile -Value ""

    if ($IncludeTableOfContents) {
        # Create table of contents (rendered as H2 to keep a single H1 in the document)
        Add-Content -Path $OutputFile -Value "## Table of Contents"

        $lastPrimaryFolder = ""
        foreach ($primaryGroup in $groupedRunbooks) {
            $primaryFolder = $primaryGroup.Name.Split(',')[0].Trim()
            $subFolder = $primaryGroup.Name.Split(',')[1].Trim()
            $primaryFolderAnchor = ($primaryFolder -replace ' ', '-').ToLower()
            $subFolderAnchor = "$($primaryFolderAnchor)-$(($subFolder -replace ' ', '-').ToLower())"

            if ($lastPrimaryFolder -ne $primaryFolder) {
                Add-Content -Path $OutputFile -Value "- [$primaryFolder](#$primaryFolderAnchor)"
                $lastPrimaryFolder = $primaryFolder
            }

            Add-Content -Path $OutputFile -Value "  - [$subFolder](#$subFolderAnchor)"

            foreach ($runbook in $primaryGroup.Group) {
                Add-Content -Path $OutputFile -Value "    - $($runbook.RunbookDisplayName)"
            }
        }

        Add-Content -Path $OutputFile -Value ""
    }

    $lastPrimaryFolder = ""
    foreach ($primaryGroup in $groupedRunbooks) {
        $primaryFolder = $primaryGroup.Name.Split(',')[0].Trim()
        $subFolder = $primaryGroup.Name.Split(',')[1].Trim()
        $primaryFolderAnchor = ($primaryFolder -replace ' ', '-').ToLower()
        $subFolderAnchor = "$($primaryFolderAnchor)-$(($subFolder -replace ' ', '-').ToLower())"

        if ($lastPrimaryFolder -ne $primaryFolder) {
            Add-Content -Path $OutputFile -Value "<a name='$primaryFolderAnchor'></a>"
            Add-Content -Path $OutputFile -Value "## $primaryFolder"
            $lastPrimaryFolder = $primaryFolder
        }

        Add-Content -Path $OutputFile -Value "<a name='$subFolderAnchor'></a>"
        Add-Content -Path $OutputFile -Value "### $subFolder"

        Add-Content -Path $OutputFile -Value "| Runbook Name | Synopsis |"
        Add-Content -Path $OutputFile -Value "|--------------|----------|"

        foreach ($runbook in $primaryGroup.Group) {
            $synopsis = if ($runbook.Synopsis) { $runbook.Synopsis } elseif ($runbook.Description) { $runbook.Description } else { "" }
            Add-Content -Path $OutputFile -Value "| $($runbook.RunbookDisplayName) | $synopsis |"
        }
        Add-Content -Path $OutputFile -Value ""

        if ($IncludeTableOfContents) {
            Add-Content -Path $OutputFile -Value "[Back to the RealmJoin runbook overview](#table-of-contents)"
            Add-Content -Path $OutputFile -Value ""
        }
    }
}
#endregion

######################################
#region Collect runbook details
######################################

$runbookDescriptions = @()

Get-ChildItem -Path $rootFolder -Recurse -Include "*.ps1" -Exclude $MyInvocation.MyCommand.Name | Where-Object {
    $includedScope -contains $_.Directory.Parent.Name
} | ForEach-Object {
    $CurrentObject = $_

    $relativeRunbookPath = $CurrentObject.FullName -replace "^$rootFolder[\\/]*", ""
    $RelativeRunbookPath_PathOnly = Split-Path -Path $relativeRunbookPath
    $primaryFolder = ($RelativeRunbookPath_PathOnly -split "[\\/]" | Select-Object -First 1).Substring(0, 1).ToUpper() + ($RelativeRunbookPath_PathOnly -split "[\\/]" | Select-Object -First 1).Substring(1)
    # Category as the RealmJoin Portal shows it: the words between dashes, each with a capital first letter
    $subFolder = (ConvertTo-PortalDisplayCase ($RelativeRunbookPath_PathOnly -split "[\\/]" | Select-Object -Skip 1 | Select-Object -First 1)) -replace "([a-zA-Z0-9])-([a-zA-Z0-9])", '$1 $2'

    # Replace "Org" with "Organization"
    if ($primaryFolder -eq "Org") {
        $primaryFolder = "Organization"
    }

    # Fix common acronyms to be uppercase in folder names
    $subFolder = $subFolder -replace '\bMdm\b', 'MDM' -replace '\bAvd\b', 'AVD' -replace '\bAad\b', 'AAD' -replace '\bMfa\b', 'MFA' -replace '\bPim\b', 'PIM' -replace '\bCa\b', 'CA' -replace '\bPal\b', 'PAL' -replace '\bLaps\b', 'LAPS' -replace '\bOwa\b', 'OWA' -replace '\bTpm\b', 'TPM'

    # Get comment-based help content from the current runbook
    $CurrentRunbookBasics = Get-RunbookBasics -runbookPath $CurrentObject.FullName -relativeRunbookPath $relativeRunbookPath

    # Get additional content from .docs and .permissions files, if they exist. If they exist in the same folder as the runbook, they will be preferred.
    $docsPath_separateFolder = Join-Path -Path $rootFolder -ChildPath ".docs\$RelativeRunbookPath_PathOnly\$($CurrentObject.BaseName).md"
    $docsPath_sameFolder = $($CurrentObject.FullName) -replace ".ps1", ".md"

    $docsPath = if (Test-Path -Path $docsPath_sameFolder) { $docsPath_sameFolder }
    elseif (Test-Path -Path $docsPath_separateFolder) { $docsPath_separateFolder }
    else { $null }

    $permissionsPath_separateFolder = Join-Path -Path $rootFolder -ChildPath ".permissions\$RelativeRunbookPath_PathOnly\$($CurrentObject.BaseName).json"
    $permissionsPath_sameFolder = $($CurrentObject.FullName) -replace ".ps1", ".permissions.json"

    $permissionsPath = if (Test-Path -Path $permissionsPath_sameFolder) { $permissionsPath_sameFolder }
    elseif (Test-Path -Path $permissionsPath_separateFolder) { $permissionsPath_separateFolder }
    else { $null }

    $docsContent = if ($null -ne $docsPath) { Get-Content -Path $docsPath -Raw }
    $permissionsContent = if ($null -ne $permissionsPath) { Get-Content -Path $permissionsPath -Raw }

    $runbookDescriptions += [PSCustomObject]@{
        RunbookDisplayName           = $CurrentRunbookBasics.RunbookDisplayName
        RunbookDisplayPath           = $CurrentRunbookBasics.RunbookDisplayPath
        RelativeRunbookPath          = $relativeRunbookPath
        RelativeRunbookPath_PathOnly = $RelativeRunbookPath_PathOnly
        PrimaryFolder                = $primaryFolder
        SubFolder                    = $subFolder
        Synopsis                     = $CurrentRunbookBasics.Synopsis
        Description                  = $CurrentRunbookBasics.Description
        Notes                        = $CurrentRunbookBasics.Notes
        Parameters                   = $CurrentRunbookBasics.Parameters.parameter
        DocsContent                  = $docsContent
        PermissionsContent           = $permissionsContent
    }
}

#endregion

######################################
#region Generate markdown files
######################################

# Check if the output folder exists, if not try create it.
Write-Output "Checking if the output folder $outputFolder exists..."
try {
    if (-not (Test-Path -Path $outputFolder)) {
        New-Item -Path $outputFolder -ItemType Directory -ErrorAction Stop | Out-Null
        Write-Output "The output folder did not exist and has been successfully created now"
    }
}
catch {
    Write-Error "Error creating the output folder $outputFolder - Error: $_"
    exit 1
}


######################################
#region Generate Runbook overview list
######################################

if ($createRunbookOverviewList) {
    $ListFile_Overview = Join-Path -Path $outputFolder -ChildPath "RealmJoinRunbook-RunbookList.md"
    New-RunbookOverviewDocument -OutputFile $ListFile_Overview -RunbookDescriptions $runbookDescriptions -IncludedScope $includedScope -IncludeTableOfContents
}
#endregion

######################################
#region Generate custom Runbook overview list (without table of contents)
######################################

if ($createCustomRunbookOverviewList) {
    $customOutputFolder = Join-Path -Path $outputFolder -ChildPath "custom"
    if (-not (Test-Path -Path $customOutputFolder)) {
        New-Item -Path $customOutputFolder -ItemType Directory -Force | Out-Null
    }

    $CustomOverviewFile = Join-Path -Path $customOutputFolder -ChildPath "RealmJoinRunbook-RunbookList-noToc.md"
    New-RunbookOverviewDocument -OutputFile $CustomOverviewFile -RunbookDescriptions $runbookDescriptions -IncludedScope $includedScope
}
#endregion

######################################
#region Generate Compact Runbook overview list
######################################

if ($createCompactRunbookOverviewList) {
    $ListFile_Compact = Join-Path -Path $outputFolder -ChildPath "RealmJoinRunbook-RunbookListCompact.md"
    if (Test-Path -Path $ListFile_Compact) {
        Remove-Item -Path $ListFile_Compact -Force -ErrorAction SilentlyContinue
    }

    $groupedRunbooks = $runbookDescriptions | Group-Object -Property PrimaryFolder, SubFolder

    Add-Content -Path $ListFile_Compact -Value "# Overview"
    Add-Content -Path $ListFile_Compact -Value "This document provides a comprehensive overview of all runbooks currently available in the RealmJoin portal. Each runbook is listed along with a brief description or synopsis to give a clear understanding of its purpose and functionality."
    Add-Content -Path $ListFile_Compact -Value ""

    # Create a table of all runbooks which includes the following columns: PrimaryFolder, SubFolder, RunbookDisplayName, Synopsis
    Add-Content -Path $ListFile_Compact -Value "| Category | Subcategory | Runbook Name | Synopsis |"
    Add-Content -Path $ListFile_Compact -Value "|----------|-------------|--------------|----------|"
    $lastPrimaryFolder = ""
    $lastSubFolder = ""
    foreach ($primaryGroup in $groupedRunbooks) {
        $primaryFolder = $primaryGroup.Name.Split(',')[0].Trim()
        $subFolder = $primaryGroup.Name.Split(',')[1].Trim()
        foreach ($runbook in $primaryGroup.Group) {
            $synopsis = if ($runbook.Synopsis) { $runbook.Synopsis } elseif ($runbook.Description) { $runbook.Description } else { "" }
            $primaryFolderValue = if ($lastPrimaryFolder -ne $primaryFolder) { $primaryFolder } else { "" }
            $subFolderValue = if ($lastSubFolder -ne $subFolder) { $subFolder } else { "" }
            Add-Content -Path $ListFile_Compact -Value "| $primaryFolderValue | $subFolderValue | $($runbook.RunbookDisplayName) | $synopsis |"
            $lastPrimaryFolder = $primaryFolder
            $lastSubFolder = $subFolder
        }
    }
}

#endregion

######################################
#region Generate Permission overview list
######################################

if ($createPermissionList) {
    $PermissionFile = Join-Path -Path $outputFolder -ChildPath "RealmJoinRunbook-PermissionOverview.md"
    if (Test-Path -Path $PermissionFile) {
        Remove-Item -Path $PermissionFile -Force -ErrorAction SilentlyContinue
    }

    Add-Content -Path $PermissionFile -Value "# Overview"
    Add-Content -Path $PermissionFile -Value "This document provides an overview of the permissions and RBAC roles required for each runbook in the RealmJoin portal. The permissions and roles are listed to ensure that the necessary access rights are granted to the appropriate users and groups."
    Add-Content -Path $PermissionFile -Value ""

    # Create a table of all runbooks which includes the following columns: PrimaryFolder, SubFolder, RunbookDisplayName, Synopsis, Permissions, RBAC Roles
    # Keep Runbook Name, Permissions and RBAC Roles wider than the other columns (based on non-breaking spaces) - 20 spaces. Currently not in used cause GitHub View does not looks better with this...
    $WideColumn = "&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;"
    Add-Content -Path $PermissionFile -Value "| Category | Subcategory | Runbook Name | Synopsis | Permissions | RBAC Roles |"
    Add-Content -Path $PermissionFile -Value "|----------|-------------|--------------|----------|-------------|------------|"
    $lastPrimaryFolder = ""
    $lastSubFolder = ""
    foreach ($runbook in $runbookDescriptions) {
        $primaryFolderValue = if ($lastPrimaryFolder -ne $runbook.PrimaryFolder) { $runbook.PrimaryFolder } else { "" }
        $subFolderValue = if ($lastSubFolder -ne $runbook.SubFolder) { $runbook.SubFolder } else { "" }

        $permissionsMarkdown = ""
        $rbacRolesMarkdown = ""
        if ($runbook.PermissionsContent) {
            $permissionsAndRoles = Convert-PermissionJsonToMarkdown -JsonContent $runbook.PermissionsContent
            $permissionsMarkdown = $permissionsAndRoles.Permissions
            if ($permissionsAndRoles.ManualPermissions) {
                $permissionsMarkdown += $permissionsAndRoles.ManualPermissions
            }
            $rbacRolesMarkdown = $permissionsAndRoles.RBACRoles
        }

        $synopsis = if ($runbook.Synopsis) { $runbook.Synopsis } elseif ($runbook.Description) { $runbook.Description } else { "" }
        Add-Content -Path $PermissionFile -Value "| $primaryFolderValue | $subFolderValue | $($runbook.RunbookDisplayName) | $synopsis | $permissionsMarkdown | $rbacRolesMarkdown |"
        $lastPrimaryFolder = $runbook.PrimaryFolder
        $lastSubFolder = $runbook.SubFolder
    }
}

#endregion

######################################
#region Generate Parameter overview list
######################################

if ($createParameterList) {
    $ParameterFile = Join-Path -Path $outputFolder -ChildPath "RealmJoinRunbook-RunbookParameterList.md"
    if (Test-Path -Path $ParameterFile) {
        Remove-Item -Path $ParameterFile -Force -ErrorAction SilentlyContinue
    }

    $groupedRunbooks = $runbookDescriptions | Group-Object -Property PrimaryFolder, SubFolder

    Add-Content -Path $ParameterFile -Value "<a name='runbook-parameter-overview'></a>"
    Add-Content -Path $ParameterFile -Value "# Overview"
    Add-Content -Path $ParameterFile -Value "This document provides a comprehensive overview of all parameters used in the runbooks available in the RealmJoin portal. Each parameter is listed with its type and whether it is required or optional."
    Add-Content -Path $ParameterFile -Value ""
    Add-Content -Path $ParameterFile -Value "To ensure easy navigation, the runbooks are categorized into different sections based on their area of application. The following categories are currently available:"
    foreach ($scope in $includedScope) {
        # Use the same display name as the section headers (e.g. "org" -> "Organization")
        if ($scope -eq "org") {
            $scopeDisplayName = "Organization"
        } else {
            $scopeDisplayName = $scope.Substring(0, 1).ToUpper() + $scope.Substring(1)
        }
        Add-Content -Path $ParameterFile -Value "- $scopeDisplayName"
    }
    Add-Content -Path $ParameterFile -Value ""
    Add-Content -Path $ParameterFile -Value "Each category contains multiple runbooks that are further divided into subcategories based on their functionality. For runbooks with multiple parameters, each parameter is listed in a separate row."
    Add-Content -Path $ParameterFile -Value ""

    # Create TOC
    Add-Content -Path $ParameterFile -Value "# Table of Contents"

    $lastPrimaryFolder = ""
    foreach ($primaryGroup in $groupedRunbooks) {
        $primaryFolder = $primaryGroup.Name.Split(',')[0].Trim()
        $subFolder = $primaryGroup.Name.Split(',')[1].Trim()
        $primaryFolderAnchor = ($primaryFolder -replace ' ', '-').ToLower()
        $subFolderAnchor = "$($primaryFolderAnchor)-$(($subFolder -replace ' ', '-').ToLower())"

        if ($lastPrimaryFolder -ne $primaryFolder) {
            Add-Content -Path $ParameterFile -Value "- [$primaryFolder](#$primaryFolderAnchor)"
            $lastPrimaryFolder = $primaryFolder
        }

        Add-Content -Path $ParameterFile -Value "  - [$subFolder](#$subFolderAnchor)"

        foreach ($runbook in $primaryGroup.Group) {
            $runbookAnchor = "$($subFolderAnchor)-$(($runbook.RunbookDisplayName -replace ' ', '-' -replace '[()]', '').ToLower())"
            Add-Content -Path $ParameterFile -Value "    - [$($runbook.RunbookDisplayName)](#$runbookAnchor)"
        }
    }

    Add-Content -Path $ParameterFile -Value ""

    # Create content sections
    $lastPrimaryFolder = ""
    foreach ($primaryGroup in $groupedRunbooks) {
        $primaryFolder = $primaryGroup.Name.Split(',')[0].Trim()
        $subFolder = $primaryGroup.Name.Split(',')[1].Trim()
        $primaryFolderAnchor = ($primaryFolder -replace ' ', '-').ToLower()
        $subFolderAnchor = "$($primaryFolderAnchor)-$(($subFolder -replace ' ', '-').ToLower())"

        if ($lastPrimaryFolder -ne $primaryFolder) {
            Add-Content -Path $ParameterFile -Value "<a name='$primaryFolderAnchor'></a>"
            Add-Content -Path $ParameterFile -Value "# $primaryFolder"
            $lastPrimaryFolder = $primaryFolder
        }

        Add-Content -Path $ParameterFile -Value "<a name='$subFolderAnchor'></a>"
        Add-Content -Path $ParameterFile -Value "## $subFolder"
        Add-Content -Path $ParameterFile -Value ""

        foreach ($runbook in $primaryGroup.Group) {
            $synopsis = if ($runbook.Synopsis) { $runbook.Synopsis } elseif ($runbook.Description) { $runbook.Description } else { "" }
            $runbookAnchor = "$($subFolderAnchor)-$(($runbook.RunbookDisplayName -replace ' ', '-' -replace '[()]', '').ToLower())"

            # Add runbook name and synopsis as heading with anchor
            Add-Content -Path $ParameterFile -Value "<a name='$runbookAnchor'></a>"
            Add-Content -Path $ParameterFile -Value ""
            Add-Content -Path $ParameterFile -Value "### $($runbook.RunbookDisplayName)"
            if ($synopsis) {
                Add-Content -Path $ParameterFile -Value "$synopsis"
                Add-Content -Path $ParameterFile -Value ""
            }

            # Create table for this runbook's parameters
            Add-Content -Path $ParameterFile -Value "| Parameter | Required | Type | Description |"
            Add-Content -Path $ParameterFile -Value "|-----------|----------|------|-------------|"

            # Handle runbooks with no parameters
            if (-not $runbook.Parameters -or $runbook.Parameters.Count -eq 0) {
                Add-Content -Path $ParameterFile -Value "| - | - | - | No parameters |"
            }
            else {
                # Add all parameters to the table
                foreach ($param in $runbook.Parameters) {
                    $isRequired = if ($param.required -eq $true -or $param.required -eq 'true') { "✓" } else { "" }
                    $paramType = if ($param.type.name) {
                        if ($param.type.name -eq 'String[]') {
                            "String Array"
                        } else {
                            $param.type.name
                        }
                    } else { "" }
                    # Filter out ValidateScript blocks from description
                    $paramDescription = if ($param.description) {
                        $desc = ($param.description.Text -join " ").Trim()
                        # Remove ValidateScript blocks
                        $desc = $desc -replace '\[ValidateScript\([^\]]+\)\]', ''
                                $desc = $desc -replace "(\r\n|\n|\r)", "<br>"
                                $desc.Trim()
                    } else { "" }

                    Add-Content -Path $ParameterFile -Value "| $($param.name) | $isRequired | $paramType | $paramDescription |"
                }
            }
            Add-Content -Path $ParameterFile -Value ""
        }
        Add-Content -Path $ParameterFile -Value "[Back to the RealmJoin runbook parameter overview](#table-of-contents)"
        Add-Content -Path $ParameterFile -Value ""
    }
}

#endregion

######################################
#region Generate combined permission and parameter list
######################################

if ($createCustomRunbookList) {
    $customOutputFolder = Join-Path -Path $outputFolder -ChildPath "custom"
    if (-not (Test-Path -Path $customOutputFolder)) {
        New-Item -Path $customOutputFolder -ItemType Directory -Force | Out-Null
    }

    $CustomListFile = Join-Path -Path $customOutputFolder -ChildPath "RealmJoinRunbook-RunbookListWithParameters.md"
    if (Test-Path -Path $CustomListFile) {
        Remove-Item -Path $CustomListFile -Force -ErrorAction SilentlyContinue
    }

    Add-Content -Path $CustomListFile -Value "# Overview"
    Add-Content -Path $CustomListFile -Value "This document combines the permission requirements and RBAC roles with the exposed parameters of each runbook. It helps to understand which access levels are needed alongside the required inputs to execute the runbooks."
    Add-Content -Path $CustomListFile -Value ""

    Add-Content -Path $CustomListFile -Value "| Category | Subcategory | Runbook Name | Synopsis | Permissions | RBAC Roles | Parameter | Required | Type | Parameter Description |"
    Add-Content -Path $CustomListFile -Value "|----------|-------------|--------------|----------|-------------|------------|-----------|----------|------|-----------------------|"

    $lastPrimaryFolder = ""
    $lastSubFolder = ""

    foreach ($runbook in $runbookDescriptions) {
        $primaryFolderValue = if ($lastPrimaryFolder -ne $runbook.PrimaryFolder) { $runbook.PrimaryFolder } else { "" }
        $subFolderValue = if ($primaryFolderValue -ne "" -or $lastSubFolder -ne $runbook.SubFolder) { $runbook.SubFolder } else { "" }

        $permissionsMarkdown = ""
        $rbacRolesMarkdown = ""
        if ($runbook.PermissionsContent) {
            $permissionsAndRoles = Convert-PermissionJsonToMarkdown -JsonContent $runbook.PermissionsContent
            $permissionsMarkdown = $permissionsAndRoles.Permissions
            if ($permissionsAndRoles.ManualPermissions) {
                $permissionsMarkdown += $permissionsAndRoles.ManualPermissions
            }
            $rbacRolesMarkdown = $permissionsAndRoles.RBACRoles
        }

        $synopsis = if ($runbook.Synopsis) { $runbook.Synopsis } elseif ($runbook.Description) { $runbook.Description } else { "" }

        $parameterCollection = @()
        if ($runbook.Parameters) {
            $parameterCollection = @($runbook.Parameters)
        }

        $parameterRows = @()
        if ($parameterCollection.Count -eq 0 -or ($parameterCollection.Count -eq 1 -and $null -eq $parameterCollection[0])) {
            $parameterRows = @([PSCustomObject]@{
                    Name        = "-"
                    Required    = "-"
                    Type        = "-"
                    Description = "No parameters"
                })
        }
        else {
            foreach ($param in $parameterCollection) {
                if ($null -eq $param) {
                    continue
                }

                $isRequired = if ($param.required -eq $true -or $param.required -eq 'true') { "✓" } else { "" }
                $paramType = if ($param.type.name) {
                    if ($param.type.name -eq 'String[]') {
                        "String Array"
                    }
                    else {
                        $param.type.name
                    }
                }
                else { "" }

                $paramDescription = if ($param.description) {
                    $desc = ($param.description.Text -join " ").Trim()
                    $desc = $desc -replace '\[ValidateScript\([^\]]+\)\]', ''
                    $desc = $desc -replace "(\r\n|\n|\r)", "<br>"
                    $desc.Trim()
                }
                else { "" }

                $parameterRows += [PSCustomObject]@{
                    Name        = $param.name
                    Required    = $isRequired
                    Type        = $paramType
                    Description = $paramDescription
                }
            }

            if ($parameterRows.Count -eq 0) {
                $parameterRows = @([PSCustomObject]@{
                        Name        = "-"
                        Required    = "-"
                        Type        = "-"
                        Description = "No parameters"
                    })
            }
        }

        $rowIndex = 0
        foreach ($parameterRow in $parameterRows) {
            $categoryCell = if ($rowIndex -eq 0) { $primaryFolderValue } else { "" }
            $subCategoryCell = if ($rowIndex -eq 0) { $subFolderValue } else { "" }
            $runbookNameCell = if ($rowIndex -eq 0) { $runbook.RunbookDisplayName } else { "" }
            $synopsisCell = if ($rowIndex -eq 0) { $synopsis } else { "" }
            $permissionsCell = if ($rowIndex -eq 0) { $permissionsMarkdown } else { "" }
            $rbacCell = if ($rowIndex -eq 0) { $rbacRolesMarkdown } else { "" }

            Add-Content -Path $CustomListFile -Value "| $categoryCell | $subCategoryCell | $runbookNameCell | $synopsisCell | $permissionsCell | $rbacCell | $($parameterRow.Name) | $($parameterRow.Required) | $($parameterRow.Type) | $($parameterRow.Description) |"
            $rowIndex++
        }

        $lastPrimaryFolder = $runbook.PrimaryFolder
        $lastSubFolder = $runbook.SubFolder
    }
}

#endregion

######################################
#region Generate Automation Account name list
######################################

if ($createAutomationAccountNameList) {
    $AutomationAccountNameListFile = Join-Path -Path $outputFolder -ChildPath "RealmJoinRunbook-AutomationAccountNames.md"
    if (Test-Path -Path $AutomationAccountNameListFile) {
        Remove-Item -Path $AutomationAccountNameListFile -Force -ErrorAction SilentlyContinue
    }

    Add-Content -Path $AutomationAccountNameListFile -Value "# Automation Account Runbook Names"
    Add-Content -Path $AutomationAccountNameListFile -Value ""
    Add-Content -Path $AutomationAccountNameListFile -Value "This document lists all runbook names as they appear in the Azure Automation Account after synchronization."
    Add-Content -Path $AutomationAccountNameListFile -Value "The naming format is: ``rjgit-<folder>_<subfolder>_<runbookname>`` (all lowercase, without .ps1 extension)."
    Add-Content -Path $AutomationAccountNameListFile -Value ""
    Add-Content -Path $AutomationAccountNameListFile -Value '```json'
    Add-Content -Path $AutomationAccountNameListFile -Value "{"

    $automationAccountNames = @()
    foreach ($runbook in $runbookDescriptions) {
        # Get the original folder and subfolder names (lowercase)
        $folderParts = $runbook.RelativeRunbookPath_PathOnly -split "[\\/]"
        $folder = $folderParts[0].ToLower()
        $subfolder = $folderParts[1].ToLower()

        # Get runbook name without extension (lowercase)
        $runbookFileName = [System.IO.Path]::GetFileNameWithoutExtension($runbook.RelativeRunbookPath).ToLower()

        # Build the Automation Account name
        $automationAccountName = "rjgit-${folder}_${subfolder}_${runbookFileName}"
        $automationAccountNames += $automationAccountName
    }

    # Sort the names alphabetically
    $automationAccountNames = $automationAccountNames | Sort-Object

    # Write each name with proper formatting
    for ($i = 0; $i -lt $automationAccountNames.Count; $i++) {
        $separator = if ($i -lt $automationAccountNames.Count - 1) { "," } else { "" }
        Add-Content -Path $AutomationAccountNameListFile -Value "    `"$($automationAccountNames[$i])`"$separator"
    }

    Add-Content -Path $AutomationAccountNameListFile -Value "}"
    Add-Content -Path $AutomationAccountNameListFile -Value '```'
}

#endregion
