<#
.SYNOPSIS
Lists active and pending (unresolved) comment threads on an Azure DevOps pull request.

.PARAMETER Url
Pull request URL. Both formats are supported:
    https://dev.azure.com/{org}/{project}/_git/{repo}/pullrequest/{id}
    https://{org}.visualstudio.com/{project}/_git/{repo}/pullrequest/{id}

.EXAMPLE
.\get-pr-comments.ps1 -Url https://dev.azure.com/myorg/myproject/_git/myrepo/pullrequest/42
#>
param(
    [Parameter(Mandatory)][string]$Url
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force

# Only threads with one of these statuses are shown.
$UnresolvedStatuses = 'active', 'pending'


# ---------------------------------------------------------------- Helpers ---

function Get-PullRequestInfo {
    <# Splits a PR URL into base URL, project, repository and PR id. #>
    param([string]$PrUrl)

    $modernPattern = 'dev\.azure\.com/([^/]+)/([^/]+)/_git/([^/]+)/pullrequest/(\d+)'
    $legacyPattern = '//([^/.]+)\.visualstudio\.com/([^/]+)/_git/([^/]+)/pullrequest/(\d+)'

    if ($PrUrl -match $modernPattern) {
        $baseUrl = "https://dev.azure.com/$($Matches[1])"
    }
    elseif ($PrUrl -match $legacyPattern) {
        $baseUrl = "https://$($Matches[1]).visualstudio.com"
    }
    else {
        throw "Unsupported PR URL: $PrUrl"
    }

    [pscustomobject]@{
        BaseUrl     = $baseUrl
        Project     = $Matches[2]
        Repository  = $Matches[3]
        PullRequest = $Matches[4]
    }
}

function Get-ThreadLocation {
    <# Returns the file path and line number a thread is attached to. #>
    param($Thread)

    $context = $Thread.threadContext
    if (-not $context) {
        return [pscustomobject]@{ FilePath = '(general)'; Line = '' }
    }

    # Prefer the line in the updated file; fall back to the original file.
    $line = ''
    if     ($context.rightFileStart) { $line = $context.rightFileStart.line }
    elseif ($context.leftFileStart)  { $line = $context.leftFileStart.line }

    [pscustomobject]@{ FilePath = $context.filePath; Line = $line }
}

function Get-VisibleComments {
    <# Returns real user comments, skipping system messages and deleted ones. #>
    param($Thread)

    @($Thread.comments | Where-Object { $_.commentType -ne 'system' -and -not $_.isDeleted })
}

function Write-Thread {
    <# Prints one thread: a header line, then each comment indented. #>
    param($Number, $Thread, $Comments)

    $location = Get-ThreadLocation $Thread
    Write-Output "[$Number] thread $($Thread.id) | $($location.FilePath):$($location.Line)"

    foreach ($comment in $Comments) {
        $text = ($comment.content -replace '\s+', ' ').Trim()   # Flatten to a single line.
        Write-Output "    $($comment.author.displayName): $text"
    }
}


# ------------------------------------------------------------------- Main ---

$pr = Get-PullRequestInfo $Url

$threadsUrl = "$($pr.BaseUrl)/$($pr.Project)/_apis/git/repositories/$($pr.Repository)" +
              "/pullRequests/$($pr.PullRequest)/threads?api-version=7.1"

$threads = (Invoke-AzDoApi -Url $threadsUrl `
    -NotFoundMessage "PR $($pr.PullRequest) not found: check org, project, repo, and PR id.").value

$shown = 0
foreach ($thread in $threads) {
    if ($thread.isDeleted -or $thread.status -notin $UnresolvedStatuses) { continue }

    $comments = Get-VisibleComments $thread
    if ($comments.Count -eq 0) { continue }

    $shown++
    Write-Thread -Number $shown -Thread $thread -Comments $comments
}

if ($shown -eq 0) { Write-Output 'No active comments.' }
