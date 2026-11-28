<#
.SYNOPSIS
Lists active (unresolved) comment threads on an Azure DevOps pull request.
.EXAMPLE
.\get-pr-comments.ps1 -Url https://dev.azure.com/myorg/myproject/_git/myrepo/pullrequest/42
#>
param(
    [Parameter(Mandatory)][string]$Url
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..\shared\azure-devops.psm1') -Force

# Expected: https://dev.azure.com/{org}/{project}/_git/{repo}/pullrequest/{id}
if ($Url -notmatch 'dev\.azure\.com/([^/]+)/([^/]+)/_git/([^/]+)/pullrequest/(\d+)') {
    throw "Unsupported PR URL: $Url"
}
$org, $project, $repo, $id = $Matches[1], $Matches[2], $Matches[3], $Matches[4]

$api = "https://dev.azure.com/$org/$project/_apis/git/repositories/$repo/pullRequests/$id/threads?api-version=7.1"
$threads = (Invoke-AzDoApi -Url $api -NotFoundMessage "PR $id not found: check org, project, repo, and PR id.").value

$n = 0
foreach ($t in $threads) {
    if ($t.isDeleted -or $t.status -ne 'active') { continue }
    $comments = @($t.comments | Where-Object { $_.commentType -ne 'system' -and -not $_.isDeleted })
    if ($comments.Count -eq 0) { continue }
    $n++
    $ctx = $t.threadContext
    $file = if ($ctx) { $ctx.filePath } else { '(general)' }
    $line = if ($ctx -and $ctx.rightFileStart) { $ctx.rightFileStart.line }
            elseif ($ctx -and $ctx.leftFileStart) { $ctx.leftFileStart.line } else { '' }
    Write-Output "[$n] thread $($t.id) | ${file}:$line"
    foreach ($c in $comments) {
        $text = ($c.content -replace '\s+', ' ').Trim()
        Write-Output "    $($c.author.displayName): $text"
    }
}
if ($n -eq 0) { Write-Output 'No active comments.' }
