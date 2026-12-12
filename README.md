# MavenTech Sales Performance & Pipeline Dashboard

## Project Overview

The **MavenTech Sales Performance & Pipeline Dashboard** is an end-to-end sales analytics project developed using PostgreSQL and Microsoft Excel 2019.

The project analyzes B2B sales opportunities to evaluate revenue performance, product performance, sales team effectiveness, and pipeline status.

It demonstrates a complete analytics workflow, from raw data quality auditing and cleaning to SQL-based business analysis and interactive dashboard development.

![MavenTech Sales Performance Dashboard](Screenshots/dashboard.png)

## Business Objectives

- Analyze overall sales performance and revenue.
- Measure sales win rate and average deal value.
- Identify high-performing products, sales managers, and sales agents.
- Evaluate regional sales performance.
- Understand opportunity distribution across sales stages.
- Monitor open opportunities in the sales pipeline.
- Present business insights through an interactive Excel dashboard.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| PostgreSQL | Data storage, cleaning, validation, and analysis |
| pgAdmin | Database management and SQL execution |
| Microsoft Excel 2019 | Dashboard development and visualization |
| Power Pivot | Data Model and calculated columns |
| PivotTables & PivotCharts | Sales analysis and reporting |
| GitHub | Project documentation and version control |

## Dataset

**Source:** [Maven Analytics Data Playground – CRM Sales Opportunities](https://mavenanalytics.io/data-playground/crm-sales-opportunities) 

The dataset contains fictional CRM sales data from a computer hardware company. Results are illustrative and do not represent the actual performance of a real business.

The dataset consists of four CSV files:

- **Accounts:** Customer account information and industry sectors.
- **Products:** Product details and sales prices.
- **Sales Pipeline:** Opportunity records, sales stages, dates, and deal values.
- **Sales Teams:** Sales agents, managers, and regional offices.

The sales pipeline contains **8,800 opportunities**.

## Project Workflow

### 1. Data Import and Quality Audit

Imported the four CSV files into PostgreSQL as raw tables and performed data quality checks.

**Raw Dataset Summary**

| Table | Records |
|---|---:|
| Accounts | 85 |
| Products | 7 |
| Sales Teams | 35 |
| Sales Pipeline | 8,800 |

**Data Quality Findings**

| Check | Finding | Action Taken |
|---|---|---|
| Missing account values | 1,425 opportunities | Converted blanks to NULL in clean data and retained the records |
| Blank close dates and values | 2,089 open opportunities | Preserved as NULL because these fields are expected to be blank for open deals |
| Duplicate opportunity IDs | None found | No action required |
| Unmatched product names | 1,480 records before standardization | Standardized `GTXPro` to `GTX Pro`; validated product matching after cleaning |
| Unmatched account names | None found | No action required |
| Unmatched sales agents | None found | No action required |

### 2. Data Cleaning and Validation

Created separate clean tables while preserving the original raw tables.

Cleaning activities included:

- Removing unnecessary leading and trailing spaces using `TRIM()`.
- Converting blank strings into SQL NULL values using `NULLIF()`.
- Standardizing the inconsistent product name `GTXPro` to `GTX Pro`.
- Converting date fields into appropriate DATE data types.
- Converting deal values into NUMERIC data types.
- Validating cleaned record counts and product matching.

The original raw tables were retained to preserve the source data.

### 3. SQL Business Analysis

Developed SQL queries to answer 13 business questions:

1. Overall sales KPIs.
2. Product performance.
3. Product-wise win rate.
4. Sales manager performance.
5. Regional office performance.
6. Sales agent performance.
7. Revenue by account sector.
8. Top five accounts by revenue.
9. Monthly revenue trend.
10. Quarter-over-quarter revenue and win rate.
11. Sales cycle analysis.
12. Open opportunities by sales stage.
13. Estimated open pipeline value by product.

**SQL concepts used:**

- Aggregate functions: `COUNT()`, `SUM()`, `AVG()`
- Conditional aggregation using `FILTER`
- `GROUP BY` and `ORDER BY`
- INNER JOIN and LEFT JOIN
- Date functions such as `DATE_TRUNC()`
- Common Table Expressions (CTEs)
- Window functions using `LAG()`
- NULL handling and data type conversion

### 4. Excel Dashboard Development

Developed an interactive sales performance dashboard using Microsoft Excel 2019.

**Key Performance Indicators (KPIs)**

| KPI | Result |
|---|---:|
| Total Revenue | $10,005,534 |
| Win Rate | 63.15% |
| Average Deal Value | $2,360.91 |
| Total Opportunities | 8,800 |
| Open Opportunities | 2,089 |

**Dashboard Visualizations**

1. Monthly Revenue Trend
2. Revenue by Product
3. Revenue by Sales Manager
4. Top 10 Sales Agents by Revenue
5. Opportunity Status Distribution
6. Open Opportunities by Product

**Interactive Features**

- Product slicer
- Month slicer
- Regional Office slicer
- PivotTables and PivotCharts
- Excel Data Model using Power Pivot

## Key Business Insights

- **Overall sales performance:** The business recorded $10,005,534 in revenue from 4,238 won opportunities, with a win rate of 63.15%.

- **Product concentration:** GTX Pro is the largest product at about $3.5 million (roughly 35% of revenue). The top three products (GTX Pro, GTX Plus Pro and MG Advanced) together account for about $8.3 million, roughly 83% of total revenue.

- **Open sales pipeline:** There are 2,089 open opportunities, consisting of 1,589 Engaging and 500 Prospecting opportunities. This provides visibility into the current sales pipeline.

- **Regional performance (from SQL analysis):** The West region generated the highest revenue at $3,568,647, followed by Central at $3,346,293 and East at $3,090,594.

- **Manager performance:** Melvin Marxen generated the highest manager-level revenue at $2,251,930.

- **Sector performance:** Retail contributed the highest sector revenue at $1,867,528.

- **Sales cycle:** Won opportunities had an average sales cycle of approximately 51.78 days.

- **Sales agent performance:** Darcel Schlecht generated about $1.2 million, roughly 12% of total revenue and more than double the next agent (about $478,000). The remaining top-10 agents fall between about $364,000 and $478,000.

These findings describe patterns and associations in the dataset; they do not establish causation.

## Business Definitions

- **Won deals:** Opportunities successfully closed.
- **Lost deals:** Opportunities closed unsuccessfully.
- **Open opportunities:** Opportunities in Prospecting or Engaging stages.
- **Win rate:** Won deals divided by total closed deals (Won + Lost), multiplied by 100. Open opportunities are excluded.
- **Total revenue:** Sum of `close_value` for Won deals.
- **Average deal value:** Average `close_value` for Won deals.
- **Estimated open pipeline value:** An estimate based on open opportunity counts and product list prices, not actual or guaranteed revenue.

## Limitations

- The monthly revenue analysis covers deals closed from March to December 2017. The first quarter contains only March in the available Won-deal results.
- Open opportunities have no close date or close value by design.
- Estimated pipeline value uses product list prices rather than actual negotiated deal values.
- The Month slicer filters revenue and sales team charts. Pipeline charts are not affected by this slicer.
- The 1,425 opportunities with missing account values are retained in the cleaned dataset but excluded from account-level and sector-level analysis.

## How to Reproduce

1. Download the four CSV files from the [dataset page](https://mavenanalytics.io/data-playground/crm-sales-opportunities).
2. In PostgreSQL, create the raw tables (the table definitions are in `SQL/data_quality_audit.sql`) and import the four CSV files into them.
3. Run the rest of `SQL/data_quality_audit.sql`, then `SQL/data_cleaning.sql`, then `SQL/sales_analysis.sql`, in that order.
4. Open `Excel/MavenTech_Sales_Dashboard.xlsx` (requires Excel 2019 or later with Power Pivot available) and refresh the Data Model if you load new data.

## Project Structure

```text
MavenTech-Sales-Performance/
│
├── SQL/
│   ├── data_quality_audit.sql
│   ├── data_cleaning.sql
│   └── sales_analysis.sql
│
├── Excel/
│   └── MavenTech_Sales_Dashboard.xlsx
│
├── Screenshots/
│   └── dashboard.png
│
└── README.md
```

## Conclusion

This project provides an overview of MavenTech's sales performance, showing how revenue is distributed across products, regions, managers, and sales agents.

The interactive dashboard brings together sales KPIs and pipeline information, helping users monitor performance, identify important sales trends, and understand where open opportunities remain.

The project demonstrates practical experience in data quality auditing, data cleaning, SQL-based analysis, KPI reporting, and Excel dashboard development.

---

**Project Category:** Sales Operations & Execution Analytics

**Tools:** PostgreSQL | pgAdmin | Microsoft Excel 2019 | Power Pivot | GitHub

**Author:** Abinisha BR
