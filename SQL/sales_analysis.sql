-- =====================================================================
-- MavenTech Sales Performance Dashboard
-- File 3 of 3: Sales analysis (business questions)
-- Database: PostgreSQL
-- =====================================================================
-- Definitions used in every query:
--   Won / Lost       = closed deals
--   Prospecting / Engaging = open deals
--   Win rate         = Won / (Won + Lost) x 100  (open deals are excluded)
--   Revenue          = sum of close_value on Won deals
-- Export each result to Excel for the dashboard (pgAdmin: Download as CSV).
-- =====================================================================


-- ---------------------------------------------------------------------
-- Q1. Overall KPIs
-- ---------------------------------------------------------------------
SELECT
    COUNT(*)                                                    AS total_opportunities,
    COUNT(*) FILTER (WHERE deal_stage = 'Won')                  AS won_deals,
    COUNT(*) FILTER (WHERE deal_stage = 'Lost')                 AS lost_deals,
    COUNT(*) FILTER (WHERE deal_stage IN ('Prospecting', 'Engaging')) AS open_opportunities,
    ROUND(
        COUNT(*) FILTER (WHERE deal_stage = 'Won') * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE deal_stage IN ('Won', 'Lost')), 0),
        2
    )                                                           AS overall_win_rate,
    SUM(close_value) FILTER (WHERE deal_stage = 'Won')          AS total_revenue,
    ROUND(AVG(close_value) FILTER (WHERE deal_stage = 'Won'), 2) AS average_won_deal_value
FROM clean_sales_pipeline;


-- ---------------------------------------------------------------------
-- Q2. Product performance: revenue, deals won, average deal value
-- ---------------------------------------------------------------------
SELECT
    product,
    COUNT(*)                     AS won_deals,
    SUM(close_value)             AS total_revenue,
    ROUND(AVG(close_value), 2)   AS average_deal_value
FROM clean_sales_pipeline
WHERE deal_stage = 'Won'
GROUP BY product
ORDER BY total_revenue DESC;


-- ---------------------------------------------------------------------
-- Q3. Product win rate
-- ---------------------------------------------------------------------
SELECT
    product,
    COUNT(*) FILTER (WHERE deal_stage = 'Won')  AS won_deals,
    COUNT(*) FILTER (WHERE deal_stage = 'Lost') AS lost_deals,
    ROUND(
        COUNT(*) FILTER (WHERE deal_stage = 'Won') * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE deal_stage IN ('Won', 'Lost')), 0),
        2
    ) AS win_rate_percentage
FROM clean_sales_pipeline
GROUP BY product
ORDER BY win_rate_percentage DESC;


-- ---------------------------------------------------------------------
-- Q4. Manager (team) performance
-- ---------------------------------------------------------------------
SELECT
    st.manager,
    COUNT(*)                                     AS total_opportunities,
    COUNT(*) FILTER (WHERE sp.deal_stage = 'Won')  AS won_deals,
    COUNT(*) FILTER (WHERE sp.deal_stage = 'Lost') AS lost_deals,
    ROUND(
        COUNT(*) FILTER (WHERE sp.deal_stage = 'Won') * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE sp.deal_stage IN ('Won', 'Lost')), 0),
        2
    ) AS win_rate,
    SUM(sp.close_value) FILTER (WHERE sp.deal_stage = 'Won') AS total_revenue
FROM clean_sales_pipeline sp
INNER JOIN clean_sales_teams st
    ON sp.sales_agent = st.sales_agent
GROUP BY st.manager
ORDER BY total_revenue DESC;


-- ---------------------------------------------------------------------
-- Q5. Regional office performance
-- ---------------------------------------------------------------------
SELECT
    st.regional_office,
    COUNT(*)                                     AS total_opportunities,
    COUNT(*) FILTER (WHERE sp.deal_stage = 'Won')  AS won_deals,
    COUNT(*) FILTER (WHERE sp.deal_stage = 'Lost') AS lost_deals,
    ROUND(
        COUNT(*) FILTER (WHERE sp.deal_stage = 'Won') * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE sp.deal_stage IN ('Won', 'Lost')), 0),
        2
    ) AS win_rate,
    SUM(sp.close_value) FILTER (WHERE sp.deal_stage = 'Won') AS total_revenue
FROM clean_sales_pipeline sp
INNER JOIN clean_sales_teams st
    ON sp.sales_agent = st.sales_agent
GROUP BY st.regional_office
ORDER BY total_revenue DESC;


-- ---------------------------------------------------------------------
-- Q6. Sales agent performance (with manager and office)
-- In Excel, sort by win rate to spot agents who are lagging behind.
-- ---------------------------------------------------------------------
SELECT
    sp.sales_agent,
    st.manager,
    st.regional_office,
    COUNT(*) FILTER (WHERE sp.deal_stage = 'Won')  AS won_deals,
    COUNT(*) FILTER (WHERE sp.deal_stage = 'Lost') AS lost_deals,
    ROUND(
        COUNT(*) FILTER (WHERE sp.deal_stage = 'Won') * 100.0
        / NULLIF(COUNT(*) FILTER (WHERE sp.deal_stage IN ('Won', 'Lost')), 0),
        2
    ) AS win_rate,
    COALESCE(SUM(sp.close_value) FILTER (WHERE sp.deal_stage = 'Won'), 0) AS revenue
FROM clean_sales_pipeline sp
INNER JOIN clean_sales_teams st
    ON sp.sales_agent = st.sales_agent
GROUP BY sp.sales_agent, st.manager, st.regional_office
ORDER BY revenue DESC;


-- ---------------------------------------------------------------------
-- Q7. Revenue by account sector
-- ---------------------------------------------------------------------
SELECT
    a.sector,
    COUNT(*)                     AS won_deals,
    SUM(p.close_value)           AS total_revenue,
    ROUND(AVG(p.close_value), 2) AS average_deal_value
FROM clean_sales_pipeline p
INNER JOIN clean_accounts a
    ON p.account = a.account
WHERE p.deal_stage = 'Won'
GROUP BY a.sector
ORDER BY total_revenue DESC;


-- ---------------------------------------------------------------------
-- Q8. Top 5 accounts by revenue
-- ---------------------------------------------------------------------
SELECT
    p.account,
    a.sector,
    COUNT(*)           AS won_deals,
    SUM(p.close_value) AS total_revenue
FROM clean_sales_pipeline p
INNER JOIN clean_accounts a
    ON p.account = a.account
WHERE p.deal_stage = 'Won'
GROUP BY p.account, a.sector
ORDER BY total_revenue DESC
LIMIT 5;


-- ---------------------------------------------------------------------
-- Q9. Monthly revenue trend (for the Excel trend chart)
-- ---------------------------------------------------------------------
SELECT
    DATE_TRUNC('month', close_date)::DATE AS sales_month,
    COUNT(*)                              AS won_deals,
    SUM(close_value)                      AS monthly_revenue,
    ROUND(AVG(close_value), 2)            AS average_deal_value
FROM clean_sales_pipeline
WHERE deal_stage = 'Won' AND close_date IS NOT NULL
GROUP BY DATE_TRUNC('month', close_date)
ORDER BY sales_month;


-- ---------------------------------------------------------------------
-- Q10. Quarter-over-quarter revenue and win rate
-- LAG() looks at the previous quarter's row, so the first quarter
-- shows NULL for the change columns.
-- Check the first and last quarters: if the data covers only part of a
-- quarter, mention it in the README so the comparison is not misleading.
-- ---------------------------------------------------------------------
WITH quarterly AS (
    SELECT
        DATE_TRUNC('quarter', close_date)::DATE AS sales_quarter,
        COUNT(*) FILTER (WHERE deal_stage = 'Won')  AS won_deals,
        COUNT(*) FILTER (WHERE deal_stage = 'Lost') AS lost_deals,
        SUM(close_value) FILTER (WHERE deal_stage = 'Won') AS quarterly_revenue,
        ROUND(
            COUNT(*) FILTER (WHERE deal_stage = 'Won') * 100.0
            / NULLIF(COUNT(*), 0),
            2
        ) AS win_rate
    FROM clean_sales_pipeline
    WHERE deal_stage IN ('Won', 'Lost')
      AND close_date IS NOT NULL
    GROUP BY DATE_TRUNC('quarter', close_date)
)
SELECT
    sales_quarter,
    won_deals,
    lost_deals,
    quarterly_revenue,
    win_rate,
    ROUND(
        (quarterly_revenue - LAG(quarterly_revenue) OVER (ORDER BY sales_quarter)) * 100.0
        / NULLIF(LAG(quarterly_revenue) OVER (ORDER BY sales_quarter), 0),
        2
    ) AS revenue_change_pct,
    ROUND(
        win_rate - LAG(win_rate) OVER (ORDER BY sales_quarter),
        2
    ) AS win_rate_change_points
FROM quarterly
ORDER BY sales_quarter;


-- ---------------------------------------------------------------------
-- Q11. Sales cycle length for won deals (days from engage to close)
-- ---------------------------------------------------------------------
SELECT
    COUNT(*)                                  AS won_deals_with_valid_dates,
    ROUND(AVG(close_date - engage_date), 2)   AS average_sales_cycle_days,
    MIN(close_date - engage_date)             AS shortest_sales_cycle_days,
    MAX(close_date - engage_date)             AS longest_sales_cycle_days
FROM clean_sales_pipeline
WHERE deal_stage = 'Won'
  AND engage_date IS NOT NULL
  AND close_date IS NOT NULL;


-- ---------------------------------------------------------------------
-- Q12. Open pipeline by stage
-- ---------------------------------------------------------------------
SELECT
    deal_stage,
    COUNT(*) AS open_opportunities
FROM clean_sales_pipeline
WHERE deal_stage IN ('Prospecting', 'Engaging')
GROUP BY deal_stage
ORDER BY open_opportunities DESC;


-- ---------------------------------------------------------------------
-- Q13. Estimated value of the open pipeline by product (optional)
-- ASSUMPTION: each open deal is valued at the product's list price.
-- Actual close values may differ, so state this assumption in the README
-- and call the result an estimate.
-- ---------------------------------------------------------------------
SELECT
    p.product,
    p.sales_price,
    COUNT(*)                  AS open_opportunities,
    COUNT(*) * p.sales_price  AS estimated_value
FROM clean_sales_pipeline s
INNER JOIN clean_products p
    ON s.product = p.product
WHERE s.deal_stage IN ('Prospecting', 'Engaging')
GROUP BY p.product, p.sales_price
ORDER BY estimated_value DESC;
