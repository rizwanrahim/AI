<#
.SYNOPSIS
Lists active and pending (unresolved) comment threads on an Azure DevOps pull request.
.EXAMPLE
.\get-pr-comments.ps1 -Url https://dev.azure.com/myorg/myproject/_git/myrepo/pullrequest/42
#>
param(
    [Parameter(Mandatory)][string]$Url # Pull request URL to inspect.
)

$ErrorActionPreference = 'Stop' # Stop immediately when a command fails.
Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force # Load shared Azure DevOps request helpers.

# Expected: https://dev.azure.com/{org}/{project}/_git/{repo}/pullrequest/{id}
# or legacy https://{org}.visualstudio.com/{project}/_git/{repo}/pullrequest/{id}
if ($Url -match 'dev\.azure\.com/([^/]+)/([^/]+)/_git/([^/]+)/pullrequest/(\d+)') {
    $organizationBaseUrl = "https://dev.azure.com/$($Matches[1])" # Build the base URL for the modern Azure DevOps host.
} elseif ($Url -match '//([^/.]+)\.visualstudio\.com/([^/]+)/_git/([^/]+)/pullrequest/(\d+)') {
    $organizationBaseUrl = "https://$($Matches[1]).visualstudio.com" # Build the base URL for the legacy Azure DevOps host.
} else {
    throw "Unsupported PR URL: $Url" # Reject URLs that do not match a supported format.
}
$projectName = $Matches[2] # Read the project name captured from the URL.
$repositoryName = $Matches[3] # Read the repository name captured from the URL.
$pullRequestId = $Matches[4] # Read the pull request identifier captured from the URL.

$threadsApiUrl = "$organizationBaseUrl/$projectName/_apis/git/repositories/$repositoryName/pullRequests/$pullRequestId/threads?api-version=7.1" # Build the pull request threads API URL.
$commentThreads = (Invoke-AzDoApi -Url $threadsApiUrl -NotFoundMessage "PR $pullRequestId not found: check org, project, repo, and PR id.").value # Fetch the pull request comment threads.

$threadCount = 0 # Count the threads that contain visible, unresolved comments.
foreach ($thread in $commentThreads) { # Inspect each returned comment thread.
    if ($thread.isDeleted -or $thread.status -notin 'active', 'pending') { continue } # Skip deleted or resolved threads.
    $visibleComments = @($thread.comments | Where-Object { $_.commentType -ne 'system' -and -not $_.isDeleted }) # Keep only visible, non-system comments.
    if ($visibleComments.Count -eq 0) { continue } # Skip threads without user comments.
    $threadCount++ # Increment the count of threads to display.
    $threadContext = $thread.threadContext # Read the thread's file and line context.
    $filePath = if ($threadContext) { $threadContext.filePath } else { '(general)' } # Use the file path or mark a general thread.
    if ($threadContext -and $threadContext.rightFileStart) { # Prefer the line location on the updated file.
        $lineNumber = $threadContext.rightFileStart.line # Read the updated-file line number.
    } elseif ($threadContext -and $threadContext.leftFileStart) { # Fall back to the original-file location.
        $lineNumber = $threadContext.leftFileStart.line # Read the original-file line number.
    } else { # Handle threads without line-specific context.
        $lineNumber = '' # Leave the line number blank for general threads.
    }
    Write-Output "[$threadCount] thread $($thread.id) | ${filePath}:$lineNumber" # Print the thread number and location.
    foreach ($comment in $visibleComments) { # Print each visible comment in the thread.
        $commentText = ($comment.content -replace '\s+', ' ').Trim() # Collapse comment whitespace for concise output.
        Write-Output "    $($comment.author.displayName): $commentText" # Print the author's name and comment text.
    }
}
if ($threadCount -eq 0) { Write-Output 'No active comments.' } # Explain when no unresolved comments were found.
