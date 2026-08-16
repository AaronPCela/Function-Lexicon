

<#
.SYNOPSIS
    Retrieves and flattens paginated or single-page data from a REST API.

.DESCRIPTION
    This function wraps API requests to fetch JSON payload lists. It handles authorization
    headers, targets specific JSON root keys automatically, and includes built-in rate limit 
    handling (HTTP 429) with an automatic 10-second retry loop.

.PARAMETER Uri
    The primary base endpoint URL for the API request (e.g., 'https://example.com').
.PARAMETER ApiKey
    Authorization keyword and key (e.g., 'Bearer $env:APIKEY')
.PARAMETER TargetKey
    The name of the JSON dictionary key containing the actual array of objects you want to output
    (e.g., 'assets', 'users').

.PARAMETER WithPages
    A switch flag to toggle pagination. When present, the function automatically queries the metadata 
    to determine total pages and loops through them sequentially. When omitted, it requests the base URL exactly once.

.PARAMETER Headers
    A custom hashtable for HTTP request headers. By default, it must be added as a parameter or as the default value.
    The nested function must have the default value applied before use.

.EXAMPLE
    Get-ApiObjectList -Uri "https://example.com" -TargetKey "assets" -WithPages
    Queries the asset endpoint, dynamically figures out the page count, and extracts all assets.

.EXAMPLE
    Get-ApiObjectList -Uri "https://example.com" -TargetKey "customers"
    Fetches only the single root page of active customers without cycling additional pages.

.NOTES
    Author: Aaron Portillo
    Date: August 15th, 2026
#>
Function Get-ApiObjectList {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $True)]
        [String]$Uri,
        [Parameter(Mandatory = $True)]
        [String]$ApiKey,
        [Parameter(Mandatory = $True)]
        [String]$TargetKey,
		[Switch]$WithPages,
        [PSObject]$Headers = @{
            "Authorization" = "$ApiKey"
            "Accept"        = "application/json"
        }
    )

    Begin {
        if ($WithPages) {
            Function Get-TotalPages {
                [CmdletBinding()]
                param (
                    [Parameter(Mandatory = $True)]
                    [Uri]$Uri,
                    [String]$Method = "Get",
                    [PSObject]$Headers = @{
                        "Authorization" = "$ApiKey"
                        "Accept"        = "application/json"
                    }
                )

                Process {
                    try {
                        $WebResponse = Invoke-RestMethod `
                            -Uri $Uri `
                            -Headers $Headers `
                            -Method $Method `
                            -ErrorAction Stop

                        $WebResponse.meta.total_pages
                    }
                    catch {
                        if ($_.Exception.Response.StatusCode.value__ -eq 429) {
                            Write-Warning "Rate limited when getting total pages. Waiting 10s..."
                            Start-Sleep -Seconds 10
                            $Page--
                        }
                        else {
                            throw $_
                        }
                    }
                }
            }

            $Pages = Get-TotalPages -Uri $Uri
        }

        $Pages = 1
    }

    Process {
        for ($Page = 1; $Page -le $Pages; $Page++) {
            if ($WithPages) {
                $PageUri = $Uri + "?page=$Page"
            } else {
                $PageUri = $Uri
            }

            try {
				Start-Sleep -Milliseconds 200
				
                $WebResponse = Invoke-RestMethod `
                    -Uri $PageUri `
                    -Headers $Headers `
                    -Method "Get" `
                    -ErrorAction Stop

                $WebResponse.$TargetKey
            }
            catch {
                if ($_.Exception.Response.StatusCode.value__ -eq 429) {
                    Write-Warning "Rate limited on page $Page. Waiting 10s..."
                    Start-Sleep -Seconds 10
                    $Page--
                }
                else {
                    throw $_
                }
            }
        }
    }
}

