<#
Lists active comment threads on an Azure DevOps pull request (pending threads are also shown), one line per comment: <user>: <filename> - <comment>.
Usage: .\get-pr-comments.ps1 -Url https://dev.azure.com/myorg/myproject/_git/myrepo/pullrequest/42
#>
param(
    [Parameter(Mandatory)][string]$Url
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'azure-devops.psm1') -Force

if ($Url -notmatch 'dev\.azure\.com/([^/]+)/([^/]+)/_git/([^/]+)/pullrequest/(\d+)') { throw "Unsupported PR URL: $Url" }
$org, $project, $repo, $prId = $Matches[1], [uri]::UnescapeDataString($Matches[2]), [uri]::UnescapeDataString($Matches[3]), $Matches[4]

$threadsUrl = "https://dev.azure.com/$([uri]::EscapeDataString($org))/$([uri]::EscapeDataString($project))/_apis/git/repositories/$([uri]::EscapeDataString($repo))/pullRequests/$prId/threads?api-version=7.1"
$threads = (Invoke-AzDoApi -Url $threadsUrl -NotFoundMessage "PR $prId not found: check org, project, repo, and PR id.").value

$shown = 0
foreach ($thread in $threads) {
    if ($thread.isDeleted -or $thread.status -notin 'active', 'pending') { continue }

    # Skip system and deleted comments
    $comments = @($thread.comments | Where-Object { $_.commentType -ne 'system' -and -not $_.isDeleted })
    if ($comments.Count -eq 0) { continue }

    $file = '(general)'
    if ($thread.threadContext -and $thread.threadContext.filePath) { $file = Split-Path $thread.threadContext.filePath -Leaf }

    foreach ($comment in $comments) {
        $shown++
        $text = ($comment.content -replace '\s+', ' ').Trim()
        Write-Output "$($comment.author.displayName): $file - $text"
    }
}

if ($shown -eq 0) { Write-Output 'No active comments.' }
else { Write-Output "Found $shown active comments. Say `"resolve them`" to start." }
