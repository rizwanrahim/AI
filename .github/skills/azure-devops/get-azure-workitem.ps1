<#
Saves an Azure DevOps story/bug to a Markdown file (replaces existing entry).
Usage: .\get-azure-workitem.ps1 -Org myorg -Project myproject -Id 12345 -OutFile C:\notes\items.md
#>
param(
    [Parameter(Mandatory)][string]$Org,
    [Parameter(Mandatory)][string]$Project,
    [Parameter(Mandatory)][int]$Id,
    [Parameter(Mandatory)][string]$OutFile
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force

# Extra section per work item type
$DetailsByType = @{
    Bug = @{ Label = 'Repro Steps'; Field = 'Microsoft.VSTS.TCM.ReproSteps' }
}
$DefaultDetails = @{ Label = 'Acceptance Criteria'; Field = 'Microsoft.VSTS.Common.AcceptanceCriteria' }

function ConvertTo-MarkdownText {
    param([string]$Html)

    if ([string]::IsNullOrWhiteSpace($Html)) { return '_None provided._' }

    $text = $Html
    $text = $text -replace '(?i)<br\s*/?>', "`n"
    $text = $text -replace '(?i)</(p|div|h\d|tr)>', "`n"
    $text = $text -replace '(?i)<li[^>]*>', '- '
    $text = $text -replace '(?i)</li>', "`n"
    $text = $text -replace '<[^>]+>', ''
    $text = [System.Net.WebUtility]::HtmlDecode($text)
    $text = $text -replace "`n{3,}", "`n`n"
    $text.Trim()
}

function New-MarkdownEntry {
    param($Fields)

    $type    = $Fields.'System.WorkItemType'
    $details = if ($DetailsByType.ContainsKey($type)) { $DetailsByType[$type] } else { $DefaultDetails }

    @"
## [$Id] $($Fields.'System.Title')

- **Type:** $type
- **Id:** $Id

### Description
$(ConvertTo-MarkdownText $Fields.'System.Description')

### $($details.Label)
$(ConvertTo-MarkdownText $Fields.($details.Field))

---


"@
}

function Save-MarkdownEntry {
    param([string]$Path, [string]$Entry)

    # .NET APIs ignore the PowerShell location, so resolve the path first
    $fullPath  = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
    $utf8NoBom = New-Object Text.UTF8Encoding($false)

    $directory = Split-Path $fullPath -Parent
    if ($directory -and -not (Test-Path $directory)) {
        New-Item -ItemType Directory -Path $directory | Out-Null
    }

    $exists = (Test-Path $fullPath) -and (Select-String -Path $fullPath -Pattern "^## \[$Id\] " -Quiet)

    if ($exists) {
        $pattern = "(?ms)^## \[$Id\] .*?^---\r?\n(?:\r?\n)?(?=^## \[|\z)"
        # Scriptblock avoids "$" being read as a replacement token
        $updated = [regex]::Replace((Get-Content $fullPath -Raw), $pattern, { $Entry })
        [IO.File]::WriteAllText($fullPath, $updated, $utf8NoBom)
    }
    else {
        [IO.File]::AppendAllText($fullPath, $Entry, $utf8NoBom)
    }
}

$url = "https://dev.azure.com/$Org/$([uri]::EscapeDataString($Project))/_apis/wit/workitems/${Id}?api-version=7.1"
$fields = (Invoke-AzDoApi -Url $url -NotFoundMessage "Work item $Id not found: check org, project, and Id.").fields

Save-MarkdownEntry -Path $OutFile -Entry (New-MarkdownEntry -Fields $fields)

Write-Output "Saved! [$Id] $($fields.'System.Title') -> $OutFile"
