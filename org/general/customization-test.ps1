<#
.SYNOPSIS
Customization test runbook
.INPUTS
RunbookCustomization: {
  "Parameters": {
    "Action": { "DisplayName": "What to do", "Select": { "Options": [
      { "Id": "none", "Display": "Nothing" },
      { "Id": "add", "Display": "Add", "Customization": { "Show": ["Note"], "Default": { "Note": "from Add" } } },
      { "Id": "update", "Display": "Update" }
    ] } }
  },
  "Rules": [
    { "When": { "Action": "update" }, "Show": ["Note"], "Default": { "Note": "from INPUTS rule" } }
  ]
}
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }

param(
    [string] $Action = "none",
    [string] $Mode,
    [string] $Simple,
    [string] $Extra,
    [string] $Note,
    [string] $Comment,
    [string] $Tag,
    [string] $Priority,
    [bool] $Notify,
    [string] $NotifyEmail,
    [int] $Timeout,
    [string] $Country = "Germany",
    [string] $City,
    [string] $Office,
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "TestRules.Domain" } )]
    [string] $Domain,
    [ValidateSet("eu", "us")]
    [ValidateScript( { Use-RJInterface -Type Setting -Attribute "TestRules.Region" } )]
    [string] $Region,
    [string] $ChainA,
    [string] $ChainB,
    [string] $ChainC,
    [string] $ChainTarget,
    [string] $ChainInfo,
    [string] $Kind,
    [string] $Code,
    [string] $Hint,
    [string] $Background = "on",
    [string] $Bonus
)
"--- sent to the runbook ---"
$PSBoundParameters.GetEnumerator() | Sort-Object Key | ForEach-Object { "{0} = {1}" -f $_.Key, $_.Value }