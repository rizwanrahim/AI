<#
Lists active/pending comment threads on an Azure DevOps pull request.
Usage: .\get-pr-comments.ps1 -Url https://dev.azure.com/myorg/myproject/_git/myrepo/pullrequest/42
Also supports https://{org}.visualstudio.com/{project}/_git/{repo}/pullrequest/{id}
#>
param(
    [Parameter(Mandatory)][string]$Url
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force

if ($Url -match 'dev\.azure\.com/([^/]+)/([^/]+)/_git/([^/]+)/pullrequest/(\d+)') {
    $baseUrl = "https://dev.azure.com/$($Matches[1])"
}
elseif ($Url -match '//([^/.]+)\.visualstudio\.com/([^/]+)/_git/([^/]+)/pullrequest/(\d+)') {
    $baseUrl = "https://$($Matches[1]).visualstudio.com"
}
else {
    throw "Unsupported PR URL: $Url"
}
$project, $repo, $prId = $Matches[2], $Matches[3], $Matches[4]

$threadsUrl = "$baseUrl/$project/_apis/git/repositories/$repo/pullRequests/$prId/threads?api-version=7.1"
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
        if     ($context.rightFileStart) { $line = $context.rightFileStart.line }
        elseif ($context.leftFileStart)  { $line = $context.leftFileStart.line }
    }

    $shown++
    Write-Output "[$shown] thread $($thread.id) | ${file}:$line"
    foreach ($comment in $comments) {
        $text = ($comment.content -replace '\s+', ' ').Trim()
        Write-Output "    $($comment.author.displayName): $text"
    }
}

if ($shown -eq 0) { Write-Output 'No active comments.' }
