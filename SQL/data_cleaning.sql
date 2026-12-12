-- =====================================================================
-- MavenTech Sales Performance Dashboard
-- File 2 of 3: Data cleaning
-- Database: PostgreSQL
-- =====================================================================
-- Cleaning rules (copy these into your README):
--   1. Trim whitespace from every text column.
--   2. Convert blank strings to NULL with NULLIF.
--   3. Fix the product name mismatch: 'GTXPro' becomes 'GTX Pro'.
--   4. Convert text columns to DATE, NUMERIC or INTEGER.
--   5. Keep open deals (Prospecting / Engaging). Their close date and
--      close value are blank by design, so the rows are not removed.
-- Raw tables are never changed; all work goes into new clean_ tables.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Clean sales pipeline
-- ---------------------------------------------------------------------

CREATE TABLE clean_sales_pipeline AS
SELECT
    TRIM(opportunity_id) AS opportunity_id,
    TRIM(sales_agent)    AS sales_agent,

    CASE
        WHEN TRIM(product) = 'GTXPro' THEN 'GTX Pro'
        ELSE TRIM(product)
    END AS product,

    NULLIF(TRIM(account), '')           AS account,
    TRIM(deal_stage)                    AS deal_stage,
    NULLIF(TRIM(engage_date), '')::DATE AS engage_date,
    NULLIF(TRIM(close_date), '')::DATE  AS close_date,
    NULLIF(TRIM(close_value), '')::NUMERIC AS close_value
FROM raw_sales_pipeline;

-- Check: record count, unique IDs, fixed product rows, remaining blank accounts
SELECT
    COUNT(*)                                     AS total_records,
    COUNT(DISTINCT opportunity_id)               AS unique_opportunities,
    COUNT(*) FILTER (WHERE product = 'GTX Pro')  AS gtx_pro_records,
    COUNT(*) FILTER (WHERE account IS NULL)      AS missing_accounts
FROM clean_sales_pipeline;


-- ---------------------------------------------------------------------
-- 2. Clean products
-- ---------------------------------------------------------------------

CREATE TABLE clean_products AS
SELECT
    TRIM(product)                          AS product,
    TRIM(series)                           AS series,
    NULLIF(TRIM(sales_price), '')::NUMERIC AS sales_price
FROM raw_products;

SELECT
    COUNT(*)                AS total_products,
    COUNT(DISTINCT product) AS unique_products
FROM clean_products;


-- ---------------------------------------------------------------------
-- 3. Clean accounts
-- NULLIF is used before every conversion so blank values become NULL
-- instead of causing a conversion error.
-- ---------------------------------------------------------------------

CREATE TABLE clean_accounts AS
SELECT
    TRIM(account)                               AS account,
    NULLIF(TRIM(sector), '')                    AS sector,
    NULLIF(TRIM(year_established), '')::INTEGER AS year_established,
    NULLIF(TRIM(revenue), '')::NUMERIC          AS revenue,
    NULLIF(TRIM(employees), '')::INTEGER        AS employees,
    NULLIF(TRIM(office_location), '')           AS office_location,
    NULLIF(TRIM(subsidiary_of), '')             AS subsidiary_of
FROM raw_accounts;

SELECT
    COUNT(*)                                  AS total_accounts,
    COUNT(DISTINCT account)                   AS unique_accounts,
    COUNT(*) FILTER (WHERE revenue IS NULL)   AS missing_revenue,
    COUNT(*) FILTER (WHERE employees IS NULL) AS missing_employee_counts
FROM clean_accounts;


-- ---------------------------------------------------------------------
-- 4. Clean sales teams
-- ---------------------------------------------------------------------

CREATE TABLE clean_sales_teams AS
SELECT
    TRIM(sales_agent)                AS sales_agent,
    NULLIF(TRIM(manager), '')        AS manager,
    NULLIF(TRIM(regional_office), '') AS regional_office
FROM raw_sales_teams;

SELECT
    COUNT(*)                                    AS total_agents,
    COUNT(DISTINCT sales_agent)                 AS unique_agents,
    COUNT(*) FILTER (WHERE manager IS NULL)         AS missing_managers,
    COUNT(*) FILTER (WHERE regional_office IS NULL) AS missing_offices
FROM clean_sales_teams;


-- ---------------------------------------------------------------------
-- 5. Final verification: all products now match between tables
-- (an empty result means every pipeline product exists in clean_products)
-- ---------------------------------------------------------------------

SELECT DISTINCT sp.product
FROM clean_sales_pipeline sp
LEFT JOIN clean_products p ON sp.product = p.product
WHERE p.product IS NULL;

-- Record counts for the README
SELECT 'clean_sales_pipeline' AS table_name, COUNT(*) AS total_records FROM clean_sales_pipeline
UNION ALL
SELECT 'clean_products',    COUNT(*) FROM clean_products
UNION ALL
SELECT 'clean_accounts',    COUNT(*) FROM clean_accounts
UNION ALL
SELECT 'clean_sales_teams', COUNT(*) FROM clean_sales_teams;
