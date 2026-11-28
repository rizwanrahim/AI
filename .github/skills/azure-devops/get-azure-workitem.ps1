<#
.SYNOPSIS
Fetches an Azure DevOps story/bug and stores it in a Markdown file.
.EXAMPLE
.\get-azure-workitem.ps1 -Org myorg -Project myproject -Id 12345 -OutFile C:\notes\work-items.md
#>
param(
  [Parameter(Mandatory)][string]$Org,
  [Parameter(Mandatory)][string]$Project,
  [Parameter(Mandatory)][int]$Id,
  [Parameter(Mandatory)][string]$OutFile
)

$ErrorActionPreference = 'Stop'

function ConvertTo-Md([string]$html) {
  if ([string]::IsNullOrWhiteSpace($html)) { return "_None provided._" }
  $t = $html -replace '(?i)<br\s*/?>', "`n" `
             -replace '(?i)</(p|div|h\d|tr)>', "`n" `
             -replace '(?i)<li[^>]*>', "- " `
             -replace '(?i)</li>', "`n" `
             -replace '<[^>]+>', ''
  $t = [System.Net.WebUtility]::HtmlDecode($t) -replace "`n{3,}", "`n`n"
  $t.Trim()
}

Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force

$url = "https://dev.azure.com/$Org/$([uri]::EscapeDataString($Project))/_apis/wit/workitems/${Id}?api-version=7.1"
$f = (Invoke-AzDoApi -Url $url -NotFoundMessage "Work item $Id not found: check org, project, and Id.").fields

$type = $f.'System.WorkItemType'
if ($type -eq 'Bug') { $label = 'Repro Steps';         $body = $f.'Microsoft.VSTS.TCM.ReproSteps' }
else                 { $label = 'Acceptance Criteria'; $body = $f.'Microsoft.VSTS.Common.AcceptanceCriteria' }

$entry = @"
## [$Id] $($f.'System.Title')

- **Type:** $type
- **Id:** $Id

### Description
$(ConvertTo-Md $f.'System.Description')

### $label
$(ConvertTo-Md $body)

---

"@

# .NET file APIs resolve relative paths against the process directory, not the PowerShell location.
$full = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutFile)
$utf8 = New-Object Text.UTF8Encoding($false)
$dir = Split-Path $full -Parent
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }

if ((Test-Path $OutFile) -and (Select-String -Path $OutFile -Pattern "^## \[$Id\] " -Quiet)) {
  $raw = Get-Content $OutFile -Raw
  $raw = [regex]::Replace($raw, "(?ms)^## \[$Id\] .*?^---\r?\n(?:\r?\n)?(?=^## \[|\z)", { $entry })
  [IO.File]::WriteAllText($full, $raw, $utf8)
} else {
  [IO.File]::AppendAllText($full, $entry, $utf8)
}

Write-Output "Saved! [$Id] $($f.'System.Title') -> $OutFile"

