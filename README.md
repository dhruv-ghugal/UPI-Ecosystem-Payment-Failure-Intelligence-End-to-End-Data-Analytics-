# UPI Ecosystem & Payment Failure Intelligence

An end-to-end data analytics and business intelligence project analyzing India's **Unified Payments Interface (UPI)** ecosystem. This project combines official **NPCI** performance data with a realistic **100,000-transaction synthetic dataset** to evaluate ecosystem growth, bank-level reliability, failure drivers, GMV at risk, and retry recovery performance.

---

## Project Objectives
- Track long-term UPI transaction volume, value, month-over-month (MoM) growth, and average ticket size using official NPCI data.
- Compare NPCI's central switch uptime against individual bank-level downtime incidents across 2026.
- Diagnose payment failures by separating **Technical Declines (TD)** from **Business Declines (BD)** across banks and peak transaction hours.
- Quantify the financial impact (**GMV at Risk**) of failed payments and measure how much value is recovered through customer retries versus permanently lost.

---

## Tech Stack
- **Data Cleaning & Simulation:** Python (`Pandas`, `NumPy`, `SQLAlchemy`, `PyMySQL`)
- **Database & SQL Analytics:** MySQL, MySQL Workbench (Relational Schema, Foreign Keys, CTEs, Window Functions)
- **Business Intelligence:** Power BI Desktop (Star Schema Data Modeling, DAX Measures, Interactive Executive Dashboards)

---

## Data Architecture & Pipeline

The project uses a 6-table relational database (`upi_intelligence`) hosted in MySQL:

| Layer | Table Name | Rows | Description |
| :--- | :--- | ---: | :--- |
| **Official NPCI** | `npci_monthly_stats` | 43 | Monthly live banks, transaction volume (Mn), and value (Cr) |
| **Official NPCI** | `npci_uptime` | 9 | Monthly NPCI central switch uptime percentage and downtime minutes |
| **Official NPCI** | `npci_bank_downtime` | 116 | Bank-wise monthly outage incidents and total downtime minutes |
| **Simulated** | `sim_banks` | 9 | Master bank dimension table (bank name, bank type) |
| **Simulated** | `sim_failure_reasons` | 7 | Failure reason lookup table (`Technical Decline` vs. `Business Decline`) |
| **Simulated** | `sim_transactions` | 100,000 | Simulated UPI transaction logs with latency, status, and retry recovery flags |

### End-to-End Workflow
1. **Data Cleaning (`notebooks/`):** Standardized raw NPCI monthly reports, uptime tables, and bank downtime logs into analysis-ready CSVs.
2. **Synthetic Data Generation (`03_synthetic_data_generation.ipynb`):** Generated 100,000 UPI transactions modeled with realistic bank shares, peak-hour congestion spikes, response latency, and retry recovery behavior.
3. **Database & ETL (`sql/01_schema.sql`, `04_load_to_mysql.ipynb`):** Built a normalized relational schema with Primary/Foreign Key constraints in MySQL and automated bulk batch loading via Python (`SQLAlchemy`).
4. **SQL Business Analysis (`sql/`):**
   - `02_npci_official_analysis.sql`: MoM volume growth (`LAG()`), average ticket size, top banks by downtime, and monthly outage trends.
   - `03_sim_failure_intelligence.sql`: Bank reliability scorecards (TD% vs. BD%), hourly failure congestion, GMV at risk by reason, and retry recovery analysis.
5. **Power BI Dashboard (`dashboard/`):** Connected directly to MySQL with a dedicated `_Measures` table (9 custom DAX measures) powering a 2-page interactive report:
   - **Page 1 — UPI Ecosystem & Bank Reliability:** Official NPCI growth trends, ticket size, central uptime, and bank downtime breakdown.
   - **Page 2 — Failure & Recovery Intelligence:** Failure rate KPIs, TD vs. BD analysis, hourly congestion, GMV at risk, and retry recovery funnel.

---

## Key Business Insights

- **Central Switch vs. Bank Reliability:** While NPCI's central switch maintained **100.00% uptime**, individual bank outages drove major disruption early in 2026—peaking at **5,045 downtime minutes in February** before improving by **~66%** down to **1,723 minutes in October**.
- **Failure Drivers:** Across 100,000 simulated transactions, **4.84%** failed (2,440 Business Declines and 2,396 Technical Declines). **Insufficient Balance (₹11.56 Lakh)** and **Technical Timeout (₹8.10 Lakh)** were the top two drivers of failed transaction value.
- **GMV at Risk & Retry Recovery:** Out of **₹41.88 Lakh** in total failed transaction value, **~46.5% (₹19.64 Lakh)** was recovered through retries (47.13% for Business Declines; 45.78% for Technical Declines), while **₹22.24 Lakh** was permanently lost—including **₹10.44 Lakh** lost purely to avoidable Technical Declines.

---

## Repository Structure

```text
├── data/
│   ├── processed/                      # Cleaned official NPCI CSV datasets
│   └── synthetic/                      # Simulated banks, failure reasons & transactions
├── notebooks/
│   ├── 01_npci_cleaning.ipynb          # Cleaning official NPCI monthly stats & uptime
│   ├── 02_downtime_cleaning.ipynb      # Cleaning bank-level downtime logs
│   ├── 03_synthetic_data_generation.ipynb
│   └── 04_load_to_mysql.ipynb          # Automated Python-to-MySQL ETL loader
├── sql/
│   ├── 01_schema.sql                   # MySQL database & 6-table relational schema
│   ├── 02_npci_official_analysis.sql   # Growth & bank reliability queries
│   └── 03_sim_failure_intelligence.sql # Failure, GMV at risk & recovery queries
├── dashboard/
│   └── upi_intelligence_dashboard.pbix # 2-page Power BI executive dashboard
└── README.md
```

---

## How to Run Locally

1. **Clone the repository** and install Python dependencies:
   ```bash
   pip install pandas numpy sqlalchemy pymysql
   ```
2. **Generate/Clean Data:** Run notebooks `01` through `03` in the `notebooks/` folder.
3. **Create the Database:** Run `sql/01_schema.sql` in MySQL Workbench to create the `upi_intelligence` schema and tables.
4. **Load Data to MySQL:** Update your MySQL username and password in `notebooks/04_load_to_mysql.ipynb` and execute the notebook to load all 6 tables.
5. **Run SQL Analysis:** Execute `sql/02_npci_official_analysis.sql` and `sql/03_sim_failure_intelligence.sql` in MySQL Workbench.
6. **Explore the Dashboard:** Open the `.pbix` file in Power BI Desktop and refresh the MySQL connection to interact with the visuals.
