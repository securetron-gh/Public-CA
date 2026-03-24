<#
    Author: Munis Badar
    Company: Securetron Inc.
    Description: DigiCert CertCentral PowerShell Module
    
    Website: https://securetron.net
    For support contact us at: support@securetron.net or submit a request via https://securetron.net

    Instructions: Save the module at C:\Program Files\WindowsPowerShell\Modules\CertCentral\CertCentral.psm1
#>

# ============================
#  CORE CONFIG & API WRAPPER
# ============================

$script:CertCentralConfig = [ordered]@{
    ApiKey  = $null
    BaseUrl = "https://www.digicert.com/services/v2"
}

function Set-CCConfig {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ApiKey,

        [string]$BaseUrl = "https://www.digicert.com/services/v2"
    )

    $script:CertCentralConfig.ApiKey  = $ApiKey
    $script:CertCentralConfig.BaseUrl = $BaseUrl
}

function Get-CCConfig {
    [pscustomobject]$script:CertCentralConfig
}

function Invoke-CCRequest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateSet("GET","POST","PUT","DELETE")]
        [string]$Method,

        [Parameter(Mandatory)]
        [string]$Path,

        [hashtable]$Query,
        $Body
    )

    if (-not $script:CertCentralConfig.ApiKey) {
        throw "API key not set. Use Set-CCConfig first."
    }

    $headers = @{
        "X-DC-DEVKEY" = $script:CertCentralConfig.ApiKey
        "Content-Type" = "application/json"
    }

    $uriBuilder = [System.UriBuilder]::new($script:CertCentralConfig.BaseUrl + $Path)

    if ($Query) {
        $uriBuilder.Query = ($Query.GetEnumerator() | ForEach-Object {
            [System.Uri]::EscapeDataString($_.Key) + "=" + [System.Uri]::EscapeDataString([string]$_.Value)
        }) -join "&"
    }

    $params = @{
        Method  = $Method
        Uri     = $uriBuilder.Uri.AbsoluteUri
        Headers = $headers
    }

    if ($Body) {
        $params.Body = ($Body | ConvertTo-Json -Depth 10)
    }

    Write-Verbose "[$Method] $($uriBuilder.Uri.AbsoluteUri)"

    Invoke-RestMethod @params
}

# ============================
#  USERS
# ============================

function Get-CCUsers {
    [CmdletBinding()]
    param(
        [int]$Limit = 1000
    )

    $offset = 0
    $all = @()

    do {
        $resp = Invoke-CCRequest -Method GET -Path "/user" -Query @{ limit = $Limit; offset = $offset }
        $batch = $resp.users

        if ($batch) {
            $all += $batch
            $offset += $Limit
        }
    } while ($batch.Count -eq $Limit)

    $all
}

function Get-CCUserDetail {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [int]$UserId
    )

    process {
        Invoke-CCRequest -Method GET -Path "/user/$UserId"
    }
}

# ============================
#  ORGANIZATIONS
# ============================

function Get-CCOrganizations {
    [CmdletBinding()]
    param(
        [int]$Limit = 1000
    )

    $offset = 0
    $all = @()

    do {
        $resp = Invoke-CCRequest -Method GET -Path "/organization" -Query @{ limit = $Limit; offset = $offset }
        $batch = $resp.organizations

        if ($batch) {
            $all += $batch
            $offset += $Limit
        }
    } while ($batch.Count -eq $Limit)

    $all
}

function Get-CCOrganizationDetail {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [int]$OrgId
    )

    process {
        Invoke-CCRequest -Method GET -Path "/organization/$OrgId"
    }
}

# ============================
#  DOMAINS
# ============================

function Get-CCDomains {
    [CmdletBinding()]
    param(
        [int]$Limit = 1000
    )

    $offset = 0
    $all = @()

    do {
        $resp = Invoke-CCRequest -Method GET -Path "/domain" -Query @{ limit = $Limit; offset = $offset }
        $batch = $resp.domains

        if ($batch) {
            $all += $batch
            $offset += $Limit
        }
    } while ($batch.Count -eq $Limit)

    $all
}

function Get-CCDomainDetail {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [int]$DomainId
    )

    process {
        Invoke-CCRequest -Method GET -Path "/domain/$DomainId"
    }
}

# ============================
#  CONTAINERS
# ============================

function Get-CCContainers {
    [CmdletBinding()]
    param(
        [int]$Limit = 1000
    )

    $offset = 0
    $all = @()

    do {
        $resp = Invoke-CCRequest -Method GET -Path "/container" -Query @{ limit = $Limit; offset = $offset }
        $batch = $resp.containers

        if ($batch) {
            $all += $batch
            $offset += $Limit
        }
    } while ($batch.Count -eq $Limit)

    $all
}

# ============================
#  PRODUCTS
# ============================

function Get-CCProducts {
    Invoke-CCRequest -Method GET -Path "/product"
}

# ============================
#  ORDERS & CERTIFICATES
# ============================

function Get-CCOrders {
    [CmdletBinding()]
    param(
        [int]$Limit = 1000
    )

    $offset = 0
    $all = @()

    do {
        $resp = Invoke-CCRequest -Method GET -Path "/order/certificate" -Query @{ limit = $Limit; offset = $offset }
        $batch = $resp.orders

        if ($batch) {
            $all += $batch
            $offset += $Limit
        }
    } while ($batch.Count -eq $Limit)

    $all
}

function Get-CCOrderDetail {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [int]$OrderId
    )

    process {
        Invoke-CCRequest -Method GET -Path "/order/certificate/$OrderId"
    }
}

function Get-CCCertificatesFromOrders {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline)]
        $Order
    )

    process {
        if ($Order.certificate -and $Order.certificate.id) {
            [pscustomobject]@{
                OrderId     = $Order.id
                Certificate = $Order.certificate
            }
        }
    }
}

# ============================
#  SNAPSHOT BUILDER
# ============================

function Get-CCSnapshot {
    [CmdletBinding()]
    param(
        [switch]$IncludeDetails
    )

    Write-Verbose "Collecting users..."
    $users = Get-CCUsers

    $userDetails = if ($IncludeDetails) {
    $users |
        Where-Object { $_.id -gt 0 } |
        Select-Object -ExpandProperty id |
        Get-CCUserDetail
}


    Write-Verbose "Collecting organizations..."
    $orgs = Get-CCOrganizations

    $orgDetails = if ($IncludeDetails) {
    $orgs |
        Where-Object { $_.id -gt 0 } |
        Select-Object -ExpandProperty id |
        Get-CCOrganizationDetail
}


    Write-Verbose "Collecting domains..."
    $domains = Get-CCDomains

    $domainDetails = if ($IncludeDetails) {
    $domains |
        Where-Object { $_.id -gt 0 } |
        Select-Object -ExpandProperty id |
        Get-CCDomainDetail
}


    Write-Verbose "Collecting containers..."
    $containers = Get-CCContainers

    Write-Verbose "Collecting products..."
    $products = Get-CCProducts

    Write-Verbose "Collecting orders..."
    $orders = Get-CCOrders

    Write-Verbose "Deriving certificates..."
    $certs = $orders | Get-CCCertificatesFromOrders

    [pscustomobject]@{
        RetrievedAt         = (Get-Date)
        Users               = $users
        UserDetails         = $userDetails
        Organizations       = $orgs
        OrganizationDetails = $orgDetails
        Domains             = $domains
        DomainDetails       = $domainDetails
        Containers          = $containers
        Products            = $products
        Orders              = $orders
        Certificates        = $certs
    }
}

# ============================
#  EXPORT
# ============================

function Export-CCSnapshot {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        $Snapshot,

        [Parameter(Mandatory)]
        [string]$Path,

        [switch]$AsJson,
        [switch]$AsCsv
    )

    if (-not (Test-Path $Path)) {
        New-Item -ItemType Directory -Path $Path | Out-Null
    }

    if ($AsJson) {
        $Snapshot | ConvertTo-Json -Depth 10 | Out-File (Join-Path $Path "snapshot.json")
    }

    if ($AsCsv) {
        $Snapshot.Users            | Export-Csv (Join-Path $Path "users.csv") -NoTypeInformation
        $Snapshot.UserDetails      | Export-Csv (Join-Path $Path "user_details.csv") -NoTypeInformation
        $Snapshot.Organizations    | Export-Csv (Join-Path $Path "organizations.csv") -NoTypeInformation
        $Snapshot.OrganizationDetails | Export-Csv (Join-Path $Path "organization_details.csv") -NoTypeInformation
        $Snapshot.Domains          | Export-Csv (Join-Path $Path "domains.csv") -NoTypeInformation
        $Snapshot.DomainDetails    | Export-Csv (Join-Path $Path "domain_details.csv") -NoTypeInformation
        $Snapshot.Containers       | Export-Csv (Join-Path $Path "containers.csv") -NoTypeInformation
        $Snapshot.Products         | Export-Csv (Join-Path $Path "products.csv") -NoTypeInformation
        $Snapshot.Orders           | Export-Csv (Join-Path $Path "orders.csv") -NoTypeInformation
        $Snapshot.Certificates     | Export-Csv (Join-Path $Path "certificates.csv") -NoTypeInformation
    }
}

# Export all public functions
Export-ModuleMember -Function *-CC*
