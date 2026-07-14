# FMCG Demand Forecasting & Stockout Risk Analytics

An end-to-end analytics project simulating how a retail/CPG analyst measures demand patterns, promotion effectiveness, and inventory risk — built using the exact tool stack (Python, Oracle SQL, Excel, Power BI) commonly used in FMCG/retail measurement roles.

## Project Overview

This project analyzes 1,000 FMCG sales transactions across 5 product categories (Household, Personal Care, Dairy, Snacks, Beverages) to answer four business questions:

1. Which product categories drive the most sales?
2. Do promotions actually lift sales?
3. Which transactions are at risk of stockout given current inventory and supplier lead times?
4. Can we forecast future demand from historical patterns?

## Tools & Tech Stack

| Tool | Purpose |
|---|---|
| **Python** (pandas, matplotlib, scikit-learn) | Data cleaning, exploratory analysis, forecasting model |
| **Oracle SQL** | Relational database design, ETL pipeline, analytical queries |
| **Excel** | Live pivot table reporting via ODBC connection |
| **Power BI** | Interactive dashboard |

## Workflow

### 1. Data Cleaning (Python)
- Audited the dataset for missing values, duplicate rows, incorrect data types, and inconsistent categories
- Found the dataset was largely clean except the `Date` column, which was stored as text — converted to a proper datetime type using `pd.to_datetime()`

### 2. Database Design & ETL (Oracle SQL + Python)
- Designed a table schema (`FMCG_SALES`) matching the cleaned dataset
- Built a Python ETL script using `oracledb` to programmatically load all 1,000 rows from the cleaned CSV into Oracle

### 3. SQL Analysis
Four analytical queries were written directly against the Oracle database:
- **Category performance** — total sales volume by product category
- **Promotion lift** — average sales with vs. without promotion (found a ~2.5% lift)
- **Stockout risk** — flagged transactions where `Stock_Level` was below expected demand during the supplier's replenishment lead time (~29% of records flagged at-risk)
- **Monthly trend** — total sales by month, cross-validated against the Python EDA findings

### 4. Forecasting (Python)
- Initial attempt: predicted individual-transaction sales using Price, Promotion, Supplier Cost, and Lead Time as features (Linear Regression) — found near-zero correlation between these features and sales volume, indicating the dataset's transaction-level values don't follow a real causal relationship
- Diagnosed that a genuine pattern existed only at the **aggregate monthly level** (visible in EDA: stable sales Jan–Aug, sharp decline Sept–Nov)
- Pivoted to a monthly-aggregate trend model, which achieved an **R² of 0.668** — explaining ~67% of month-to-month variation in sales
- This diagnostic process (testing assumptions, ruling out weak predictors, finding where the real signal lives) is the core analytical takeaway of this project

### 5. Excel Reporting
- Connected Excel directly to the Oracle database via ODBC
- Built a pivot table cross-tabulating category performance against promotion status

### 6. Power BI Dashboard
An interactive dashboard connected live to Oracle, featuring:
- KPI cards (total units sold, average stock level)
- Sales by category (bar chart)
- Stockout risk distribution (donut chart)
- Promotion impact comparison
- Monthly sales trend line
- Category filter slicer

## Key Findings

- **Promotions lifted average sales by ~2.5%** (1,036 units without promotion vs. 1,062 with)
- **~29% of transactions showed stockout risk**, where current stock wouldn't cover expected demand during the supplier's lead time
- **Sales dropped sharply in Q4** (particularly November, down ~38% from the yearly average), a pattern confirmed independently across Python, SQL, and Power BI
- **Price and promotion alone don't predict individual-transaction sales** in this dataset — demand patterns only emerge at the aggregate monthly level, which is itself a realistic and common finding in retail analytics

## Repository Structure

```
├── dataset/
│   └── extended_fmcg_demand_forecasting.csv
├── notebooks/
│   ├── explore_data.ipynb        # Cleaning & EDA
│   ├── load_data.ipynb           # Oracle ETL pipeline
│   └── forecasting.ipynb         # Forecasting model
├── sql/
│   └── queries.sql               # All 4 analytical queries
├── dashboard/
│   └── FMCG_Dashboard.pbix       # Power BI file
├── excel/
│   └── FMCG_Pivot_Report.xlsx
└── README.md
```

## How to Reproduce

1. Clone this repo
2. Install dependencies: `pip install pandas matplotlib scikit-learn oracledb`
3. Set up an Oracle XE database and run the table creation script (see `sql/queries.sql`)
4. Run notebooks in order: `explore_data.ipynb` → `load_data.ipynb` → `forecasting.ipynb`
5. Open `dashboard/FMCG_Dashboard.pbix` in Power BI Desktop and update the data source connection to your local Oracle instance

## Author

Deva Raj — [LinkedIn](#) | [GitHub](#)
