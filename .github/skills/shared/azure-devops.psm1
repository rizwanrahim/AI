<#
.SYNOPSIS
Shared Azure DevOps helpers used by the skill scripts.

.DESCRIPTION
Authentication and HTTP error handling live here and nowhere else, so every
script reports problems the same way.

Requires the AZDO_PAT environment variable:
    $env:AZDO_PAT = '<your personal access token>'
#>

$ErrorActionPreference = 'Stop'

# Windows PowerShell 5.1 may default to TLS 1.0, which Azure DevOps rejects.
[Net.ServicePointManager]::SecurityProtocol =
    [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12


function Get-AzDoHeaders {
    <# Builds the Authorization header for Azure DevOps requests. #>

    if (-not $env:AZDO_PAT) {
        throw 'AZDO_PAT is not set. Run: $env:AZDO_PAT = "<pat>"'
    }

    # PAT auth is Basic auth with an EMPTY username, hence the leading colon.
    $bytes   = [Text.Encoding]::ASCII.GetBytes(":$($env:AZDO_PAT)")
    $encoded = [Convert]::ToBase64String($bytes)

    @{ Authorization = "Basic $encoded" }
}


function Invoke-AzDoApi {
    <#
    .SYNOPSIS
    Sends an authenticated GET request and turns common failures into clear messages.

    .PARAMETER Url
    Full API URL to request.

    .PARAMETER NotFoundMessage
    Message to show on HTTP 404. Pass something specific to the caller.
    #>
    param(
        [Parameter(Mandatory)][string]$Url,
        [string]$NotFoundMessage = 'Resource not found: check org, project, and id.'
    )

    $authFailedMessage = 'Authentication failed: PAT is invalid, expired, or lacks the required scope.'

    try {
        $response = Invoke-RestMethod -Uri $Url -Headers (Get-AzDoHeaders) -Method Get
    }
    catch {
        $statusCode = $null
        if ($_.Exception.Response) { $statusCode = [int]$_.Exception.Response.StatusCode }

        if ($statusCode -in 401, 203) { throw $authFailedMessage }
        if ($statusCode -eq 404)      { throw $NotFoundMessage }
        throw   # Anything else: pass the original error through untouched.
    }

    # A bad PAT can return 203 with an HTML sign-in page instead of JSON.
    # That does not throw, so detect it by the response being a string.
    if ($response -is [string]) { throw $authFailedMessage }

    $response
}


Export-ModuleMember -Function Get-AzDoHeaders, Invoke-AzDoApi
