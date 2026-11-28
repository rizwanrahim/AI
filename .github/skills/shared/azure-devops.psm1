# Shared Azure DevOps helpers for skill scripts. Auth and HTTP error mapping live here only.

$ErrorActionPreference = 'Stop'
# Windows PowerShell 5.1 may default to TLS 1.0, which Azure DevOps rejects.
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

function Get-AzDoHeaders {
  if (-not $env:AZDO_PAT) { throw 'AZDO_PAT is not set. Run: $env:AZDO_PAT = "<pat>"' }
  # The leading colon (empty username) is required for PAT Basic auth.
  $token = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$($env:AZDO_PAT)"))
  @{ Authorization = "Basic $token" }
}

function Invoke-AzDoApi {
  param(
    [Parameter(Mandatory)][string]$Url,
    [string]$NotFoundMessage = 'Resource not found: check org, project, and id.'
  )
  $authError = 'Authentication failed: PAT is invalid, expired, or lacks the required scope.'
  try {
    $result = Invoke-RestMethod -Uri $Url -Headers (Get-AzDoHeaders) -Method Get
  } catch {
    $code = $null
    if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
    if ($code -in 401, 203) { throw $authError }
    if ($code -eq 404) { throw $NotFoundMessage }
    throw
  }
  # A bad PAT can return 203 with an HTML sign-in page instead of JSON, which does not throw.
  if ($result -is [string]) { throw $authError }
  $result
}

Export-ModuleMember -Function Get-AzDoHeaders, Invoke-AzDoApi
