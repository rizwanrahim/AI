<#
Shared Azure DevOps helpers. Requires: $env:AZDO_PAT = '<token>'
#>

$ErrorActionPreference = 'Stop'  # module scope only; callers are unaffected

# Azure DevOps rejects TLS 1.0, the PS 5.1 default (adds TLS 1.2 for this process; nothing is removed)
[Net.ServicePointManager]::SecurityProtocol =
    [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

function Get-AzDoHeaders {
    if (-not $env:AZDO_PAT) {
        throw 'AZDO_PAT is not set. Run: $env:AZDO_PAT = "<pat>"'  # message never includes the token
    }

    # PAT auth is Basic auth with an empty username
    $encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(":$($env:AZDO_PAT)"))
    @{ Authorization = "Basic $encoded" }
}

function Invoke-AzDoApi {
    param(
        [Parameter(Mandatory)][string]$Url,
        [string]$NotFoundMessage = 'Resource not found: check org, project, and id.',
        [int]$TimeoutSec = 60,
        [int]$MaxRetries = 2
    )

    $authFailed = 'Authentication failed: PAT is invalid, expired, or lacks the required scope.'
    $headers = Get-AzDoHeaders
    $items = @()
    $result = $null
    $continuation = $null

    do {
        $pageUrl = if ($continuation) { $Url + $(if ($Url.Contains('?')) { '&' } else { '?' }) + 'continuationToken=' + [uri]::EscapeDataString($continuation) } else { $Url }
        $attempt = 0
        $page = $null

        while ($true) {
            try {
                $page = Invoke-WebRequest -Uri $pageUrl -Headers $headers -Method Get -TimeoutSec $TimeoutSec -UseBasicParsing
                break
            }
            catch {
                $status = $null
                if ($_.Exception.Response) { $status = [int]($_.Exception.Response.StatusCode.value__) }

                if ($status -in 401, 203) { throw $authFailed }
                if ($status -eq 403)      { throw 'Access denied: PAT lacks the required scope.' }
                if ($status -eq 404)      { throw $NotFoundMessage }

                # Retry only transient failures (no response, 429, 5xx)
                $transient = (-not $status) -or $status -eq 429 -or $status -ge 500
                if (-not $transient -or $attempt -ge $MaxRetries) { throw }
                $attempt++
                Start-Sleep -Seconds (2 * $attempt)
            }
        }

        # A bad PAT can return an HTML sign-in page instead of JSON
        try { $body = $page.Content | ConvertFrom-Json } catch { throw $authFailed }

        $token = $page.Headers['x-ms-continuationtoken']
        if ($token -is [array]) { $token = $token[0] }
        $continuation = $token

        if ($body.PSObject.Properties['value']) { $items += @($body.value) }
        $result = $body
    } while ($continuation)

    # Merge pages so callers still read .value
    if ($result.PSObject.Properties['value']) { $result.value = $items }
    $result
}

# Finds org/project from the Azure DevOps remote of the git repo in the current directory
function Get-AzDoRepoContext {
    $remotes = @(git config --get-regexp '^remote\..*\.url$' 2>$null) | ForEach-Object { ($_ -split '\s+', 2)[1] }

    foreach ($remote in $remotes) {
        if ($remote -match 'dev\.azure\.com/([^/]+)/([^/]+)/_git/' -or
            $remote -match 'ssh\.dev\.azure\.com:v3/([^/]+)/([^/]+)/' -or
            $remote -match '//([^/.@]+)\.visualstudio\.com/(?:DefaultCollection/)?([^/]+)/_git/') {
            return @{ Org = $Matches[1]; Project = [uri]::UnescapeDataString($Matches[2]) }
        }
    }
    $null
}

Export-ModuleMember -Function Get-AzDoHeaders, Invoke-AzDoApi, Get-AzDoRepoContext
