<#
Lists active comment threads on an Azure DevOps pull request (pending threads are also shown).
Usage: .\get-pr-comments.ps1 -Url https://dev.azure.com/myorg/myproject/_git/myrepo/pullrequest/42
#>
param(
    [Parameter(Mandatory)][string]$Url
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force

if ($Url -notmatch 'dev\.azure\.com/([^/]+)/([^/]+)/_git/([^/]+)/pullrequest/(\d+)') { throw "Unsupported PR URL: $Url" }
$org, $project, $repo, $prId = $Matches[1], $Matches[2], $Matches[3], $Matches[4]

$threadsUrl = "https://dev.azure.com/$org/$project/_apis/git/repositories/$repo/pullRequests/$prId/threads?api-version=7.1"
$threads = (Invoke-AzDoApi -Url $threadsUrl -NotFoundMessage "PR $prId not found: check org, project, repo, and PR id.").value

$shown = 0
foreach ($thread in $threads) {
    if ($thread.isDeleted -or $thread.status -notin 'active', 'pending') { continue }

    # Skip system and deleted comments
    $comments = @($thread.comments | Where-Object { $_.commentType -ne 'system' -and -not $_.isDeleted })
    if ($comments.Count -eq 0) { continue }

    # Prefer the updated file's line, fall back to the original
    $file, $line = '(general)', ''
    $context = $thread.threadContext
    if ($context) {
        $file = $context.filePath
        $start = if ($context.rightFileStart) { $context.rightFileStart.line } elseif ($context.leftFileStart) { $context.leftFileStart.line }
        $end   = if ($context.rightFileEnd)   { $context.rightFileEnd.line }   elseif ($context.leftFileEnd)   { $context.leftFileEnd.line }
        $line = if ($end -and $end -ne $start) { "$start-$end" } else { "$start" }
    }

    $shown++
    Write-Output "[$shown] thread $($thread.id) | ${file}:$line"
    foreach ($comment in $comments) {
        $text = ($comment.content -replace '\s+', ' ').Trim()
        Write-Output "    $($comment.author.displayName): $text"
    }
}

if ($shown -eq 0) { Write-Output 'No active comments.' }
