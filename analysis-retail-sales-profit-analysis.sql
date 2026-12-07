-- ============================================================================
-- analysis-retail-sales-profit-analysis.sql
--
-- Reproduces the headline figures of report-retail-sales-profit-analysis.pdf
-- from the two tables the dashboard is built on.
--
-- WHERE THE DATA COMES FROM
--   orders   <- sheet `Orders`   in dashboard/retail-sales-dashboard.xlsx
--               9,994 order lines, 5,009 orders, 2014 to 2017
--   returns  <- sheet `Returns`  in the same workbook
--               296 returned orders
--
-- COLUMN NAMES
--   The workbook's headers, lower-cased, with spaces, hyphens and slashes
--   replaced by underscores (`Sub-Category` becomes `sub_category`).
--   `Row ID` is dropped: it is a spreadsheet row counter and carries nothing.
--
--     orders:  order_id, order_date, ship_date, order_delivery_days,
--              order_month_year, year, ship_mode, customer_id, customer_name,
--              segment, country, city, state, postal_code, region, product_id,
--              category, sub_category, product_name, sales, quantity,
--              discount, profit
--     returns: returned, order_id
--
-- LOADING IT
--   Any SQL engine will run this if the two tables exist. With SQLite:
--     CREATE TABLE orders (...);      -- types per your loader
--     CREATE TABLE returns (...);
--     .mode csv
--     .import --csv orders.csv orders
--     .import --csv returns.csv returns
--   With DuckDB or Postgres, read the CSVs straight in and rename the columns.
--
-- THE BASIS OF THE NUMBERS
--   Profit and margin in the report are net of returned orders, which is what
--   the workbook's "actual sales net of returns" column does. A line belongs
--   to a returned order if that order_id appears in `returns` with
--   returned = 'Yes'. Booked figures are everything the orders sheet records;
--   net figures are booked minus returned. The gap between the two is the cost
--   of returns, and it is the point of queries 1 and 6.
--
--   Queries 2 to 5 each carry the result they return on this data, so a
--   difference shows up immediately.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 1. Headline figures: booked, returned and net.
--    Expected: 9,994 lines | 5,009 orders | booked 2,297,200.86
--              returned 180,504.28 | net 2,116,696.58
--              booked profit 286,397.02 | returned profit 23,232.36
--              net profit 263,164.66 | net margin 12.43% | avg discount 15.62%
-- ----------------------------------------------------------------------------
WITH flagged AS (
    SELECT o.*,
           CASE WHEN r.order_id IS NULL THEN 0 ELSE 1 END AS is_returned
    FROM orders o
    LEFT JOIN returns r
           ON r.order_id = o.order_id
          AND LOWER(TRIM(r.returned)) = 'yes'
)
SELECT
    COUNT(*)                                                AS order_lines,
    COUNT(DISTINCT order_id)                                AS orders,
    ROUND(SUM(sales), 2)                                    AS booked_sales,
    ROUND(SUM(CASE WHEN is_returned = 1 THEN sales END), 2) AS return_sales,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN sales END), 2) AS net_sales,
    ROUND(SUM(profit), 2)                                   AS booked_profit,
    ROUND(SUM(CASE WHEN is_returned = 1 THEN profit END), 2) AS return_profit,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN profit END), 2) AS net_profit,
    ROUND(100.0 * SUM(CASE WHEN is_returned = 0 THEN profit END)
                / NULLIF(SUM(CASE WHEN is_returned = 0 THEN sales END), 0), 2)
                                                            AS net_margin_pct,
    ROUND(100.0 * AVG(discount), 2)                         AS avg_discount_pct
FROM flagged;


-- ----------------------------------------------------------------------------
-- 2. How many orders came back.
--    Expected: 296 returned orders, 5.91% of 5,009.
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*) AS returned_orders,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(DISTINCT order_id) FROM orders), 2)
        AS return_rate_pct
FROM (
    SELECT DISTINCT order_id
    FROM returns
    WHERE LOWER(TRIM(returned)) = 'yes'
) returned;


-- ----------------------------------------------------------------------------
-- 3. Sales and profit by year, net of returns.
--    Expected: 2014  484,247.50 booked | 455,027.95 net | 49,073.30 profit | 10.78%
--              2015  470,532.51        | 430,871.62     | 57,196.57        | 13.27%
--              2016  609,205.60        | 573,083.83     | 79,182.79        | 13.82%
--              2017  733,215.26        | 657,713.19     | 77,712.00        | 11.82%
--    Sales grew 51% from 2014 to 2017 while profit fell from 2016 to 2017.
-- ----------------------------------------------------------------------------
WITH flagged AS (
    SELECT o.*,
           CASE WHEN r.order_id IS NULL THEN 0 ELSE 1 END AS is_returned
    FROM orders o
    LEFT JOIN returns r
           ON r.order_id = o.order_id
          AND LOWER(TRIM(r.returned)) = 'yes'
)
SELECT
    year,
    ROUND(SUM(sales), 2)                                    AS booked_sales,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN sales END), 2) AS net_sales,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN profit END), 2) AS net_profit,
    ROUND(100.0 * SUM(CASE WHEN is_returned = 0 THEN profit END)
                / NULLIF(SUM(CASE WHEN is_returned = 0 THEN sales END), 0), 2)
                                                            AS net_margin_pct
FROM flagged
GROUP BY year
ORDER BY year;


-- ----------------------------------------------------------------------------
-- 4. Margin and return rate by category, net of returns.
--    Expected: Furniture       2.36% margin, 8.1% of lines in returned orders
--              Office Supplies 17.24%           7.8%
--              Technology      17.22%           8.4%
--    The return rate barely moves between categories; the margin does.
-- ----------------------------------------------------------------------------
WITH flagged AS (
    SELECT o.*,
           CASE WHEN r.order_id IS NULL THEN 0 ELSE 1 END AS is_returned
    FROM orders o
    LEFT JOIN returns r
           ON r.order_id = o.order_id
          AND LOWER(TRIM(r.returned)) = 'yes'
)
SELECT
    category,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN sales END), 2)  AS net_sales,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN profit END), 2) AS net_profit,
    ROUND(100.0 * SUM(CASE WHEN is_returned = 0 THEN profit END)
                / NULLIF(SUM(CASE WHEN is_returned = 0 THEN sales END), 0), 2)
                                                             AS net_margin_pct,
    ROUND(100.0 * AVG(is_returned), 1)                       AS lines_returned_pct,
    ROUND(100.0 * AVG(discount), 2)                          AS avg_discount_pct
FROM flagged
GROUP BY category
ORDER BY net_margin_pct;


-- ----------------------------------------------------------------------------
-- 5. Margin by region, net of returns.
--    Expected: West    617,974.77 net sales | 88,755.07 profit | 14.36%
--              East    637,076.10            | 86,537.98        | 13.58%
--              South   374,412.81            | 44,530.82        | 11.89%
--              Central 487,232.91            | 43,340.79        |  8.90%
--    Central makes almost the revenue of East and West on two thirds of the
--    profit.
-- ----------------------------------------------------------------------------
WITH flagged AS (
    SELECT o.*,
           CASE WHEN r.order_id IS NULL THEN 0 ELSE 1 END AS is_returned
    FROM orders o
    LEFT JOIN returns r
           ON r.order_id = o.order_id
          AND LOWER(TRIM(r.returned)) = 'yes'
)
SELECT
    region,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN sales END), 2)  AS net_sales,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN profit END), 2) AS net_profit,
    ROUND(100.0 * SUM(CASE WHEN is_returned = 0 THEN profit END)
                / NULLIF(SUM(CASE WHEN is_returned = 0 THEN sales END), 0), 2)
                                                             AS net_margin_pct
FROM flagged
GROUP BY region
ORDER BY net_profit DESC;


-- ----------------------------------------------------------------------------
-- 6. What returns cost, by category.
--    The report's 180,504 in sales and 23,232 in profit are the totals here.
--    Technology gives back the most profit, Office Supplies the most sales.
--    One order can carry lines in more than one category, so these order counts
--    add up to more than the 296 returned orders.
-- ----------------------------------------------------------------------------
SELECT
    o.category,
    COUNT(DISTINCT o.order_id)          AS returned_orders,
    ROUND(SUM(o.sales), 2)              AS return_sales,
    ROUND(SUM(o.profit), 2)             AS return_profit
FROM orders o
JOIN (
    SELECT DISTINCT order_id
    FROM returns
    WHERE LOWER(TRIM(returned)) = 'yes'
) r ON r.order_id = o.order_id
GROUP BY o.category
ORDER BY return_sales DESC;


-- ----------------------------------------------------------------------------
-- 7. Optional: discount bands.
--    The report recommends this as the next step; it is included so nobody has
--    to write it again. Margin by discount band, net of returns. This is the cut
--    that shows where the Furniture margin goes.
-- ----------------------------------------------------------------------------
WITH flagged AS (
    SELECT o.*,
           CASE WHEN r.order_id IS NULL THEN 0 ELSE 1 END AS is_returned
    FROM orders o
    LEFT JOIN returns r
           ON r.order_id = o.order_id
          AND LOWER(TRIM(r.returned)) = 'yes'
),
banded AS (
    SELECT
        CASE
            WHEN discount = 0                THEN '1. no discount'
            WHEN discount <= 0.10            THEN '2. up to 10%'
            WHEN discount <= 0.20            THEN '3. 10-20%'
            WHEN discount <= 0.30            THEN '4. 20-30%'
            ELSE                                  '5. over 30%'
        END AS discount_band,
        sales, profit, is_returned
    FROM flagged
)
SELECT
    discount_band,
    COUNT(*)                                                 AS order_lines,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN sales END), 2)  AS net_sales,
    ROUND(SUM(CASE WHEN is_returned = 0 THEN profit END), 2) AS net_profit,
    ROUND(100.0 * SUM(CASE WHEN is_returned = 0 THEN profit END)
                / NULLIF(SUM(CASE WHEN is_returned = 0 THEN sales END), 0), 2)
                                                             AS net_margin_pct
FROM banded
GROUP BY discount_band
ORDER BY discount_band;
