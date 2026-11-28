<#
Shared Azure DevOps helpers. Requires: $env:AZDO_PAT = '<token>'
#>

$ErrorActionPreference = 'Stop'

# Azure DevOps rejects TLS 1.0, the PS 5.1 default
[Net.ServicePointManager]::SecurityProtocol =
    [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

function Get-AzDoHeaders {
    if (-not $env:AZDO_PAT) {
        throw 'AZDO_PAT is not set. Run: $env:AZDO_PAT = "<pat>"'  # message never includes the token
    }

    # PAT auth is Basic auth with an empty username
    $encoded = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$($env:AZDO_PAT)"))
    @{ Authorization = "Basic $encoded" }
}

function Invoke-AzDoApi {
    param(
        [Parameter(Mandatory)][string]$Url,
        [string]$NotFoundMessage = 'Resource not found: check org, project, and id.'
    )

    $authFailed = 'Authentication failed: PAT is invalid, expired, or lacks the required scope.'

    try {
        $response = Invoke-RestMethod -Uri $Url -Headers (Get-AzDoHeaders) -Method Get
    }
    catch {
        $status = $null
        if ($_.Exception.Response) { $status = [int]($_.Exception.Response.StatusCode.value__) }

        if ($status -in 401, 203) { throw $authFailed }
        if ($status -eq 403)      { throw 'Access denied: PAT lacks the required scope.' }
        if ($status -eq 404)      { throw $NotFoundMessage }
        throw
    }

    # A bad PAT can return an HTML sign-in page instead of JSON
    if ($response -is [string]) { throw $authFailed }

    $response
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
