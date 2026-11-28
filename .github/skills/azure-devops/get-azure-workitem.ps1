<#
.SYNOPSIS
Fetches an Azure DevOps story/bug and stores it in a Markdown file.

.DESCRIPTION
If the work item already has an entry in the file, that entry is replaced.
Otherwise a new entry is appended.

.EXAMPLE
.\get-azure-workitem.ps1 -Org myorg -Project myproject -Id 12345 -OutFile C:\notes\work-items.md
#>
param(
    [Parameter(Mandatory)][string]$Org,       # Azure DevOps organization name.
    [Parameter(Mandatory)][string]$Project,   # Azure DevOps project name.
    [Parameter(Mandatory)][int]$Id,           # Work item id.
    [Parameter(Mandatory)][string]$OutFile    # Markdown file to write to.
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force


# ----------------------------------------------------------- Configuration ---

# Which extra section to show for each work item type.
# To support another type, add a line here.
$DetailsByType = @{
    Bug = @{ Label = 'Repro Steps'; Field = 'Microsoft.VSTS.TCM.ReproSteps' }
}
$DefaultDetails = @{ Label = 'Acceptance Criteria'; Field = 'Microsoft.VSTS.Common.AcceptanceCriteria' }


# ----------------------------------------------------------------- Helpers ---

function ConvertTo-MarkdownText {
    <# Converts the HTML Azure DevOps stores in rich-text fields into plain Markdown-friendly text. #>
    param([string]$Html)

    if ([string]::IsNullOrWhiteSpace($Html)) { return '_None provided._' }

    $text = $Html
    $text = $text -replace '(?i)<br\s*/?>',          "`n"     # Line breaks.
    $text = $text -replace '(?i)</(p|div|h\d|tr)>',  "`n"     # End of block elements.
    $text = $text -replace '(?i)<li[^>]*>',          '- '     # List items become bullets.
    $text = $text -replace '(?i)</li>',              "`n"
    $text = $text -replace '<[^>]+>',                ''       # Drop any remaining tags.
    $text = [System.Net.WebUtility]::HtmlDecode($text)        # &amp; -> & etc.
    $text = $text -replace "`n{3,}",                 "`n`n"   # Collapse long runs of blank lines.

    $text.Trim()
}

function Get-WorkItemFields {
    <# Downloads the work item and returns its fields. #>
    $url = "https://dev.azure.com/$Org/$([uri]::EscapeDataString($Project))" +
           "/_apis/wit/workitems/${Id}?api-version=7.1"

    (Invoke-AzDoApi -Url $url `
        -NotFoundMessage "Work item $Id not found: check org, project, and Id.").fields
}

function New-MarkdownEntry {
    <# Builds the Markdown section for one work item. #>
    param($Fields)

    $type    = $Fields.'System.WorkItemType'
    $details = if ($DetailsByType.ContainsKey($type)) { $DetailsByType[$type] } else { $DefaultDetails }

    # The closing "@ must stay at the very start of its line.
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
    <# Replaces this work item's entry in the file, or appends it if it is new. #>
    param([string]$Path, [string]$Entry)

    # .NET file APIs resolve relative paths against the process directory,
    # not the current PowerShell location, so resolve the path ourselves.
    $fullPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
    $utf8NoBom = New-Object Text.UTF8Encoding($false)

    $directory = Split-Path $fullPath -Parent
    if ($directory -and -not (Test-Path $directory)) {
        New-Item -ItemType Directory -Path $directory | Out-Null
    }

    $entryHeading = "^## \[$Id\] "
    $alreadyThere = (Test-Path $fullPath) -and (Select-String -Path $fullPath -Pattern $entryHeading -Quiet)

    if ($alreadyThere) {
        # Match from this entry's heading up to its closing "---" line.
        $entryPattern = "(?ms)^## \[$Id\] .*?^---\r?\n(?:\r?\n)?(?=^## \[|\z)"
        $content = Get-Content $fullPath -Raw

        # A scriptblock is used so "$" in the entry text is not treated as a regex replacement token.
        $updated = [regex]::Replace($content, $entryPattern, { $Entry })
        [IO.File]::WriteAllText($fullPath, $updated, $utf8NoBom)
    }
    else {
        [IO.File]::AppendAllText($fullPath, $Entry, $utf8NoBom)
    }
}


# -------------------------------------------------------------------- Main ---

$fields = Get-WorkItemFields
$entry  = New-MarkdownEntry -Fields $fields
Save-MarkdownEntry -Path $OutFile -Entry $entry

Write-Output "Saved! [$Id] $($fields.'System.Title') -> $OutFile"
