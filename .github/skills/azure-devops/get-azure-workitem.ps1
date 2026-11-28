<#
Saves an Azure DevOps story/bug to a Markdown file (replaces existing entry).
Usage: .\get-azure-workitem.ps1 -Id 12345 -OutFile C:\notes\items.md   (Org/Project default to the repo's Azure DevOps git remote)
   or: .\get-azure-workitem.ps1 -Org myorg -Project myproject -Id 12345 -OutFile C:\notes\items.md
   or: .\get-azure-workitem.ps1 -Url https://dev.azure.com/myorg/myproject/_workitems/edit/12345 -OutFile C:\notes\items.md
Auth: PAT from env var AZDO_PAT (never printed).
#>
[CmdletBinding(DefaultParameterSetName = 'Parts')]
param(
    [Parameter(ParameterSetName = 'Parts')][string]$Org,
    [Parameter(ParameterSetName = 'Parts')][string]$Project,
    [Parameter(Mandatory, ParameterSetName = 'Parts')][int]$Id,
    [Parameter(Mandatory, ParameterSetName = 'Url')][string]$Url,
    [Parameter(Mandatory)][string]$OutFile
)

$ErrorActionPreference = 'Stop'

if ($PSCmdlet.ParameterSetName -eq 'Url') {
    if ($Url -notmatch 'dev\.azure\.com/([^/]+)/([^/]+)/_workitems/edit/(\d+)') { throw "Unsupported work item URL: $Url" }
    $Org, $Project, $Id = $Matches[1], [uri]::UnescapeDataString($Matches[2]), [int]$Matches[3]
}
Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force

if (-not $Org -or -not $Project) {
    $context = Get-AzDoRepoContext
    if (-not $context) { throw 'Org/Project not provided and no Azure DevOps git remote found. Pass -Org and -Project or -Url.' }
    if (-not $Org) { $Org = $context.Org }
    if (-not $Project) { $Project = $context.Project }
}

# Extra section per work item type
$DetailsByType = @{
    Bug = @{ Label = 'Repro Steps'; Field = 'Microsoft.VSTS.TCM.ReproSteps' }
}
$DefaultDetails = @{ Label = 'Acceptance Criteria'; Field = 'Microsoft.VSTS.Common.AcceptanceCriteria' }

function ConvertTo-MarkdownText {
    param([string]$Html)

    if ([string]::IsNullOrWhiteSpace($Html)) { return '_None provided._' }

    $text = $Html
    $text = $text -replace '(?is)<pre[^>]*>(.*?)</pre>', "`n```````n`$1`n```````n"
    $text = $text -replace '(?is)<a\s[^>]*href="([^"]*)"[^>]*>(.*?)</a>', '[$2]($1)'
    $text = $text -replace '(?i)</?code[^>]*>', '`'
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
- **State:** $($Fields.'System.State')
- **Area:** $($Fields.'System.AreaPath')
- **Iteration:** $($Fields.'System.IterationPath')
- **Tags:** $($Fields.'System.Tags')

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

    $exists = (Test-Path $fullPath) -and (Select-String -Path $fullPath -Pattern "^## \[$([regex]::Escape($Id))\] " -Quiet)

    if ($exists) {
        # Entries end with a "---" line; refuse to rewrite if this one has no terminator
        $pattern = "(?ms)^## \[$([regex]::Escape($Id))\] .*?^---\r?\n(?:\r?\n)?(?=^## \[|\z)"
        $current = Get-Content $fullPath -Raw
        $match = [regex]::Match($current, $pattern)
        if (-not $match.Success -or ([regex]::Matches($match.Value, '(?m)^## \[')).Count -gt 1) {
            throw "Entry [$Id] in $fullPath has no closing '---' line. Fix the file and retry."
        }
        # Scriptblock avoids "$" being read as a replacement token
        $updated = [regex]::Replace($current, $pattern, { $Entry })
        [IO.File]::WriteAllText($fullPath, $updated, $utf8NoBom)
    }
    else {
        [IO.File]::AppendAllText($fullPath, $Entry, $utf8NoBom)
    }
}

$url = "https://dev.azure.com/$([uri]::EscapeDataString($Org))/$([uri]::EscapeDataString($Project))/_apis/wit/workitems/${Id}?api-version=7.1"
$fields = (Invoke-AzDoApi -Url $url -NotFoundMessage "Work item $Id not found: check org, project, and Id.").fields

Save-MarkdownEntry -Path $OutFile -Entry (New-MarkdownEntry -Fields $fields)

Write-Output "Saved! [$Id] $($fields.'System.Title') -> $OutFile"
