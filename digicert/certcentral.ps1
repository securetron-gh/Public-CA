<#
    Author: Munis Badar
    Company: Securetron Inc.
    Description: DigiCert CertCentral PowerShell Script to read CertCental Data and create .csv files for ingestion into a SIEM or Analytics Platform
    Dependency: CertCentral.psm1 

    Website: https://securetron.net
    For support contact us at: support@securetron.net or submit a request via https://securetron.net
#>

Import-Module CertCentral

# 1. Configure API
Set-CCConfig -ApiKey "ENTER YOUR API KEY STRING HERE"

# 2. Build snapshot (with detailed per-object calls)
$snapshot = Get-CCSnapshot -IncludeDetails -Verbose

# 3. Export to JSON + CSV
Export-CCSnapshot -Snapshot $snapshot -Path "C:\Temp\CertCentralSnapshot" -AsJson -AsCsv

# 4. Remove Powershell Module / Cleanup
Remove-Module CertCentral
