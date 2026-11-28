<#
.SYNOPSIS
Fetches an Azure DevOps story/bug and stores it in a Markdown file.
.EXAMPLE
.\get-azure-workitem.ps1 -Org myorg -Project myproject -Id 12345 -OutFile C:\notes\work-items.md
#>
param(
  [Parameter(Mandatory)][string]$Org, # Azure DevOps organization name.
  [Parameter(Mandatory)][string]$Project, # Azure DevOps project name.
  [Parameter(Mandatory)][int]$Id, # Work item identifier.
  [Parameter(Mandatory)][string]$OutFile # Markdown output file path.
)

$ErrorActionPreference = 'Stop' # Stop immediately when a command fails.

function ConvertTo-Md([string]$html) { # Convert Azure DevOps HTML fields into Markdown-friendly text.
  if ([string]::IsNullOrWhiteSpace($html)) { return "_None provided._" } # Provide a readable placeholder for empty fields.
  $text = $html # Start with the original HTML content.
  $text = $text -replace '(?i)<br\s*/?>', "`n" # Convert HTML line breaks into newlines.
  $text = $text -replace '(?i)</(p|div|h\d|tr)>', "`n" # Add newlines after block elements.
  $text = $text -replace '(?i)<li[^>]*>', "- " # Turn list item openings into Markdown bullets.
  $text = $text -replace '(?i)</li>', "`n" # Add a newline after each list item.
  $text = $text -replace '<[^>]+>', '' # Remove remaining HTML tags.
  $text = [System.Net.WebUtility]::HtmlDecode($text) # Decode HTML entities into readable characters.
  $text = $text -replace "`n{3,}", "`n`n" # Reduce runs of blank lines.
  return $text.Trim() # Remove whitespace around the converted field.
}

Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force # Load shared Azure DevOps request helpers.

$url = "https://dev.azure.com/$Org/$([uri]::EscapeDataString($Project))/_apis/wit/workitems/${Id}?api-version=7.1" # Build the work item API URL.
$workItemFields = (Invoke-AzDoApi -Url $url -NotFoundMessage "Work item $Id not found: check org, project, and Id.").fields # Fetch the work item fields.

$workItemType = $workItemFields.'System.WorkItemType' # Read the work item's type.
if ($workItemType -eq 'Bug') { # Select the appropriate details field for bugs.
  $label = 'Repro Steps' # Label bug-specific details.
  $body = $workItemFields.'Microsoft.VSTS.TCM.ReproSteps' # Read the bug's reproduction steps.
} else { # Use acceptance criteria for all other work item types.
  $label = 'Acceptance Criteria' # Label the acceptance criteria section.
  $body = $workItemFields.'Microsoft.VSTS.Common.AcceptanceCriteria' # Read the work item's acceptance criteria.
}

# Build the Markdown entry using the selected work item fields.
$entry = @"
## [$Id] $($workItemFields.'System.Title')

- **Type:** $workItemType
- **Id:** $Id

### Description
$(ConvertTo-Md $workItemFields.'System.Description')

### $label
$(ConvertTo-Md $body)

---

"@

# .NET file APIs resolve relative paths against the process directory, not the PowerShell location.
$fullOutputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutFile) # Resolve the output path for .NET file APIs.
$utf8Encoding = New-Object Text.UTF8Encoding($false) # Prepare UTF-8 encoding without a byte-order mark.
$outputDirectory = Split-Path $fullOutputPath -Parent # Find the output file's parent directory.
if ($outputDirectory -and -not (Test-Path $outputDirectory)) { # Create the output directory when it is missing.
  New-Item -ItemType Directory -Path $outputDirectory | Out-Null # Create the directory without printing its object.
}

if ((Test-Path $OutFile) -and (Select-String -Path $OutFile -Pattern "^## \[$Id\] " -Quiet)) { # Check whether this work item already has an entry.
  $existingContent = Get-Content $OutFile -Raw # Read the current Markdown document.
  $updatedContent = [regex]::Replace($existingContent, "(?ms)^## \[$Id\] .*?^---\r?\n(?:\r?\n)?(?=^## \[|\z)", { $entry }) # Replace the existing work item section.
  [IO.File]::WriteAllText($fullOutputPath, $updatedContent, $utf8Encoding) # Save the updated document with UTF-8 encoding.
} else {
  [IO.File]::AppendAllText($fullOutputPath, $entry, $utf8Encoding) # Append the new work item section to the document.
}

Write-Output "Saved! [$Id] $($workItemFields.'System.Title') -> $OutFile" # Report where the work item was saved.

