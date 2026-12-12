-- =====================================================================
-- MavenTech Sales Performance Dashboard
-- File 1 of 3: Raw tables and data quality audit
-- Database: PostgreSQL
-- =====================================================================
-- Order of work:
--   1. Run the CREATE TABLE statements in section A.
--   2. Import each CSV into its raw_ table (pgAdmin: right-click table > Import/Export Data).
--   3. Run the audit queries in sections B to F and note the results in your README.
-- =====================================================================


-- ---------------------------------------------------------------------
-- A. Raw tables (all columns TEXT so the import never fails)
-- ---------------------------------------------------------------------

CREATE TABLE raw_accounts (
    account           TEXT,
    sector            TEXT,
    year_established  TEXT,
    revenue           TEXT,
    employees         TEXT,
    office_location   TEXT,
    subsidiary_of     TEXT
);

CREATE TABLE raw_products (
    product      TEXT,
    series       TEXT,
    sales_price  TEXT
);

CREATE TABLE raw_sales_teams (
    sales_agent      TEXT,
    manager          TEXT,
    regional_office  TEXT
);

CREATE TABLE raw_sales_pipeline (
    opportunity_id  TEXT,
    sales_agent     TEXT,
    product         TEXT,
    account         TEXT,
    deal_stage      TEXT,
    engage_date     TEXT,
    close_date      TEXT,
    close_value     TEXT
);


-- ---------------------------------------------------------------------
-- B. Row counts and a first look
-- ---------------------------------------------------------------------

SELECT 'raw_accounts' AS table_name, COUNT(*) AS total_rows FROM raw_accounts
UNION ALL
SELECT 'raw_products', COUNT(*) FROM raw_products
UNION ALL
SELECT 'raw_sales_teams', COUNT(*) FROM raw_sales_teams
UNION ALL
SELECT 'raw_sales_pipeline', COUNT(*) FROM raw_sales_pipeline;

SELECT * FROM raw_sales_pipeline LIMIT 10;


-- ---------------------------------------------------------------------
-- C. Missing values
-- ---------------------------------------------------------------------

-- C1. Sales pipeline: missing values by column
SELECT
    COUNT(*) FILTER (WHERE NULLIF(TRIM(opportunity_id), '') IS NULL) AS missing_opportunity_id,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(sales_agent), '')    IS NULL) AS missing_sales_agent,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(product), '')        IS NULL) AS missing_product,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(account), '')        IS NULL) AS missing_account,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(deal_stage), '')     IS NULL) AS missing_deal_stage,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(engage_date), '')    IS NULL) AS missing_engage_date,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(close_date), '')     IS NULL) AS missing_close_date,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(close_value), '')    IS NULL) AS missing_close_value
FROM raw_sales_pipeline;

-- C2. Sales pipeline: missing values by deal stage
-- Expectation: open deals (Prospecting / Engaging) have no close date or value.
-- That is normal, not an error, so do not delete these rows.
SELECT
    deal_stage,
    COUNT(*) AS total_opportunities,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(account), '')     IS NULL) AS missing_accounts,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(engage_date), '') IS NULL) AS missing_engage_dates,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(close_date), '')  IS NULL) AS missing_close_dates,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(close_value), '') IS NULL) AS missing_close_values
FROM raw_sales_pipeline
GROUP BY deal_stage
ORDER BY deal_stage;

-- C3. Sample of opportunities that have no account
SELECT
    opportunity_id, sales_agent, product, deal_stage,
    engage_date, close_date, close_value
FROM raw_sales_pipeline
WHERE NULLIF(TRIM(account), '') IS NULL
LIMIT 15;

-- C4. Accounts: missing values by column
SELECT
    COUNT(*) AS total_accounts,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(account), '')          IS NULL) AS missing_account_names,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(sector), '')           IS NULL) AS missing_sectors,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(year_established), '') IS NULL) AS missing_years,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(revenue), '')          IS NULL) AS missing_revenues,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(employees), '')        IS NULL) AS missing_employee_counts,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(office_location), '')  IS NULL) AS missing_locations
FROM raw_accounts;

-- C5. Sales teams: missing values by column
SELECT
    COUNT(*) AS total_agents,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(sales_agent), '')     IS NULL) AS missing_agents,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(manager), '')         IS NULL) AS missing_managers,
    COUNT(*) FILTER (WHERE NULLIF(TRIM(regional_office), '') IS NULL) AS missing_offices
FROM raw_sales_teams;


-- ---------------------------------------------------------------------
-- D. Duplicates and mismatched names between tables
-- ---------------------------------------------------------------------

-- D1. Duplicate opportunity IDs (an empty result means no duplicates)
SELECT opportunity_id, COUNT(*) AS record_count
FROM raw_sales_pipeline
GROUP BY opportunity_id
HAVING COUNT(*) > 1
ORDER BY record_count DESC;

-- D2. Products in the pipeline that do not exist in the products table
-- Expected finding: 'GTXPro' vs 'GTX Pro'
SELECT DISTINCT sp.product
FROM raw_sales_pipeline sp
LEFT JOIN raw_products p ON TRIM(sp.product) = TRIM(p.product)
WHERE p.product IS NULL
ORDER BY sp.product;

-- D3. Sales agents in the pipeline that are missing from the sales teams table
SELECT DISTINCT sp.sales_agent
FROM raw_sales_pipeline sp
LEFT JOIN raw_sales_teams st ON TRIM(sp.sales_agent) = TRIM(st.sales_agent)
WHERE st.sales_agent IS NULL
ORDER BY sp.sales_agent;

-- D4. Accounts in the pipeline that are missing from the accounts table
SELECT DISTINCT sp.account
FROM raw_sales_pipeline sp
LEFT JOIN raw_accounts a ON TRIM(sp.account) = TRIM(a.account)
WHERE NULLIF(TRIM(sp.account), '') IS NOT NULL
  AND a.account IS NULL
ORDER BY sp.account;


-- ---------------------------------------------------------------------
-- E. Format checks (text columns that should be dates or numbers)
-- ---------------------------------------------------------------------

-- E1. Engage dates not in YYYY-MM-DD format
SELECT engage_date
FROM raw_sales_pipeline
WHERE NULLIF(TRIM(engage_date), '') IS NOT NULL
  AND TRIM(engage_date) !~ '^\d{4}-\d{2}-\d{2}$';

-- E2. Close dates not in YYYY-MM-DD format
SELECT close_date
FROM raw_sales_pipeline
WHERE NULLIF(TRIM(close_date), '') IS NOT NULL
  AND TRIM(close_date) !~ '^\d{4}-\d{2}-\d{2}$';

-- E3. Close values that are not numeric
SELECT DISTINCT close_value
FROM raw_sales_pipeline
WHERE NULLIF(TRIM(close_value), '') IS NOT NULL
  AND TRIM(close_value) !~ '^[0-9]+(\.[0-9]+)?$'
ORDER BY close_value;

-- E4. Sales prices that are not numeric
SELECT product, sales_price
FROM raw_products
WHERE NULLIF(TRIM(sales_price), '') IS NOT NULL
  AND TRIM(sales_price) !~ '^[0-9]+(\.[0-9]+)?$';

-- E5. Account revenue that is not numeric
SELECT account, revenue
FROM raw_accounts
WHERE NULLIF(TRIM(revenue), '') IS NOT NULL
  AND TRIM(revenue) !~ '^[0-9]+(\.[0-9]+)?$';

-- E6. Employee counts that are not whole numbers
SELECT account, employees
FROM raw_accounts
WHERE NULLIF(TRIM(employees), '') IS NOT NULL
  AND TRIM(employees) !~ '^[0-9]+$';


-- ---------------------------------------------------------------------
-- F. Value range checks
-- ---------------------------------------------------------------------

-- F1. Year established not in a 4-digit format
SELECT account, year_established
FROM raw_accounts
WHERE NULLIF(TRIM(year_established), '') IS NOT NULL
  AND TRIM(year_established) !~ '^[0-9]{4}$';

-- F2. Year established outside a sensible range (1800 to 2026)
-- CASE makes sure only valid 4-digit values are converted to integers
SELECT account, year_established
FROM raw_accounts
WHERE CASE
        WHEN TRIM(year_established) ~ '^[0-9]{4}$'
        THEN TRIM(year_established)::INTEGER NOT BETWEEN 1800 AND 2026
        ELSE FALSE
      END;
