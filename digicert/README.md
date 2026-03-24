# 📘 CertCentral PowerShell Module

A full‑featured PowerShell module for interacting with the **DigiCert CertCentral API**, designed to help administrators automate certificate lifecycle management, inventory reporting, and account auditing.

This module provides:

- A clean interface to Digicert CertCentral API
- Automatic pagination for large datasets  
- Pipeline‑friendly detail lookups  
- A complete **snapshot builder** that collects all major CertCentral objects  
- Optional export to CSV and JSON  

---

## 🚀 Features

- 🔐 **User Management**  
  Retrieve users, roles, and full user details.

- 🏢 **Organizations**  
  Pull organization lists and detailed validation info.

- 🌐 **Domains**  
  Enumerate domains and fetch domain‑level metadata.

- 📦 **Containers**  
  List CertCentral containers (sub‑accounts).

- 🧾 **Orders & Certificates**  
  Retrieve certificate orders and extract certificate metadata.

- 🛍 **Products**  
  Query available DigiCert certificate products.

- 📊 **Full Account Snapshot**  
  Build a complete inventory of your CertCentral account in one command.

- 📤 **Export Support**  
  Export snapshot data to CSV and/or JSON for reporting or ingestion.

---

## 📦 Installation

Place the module in a PowerShell module path:

```
C:\Program Files\WindowsPowerShell\Modules\CertCentral\
```

Your folder structure should look like:

```
CertCentral/
    CertCentral.psm1
```

Then import it:

```powershell
Import-Module CertCentral -Force
```

---

## 🔧 Configuration

Before using the module, configure your API key:

```powershell
Set-CCConfig -ApiKey "YOUR_API_KEY"
```

You can verify your configuration:

```powershell
Get-CCConfig
```

---

## 🧩 Available Commands

### Core
| Command | Description |
|--------|-------------|
| `Set-CCConfig` | Set API key and base URL |
| `Get-CCConfig` | View current configuration |
| `Invoke-CCRequest` | Internal API wrapper |

### Users
| Command | Description |
|--------|-------------|
| `Get-CCUsers` | List all users |
| `Get-CCUserDetail` | Get full details for a user |

### Organizations
| Command | Description |
|--------|-------------|
| `Get-CCOrganizations` | List organizations |
| `Get-CCOrganizationDetail` | Get detailed org info |

### Domains
| Command | Description |
|--------|-------------|
| `Get-CCDomains` | List domains |
| `Get-CCDomainDetail` | Get detailed domain info |

### Containers
| Command | Description |
|--------|-------------|
| `Get-CCContainers` | List CertCentral containers |

### Products
| Command | Description |
|--------|-------------|
| `Get-CCProducts` | List DigiCert certificate products |

### Orders & Certificates
| Command | Description |
|--------|-------------|
| `Get-CCOrders` | List certificate orders |
| `Get-CCOrderDetail` | Get detailed order info |
| `Get-CCCertificatesFromOrders` | Extract certificate metadata |

### Snapshot & Export
| Command | Description |
|--------|-------------|
| `Get-CCSnapshot` | Build a full CertCentral inventory snapshot |
| `Export-CCSnapshot` | Export snapshot to CSV/JSON |

---

## 📊 Example: Build a Full Snapshot

```powershell
$snapshot = Get-CCSnapshot -IncludeDetails -Verbose
```

This collects:

- Users  
- Organizations  
- Domains  
- Containers  
- Products  
- Orders  
- Certificates  

All in one structured object.

---

## 📤 Example: Export Snapshot

```powershell
Export-CCSnapshot -Snapshot $snapshot -Path "C:\Reports\CertCentral" -AsJson -AsCsv
```

This produces:

```
snapshot.json
users.csv
user_details.csv
organizations.csv
organization_details.csv
domains.csv
domain_details.csv
containers.csv
products.csv
orders.csv
certificates.csv
```

---

## 🧱 Requirements

- PowerShell 5.1 or later  
- A valid DigiCert CertCentral API key  
- Network access to `https://www.digicert.com/services/v2/`

---

## 📝 Notes

- The module automatically handles pagination for large datasets.  
- Detail lookups are pipeline‑friendly and validated to avoid invalid IDs.  
- Error messages from DigiCert are passed through for easier debugging.

---

## 🤝 Contributing

This Powershell Module is maintained by Securetron Inc. (https://securetron.net) 
The Next-Gen Certificate and Keys Management Solution

Pull requests are welcome!  

Feel free to open an issue or PR. Alternatively, contact us through the website: https://securetron.net/contact

---

## 📄 License

Mozzila Public License — see `LICENSE` for details.
