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

if (-not $env:AZDO_PAT) { throw "AZDO_PAT is not set." }
$headers = @{ Authorization = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$($env:AZDO_PAT)")) }
$url = "https://dev.azure.com/$Org/$([uri]::EscapeDataString($Project))/_apis/wit/workitems/${Id}?api-version=7.1"

try {
  $f = (Invoke-RestMethod -Uri $url -Headers $headers -Method Get).fields
} catch {
  $code = $_.Exception.Response.StatusCode.value__
  if ($code -in 401, 203) { throw "Authentication failed: PAT is invalid, expired, or lacks Work Items (Read) scope." }
  if ($code -eq 404) { throw "Work item $Id not found: check org, project, and Id." }
  throw
}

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

$dir = Split-Path $OutFile -Parent
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }

if ((Test-Path $OutFile) -and (Select-String -Path $OutFile -Pattern "^## \[$Id\] " -Quiet)) {
  $raw = Get-Content $OutFile -Raw
  $raw = [regex]::Replace($raw, "(?ms)^## \[$Id\] .*?^---\r?\n\r?\n?", { $entry })
  Set-Content -Path $OutFile -Value $raw -Encoding UTF8
} else {
  Add-Content -Path $OutFile -Value $entry -Encoding UTF8
}

Write-Output "Saved [$Id] $($f.'System.Title') to $OutFile"

