# 💳 UPI Ecosystem & Payment Failure Intelligence

![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?style=for-the-badge&logo=python&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0%2B-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Status](https://img.shields.io/badge/Status-Completed-2EA44F?style=for-the-badge)

An end-to-end data analytics and business intelligence solution investigating **Unified Payments Interface (UPI)** macro ecosystem growth, bank infrastructure reliability, and transaction-level payment failure economics across **100,000 simulated UPI transactions** and official **NPCI datasets (2023–2026)**.

---

## 📌 Project Overview

While UPI processes billions of monthly transactions across India, failed payment attempts caused by bank server downtime, switch latency, and user-side declines create substantial Gross Merchandise Value (GMV) leakage. 

This project bridges **macro regulatory reporting** with **granular transaction telemetry** to answer four core business questions:
1. **Macro Trajectory:** How have UPI transaction volumes, settled values, and bank downtime minutes evolved between FY 2023–24 and FY 2026–27?
2. **Revenue Impact:** How much GMV is put at risk by payment failures, and what share is permanently lost versus recaptured via retries?
3. **Root-Cause Attribution:** How does GMV leakage split between **Business Declines** (user-side) and **Technical Declines** (infrastructure-side)?
4. **Temporal & Issuer Bottlenecks:** Which issuing banks and hours of the day experience the highest failure spikes?

---

## 🏗️ End-to-End Data Architecture

```text
┌─────────────────────────────┐      ┌──────────────────────────────────┐
│   Raw NPCI Excel Reports    │      │  Synthetic Telemetry Generator   │
│ (Stats, Uptime & Downtime)  │      │ (100K Txns, Failures & Retries)  │
└──────────────┬──────────────┘      └────────────────┬─────────────────┘
               │                                      │
               └──────────────────┬───────────────────┘
                                  ▼
               ┌──────────────────────────────────────┐
               │       Python ETL & Modeling          │
               │ (Pandas, NumPy, SQLAlchemy, PyMySQL) │
               └──────────────────┬───────────────────┘
                                  ▼
               ┌──────────────────────────────────────┐
               │   MySQL Data Warehouse (6 Tables)    │
               │       Database: upi_intelligence     │
               └──────────────────┬───────────────────┘
                                  ▼
               ┌──────────────────────────────────────┐
               │   Power BI Interactive Dashboard     │
               │   (Star Schema & Custom DAX Model)   │
               └──────────────────────────────────────┘
```

---

## 📊 Power BI Executive Dashboard

### Page 1: Ecosystem & Reliability
> Macro UPI adoption trends alongside bank infrastructure downtime benchmarks.

![Page 1 - Ecosystem & Reliability](assets/page1_ecosystem_reliability.png)

* **Sustained Ecosystem Growth:** Tracks continuous month-over-month expansion in UPI transaction volume (Mn) and settled value (₹ Cr) from 2023 through 2026.
* **66% Reduction in Bank Downtime:** Highlights major infrastructure stabilization across 2026, with monthly bank downtime dropping from a **5.0K min** peak in February 2026 to **1.7K mins** by late 2026.
* **Issuer Downtime Benchmarking:** Ranks the Top 10 banks by cumulative downtime hours to isolate recurring infrastructure bottlenecks.

---

### Page 2: Failure & Recovery Intelligence
> Transaction-level failure attribution, issuer reliability scorecard, and hourly congestion analysis.

![Page 2 - Failure & Recovery Intelligence](assets/page2_failure_recovery.png)

#### Executive KPI Summary
| Metric | Value | Business Context |
| :--- | :---: | :--- |
| **Overall Failure Rate** | **4.84%** | Percentage of total simulated UPI attempts ending in failure |
| **GMV at Risk** | **₹4.19M** | Total gross merchandise value impacted by failed transactions |
| **Recovered GMV** | **₹2.00M** | Transaction value successfully recaptured via automated/user retries |
| **Retry Recovery Rate** | **46.89%** | Nearly half of initially failed GMV is recovered upon retry |
| **Permanently Lost GMV** | **₹2.22M** | Unrecovered revenue leakage across business and technical declines |

#### Key Analytical Findings
* **Business vs. Technical Decline Attribution:**
  * *Business Declines:* **Insufficient Balance (₹1.16M)**, **Invalid UPI PIN (₹0.68M)**, and **Transaction Limit Exceeded (₹0.35M)** account for the largest share of user-side GMV at risk.
  * *Technical Declines:* **Technical Timeout (₹0.81M)**, **Bank Server Unavailable (₹0.61M)**, **Network Connectivity Issue (₹0.37M)**, and **NPCI Switch Latency (₹0.21M)** represent ₹2.00M in preventable infrastructure-driven failure exposure.
* **Issuer Reliability Scorecard:** Benchmarks failure rates across all 9 major issuing banks—from **Punjab National Bank** at the upper bound down to **Paytm Payments Bank** at the lower bound.
* **Hourly Peak Congestion:** Extracting hour-of-day patterns (`HOUR(transaction_timestamp)`) reveals two critical failure windows:
  1. **Early-Morning Maintenance / Batch Window (~02:00 AM):** Failure rate spikes to **~6.4%** during scheduled banking batch operations.
  2. **Evening Consumer Peak (06:00 PM – 09:00 PM):** Failure rate surges to **~5.7%** during high-concurrency retail payment hours.

---

## 🗄️ Data Warehouse Schema & DAX Measures

### MySQL Tables (`upi_intelligence`)
| Table Name | Type | Row Count | Description |
| :--- | :--- | ---: | :--- |
| `npci_monthly_stats` | Macro Fact | 43 | Monthly UPI transaction volume (Mn) and value (₹ Cr) across FY 2023–27 |
| `npci_uptime` | Macro Fact | 9 | Monthly NPCI platform uptime percentages across 2026 |
| `npci_bank_downtime` | Macro Fact | 116 | Bank-wise incident counts and downtime duration (minutes) in 2026 |
| `sim_banks` | Dimension | 9 | Master dimension of issuing banks (`bank_id`, `bank_name`, `bank_type`) |
| `sim_failure_reasons` | Dimension | 7 | Failure code lookup mapping reasons to Business vs. Technical categories |
| `sim_transactions` | Fact | 100,000 | Simulated UPI attempts with timestamps, status, failure codes, and retry flags |

### Core DAX Measures (`_Measures`)
```dax
Failure Rate % = DIVIDE([Failed Txns], [Total Txns], 0)

GMV at Risk (INR) = 
CALCULATE(
    SUM('upi_intelligence sim_transactions'[transaction_amount]),
    'upi_intelligence sim_transactions'[status] = "FAILED"
)

Recovered GMV (INR) = 
CALCULATE(
    SUM('upi_intelligence sim_transactions'[transaction_amount]),
    'upi_intelligence sim_transactions'[retry_recovered] = TRUE()
)

Recovery Rate % = DIVIDE([Recovered GMV (INR)], [GMV at Risk (INR)], 0)
```

---

## 📁 Repository Structure

```text
upi-failure-intelligence/
├── assets/
│   ├── page1_ecosystem_reliability.png         # Exported Page 1 dashboard visual
│   └── page2_failure_recovery.png            # Exported Page 2 dashboard visual
├── dashboard/
│   └── UPI_Payment_Failure_Intelligence.pbix # Interactive 2-page Power BI report & data model
├── data/
│   ├── raw/
│   │   ├── incidents/                        # Official NPCI monthly bank downtime workbooks
│   │   ├── statistics/                       # Official NPCI monthly UPI volume & value workbooks
│   │   └── uptime/                           # Official NPCI monthly platform uptime workbooks
│   ├── processed/
│   │   ├── upi_bank_downtime.csv             # Cleaned bank downtime records
│   │   ├── upi_monthly_stats.csv             # Consolidated monthly ecosystem metrics
│   │   └── upi_uptime.csv                    # Cleaned platform uptime metrics
│   └── synthetic/
│       ├── upi_bank_master.csv               # Issuing bank dimension table
│       ├── upi_failure_reasons.csv           # Decline reason & category taxonomy
│       └── upi_transactions_sim.csv          # 100,000 simulated UPI transaction records
├── notebooks/
│   ├── 01_data_inspection.ipynb              # Raw Excel structure profiling & anomaly checks
│   ├── 02_data_cleaning.ipynb                # Data standardization & consolidation pipeline
│   ├── 03_synthetic_data_generation.ipynb    # Realistic transaction, failure & retry simulation
│   └── 04_load_to_mysql.ipynb                # SQLAlchemy + PyMySQL data warehouse loader
├── sql/
│   └── 01_schema.sql                         # MySQL DDL script creating tables & foreign keys
├── .gitignore
└── README.md
```

---

## 🚀 How to Reproduce Locally

### Prerequisites
* **Python 3.10+** (`pandas`, `numpy`, `openpyxl`, `sqlalchemy`, `pymysql`, `jupyter`)
* **MySQL Server 8.0+** & MySQL Workbench
* **Power BI Desktop** (Windows)

### Step 1: Clone the Repository
```bash
git clone https://github.com/dhruv-ghugal/UPI-Ecosystem-Payment-Failure-Intelligence-End-to-End-Data-Analytics-.git
cd UPI-Ecosystem-Payment-Failure-Intelligence-End-to-End-Data-Analytics-
```

### Step 2: Install Python Dependencies
```bash
pip install pandas numpy openpyxl sqlalchemy pymysql jupyter
```

### Step 3: Initialize the MySQL Warehouse
Open MySQL Workbench (or the MySQL CLI) and run the schema script to create the `upi_intelligence` database and all 6 tables:
```bash
mysql -u root -p < sql/01_schema.sql
```

### Step 4: Configure Database Environment Variables
Set your local MySQL credentials as environment variables so `04_load_to_mysql.ipynb` connects without hardcoding passwords:

**Windows (PowerShell):**
```powershell
$env:DB_USER="your_mysql_user"
$env:DB_PASSWORD="your_mysql_password"
$env:DB_HOST="localhost"
$env:DB_PORT="3306"
$env:DB_NAME="upi_intelligence"
```

**macOS / Linux (Bash):**
```bash
export DB_USER="your_mysql_user"
export DB_PASSWORD="your_mysql_password"
export DB_HOST="localhost"
export DB_PORT="3306"
export DB_NAME="upi_intelligence"
```

### Step 5: Execute the Notebooks
Run the Jupyter notebooks inside `notebooks/` sequentially:
1. `01_data_inspection.ipynb` — Inspects raw NPCI Excel sheets and schema layouts.
2. `02_data_cleaning.ipynb` — Cleans and outputs CSVs into `data/processed/`.
3. `03_synthetic_data_generation.ipynb` — Generates the 100K transaction dataset into `data/synthetic/`.
4. `04_load_to_mysql.ipynb` — Loads all 6 CSVs into the `upi_intelligence` MySQL database.

### Step 6: Open the Power BI Report
1. Open `dashboard/UPI_Payment_Failure_Intelligence.pbix` in **Power BI Desktop**.
2. Click **Transform data → Data source settings** if prompted to update local MySQL credentials, then click **Refresh**.

---

## 👤 Author

**Dhruv Ghugal**  
* Data Science & Analytics Enthusiast  
* GitHub: [@dhruv-ghugal](https://github.com/dhruv-ghugal)  
* Repository: [UPI-Ecosystem-Payment-Failure-Intelligence-End-to-End-Data-Analytics-](https://github.com/dhruv-ghugal/UPI-Ecosystem-Payment-Failure-Intelligence-End-to-End-Data-Analytics-)
