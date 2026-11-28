# Shared Azure DevOps helpers for skill scripts. Auth and HTTP error mapping live here only.

$ErrorActionPreference = 'Stop' # Stop immediately when a command fails.
# Windows PowerShell 5.1 may default to TLS 1.0, which Azure DevOps rejects.
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 # Ensure TLS 1.2 is enabled for Azure DevOps requests.

function Get-AzDoHeaders { # Create the authentication header for Azure DevOps API requests.
  if (-not $env:AZDO_PAT) { throw 'AZDO_PAT is not set. Run: $env:AZDO_PAT = "<pat>"' } # Require the personal access token.
  # The leading colon (empty username) is required for PAT Basic auth.
  $encodedPat = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$($env:AZDO_PAT)")) # Encode the PAT for Basic authentication.
  @{ Authorization = "Basic $encodedPat" } # Return the authorization header.
}

function Invoke-AzDoApi { # Send an authenticated GET request and translate common API errors.
  param(
    [Parameter(Mandatory)][string]$Url, # API URL to request.
    [string]$NotFoundMessage = 'Resource not found: check org, project, and id.' # Helpful message for missing resources.
  )
  $authenticationErrorMessage = 'Authentication failed: PAT is invalid, expired, or lacks the required scope.' # Describe authentication failures.
  try {
    $response = Invoke-RestMethod -Uri $Url -Headers (Get-AzDoHeaders) -Method Get # Send the authenticated GET request.
  } catch {
    $statusCode = $null # Initialize the response status code.
    if ($_.Exception.Response) { $statusCode = [int]$_.Exception.Response.StatusCode } # Read the HTTP status when available.
    if ($statusCode -in 401, 203) { throw $authenticationErrorMessage } # Report invalid or unauthorized credentials.
    if ($statusCode -eq 404) { throw $NotFoundMessage } # Report a missing Azure DevOps resource.
    throw # Preserve any other request error.
  }
  # A bad PAT can return 203 with an HTML sign-in page instead of JSON, which does not throw.
  if ($response -is [string]) { throw $authenticationErrorMessage } # Treat an HTML sign-in response as an authentication failure.
  $response # Return the parsed API response.
}

Export-ModuleMember -Function Get-AzDoHeaders, Invoke-AzDoApi # Export the helpers used by the skill scripts.
