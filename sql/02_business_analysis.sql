-- ============================================================
-- Motorcycle Parts Sales Analysis
-- 02_business_analysis.sql
-- Business questions answered with SQL, grouped by theme.
-- Covers June-Aug 2021 across 3 warehouses (North, Central, West).
-- ============================================================

USE motorcycle_parts_sales;

-- ------------------------------------------------------------
-- A. HIGH-LEVEL KPIs
-- ------------------------------------------------------------

-- A1. Overall revenue, order count, and average order value
SELECT
    COUNT(*)                         AS total_orders,
    SUM(total)                       AS total_revenue,
    ROUND(AVG(total), 2)             AS avg_order_value,
    SUM(quantity)                    AS total_units_sold
FROM sales;

-- A2. Revenue lost to payment processing fees, by method
SELECT
    payment,
    COUNT(*)                                   AS orders,
    SUM(total)                                 AS revenue,
    ROUND(SUM(total * payment_fee), 2)         AS fees_paid,
    ROUND(SUM(total * payment_fee) / SUM(total) * 100, 2) AS fee_pct_of_revenue
FROM sales
GROUP BY payment
ORDER BY fees_paid DESC;

-- ------------------------------------------------------------
-- B. WAREHOUSE PERFORMANCE
-- ------------------------------------------------------------

-- B1. Revenue and order volume by warehouse
SELECT
    warehouse,
    COUNT(*)                     AS orders,
    SUM(total)                   AS revenue,
    ROUND(AVG(total), 2)         AS avg_order_value,
    ROUND(SUM(total) * 100.0 / SUM(SUM(total)) OVER (), 2) AS pct_of_total_revenue
FROM sales
GROUP BY warehouse
ORDER BY revenue DESC;

-- B2. Best-selling product line per warehouse (window function rank)
WITH warehouse_product AS (
    SELECT
        warehouse,
        product_line,
        SUM(total) AS revenue,
        RANK() OVER (PARTITION BY warehouse ORDER BY SUM(total) DESC) AS revenue_rank
    FROM sales
    GROUP BY warehouse, product_line
)
SELECT warehouse, product_line, revenue
FROM warehouse_product
WHERE revenue_rank = 1;

-- ------------------------------------------------------------
-- C. PRODUCT LINE PERFORMANCE
-- ------------------------------------------------------------

-- C1. Revenue, orders, and revenue share by product line
SELECT
    product_line,
    COUNT(*)                     AS orders,
    SUM(quantity)                AS units_sold,
    SUM(total)                   AS revenue,
    ROUND(AVG(unit_price), 2)    AS avg_unit_price,
    ROUND(SUM(total) * 100.0 / SUM(SUM(total)) OVER (), 2) AS pct_of_total_revenue
FROM sales
GROUP BY product_line
ORDER BY revenue DESC;

-- C2. Product line revenue split by client type (retail vs wholesale)
SELECT
    product_line,
    client_type,
    SUM(total) AS revenue,
    ROUND(SUM(total) * 100.0 / SUM(SUM(total)) OVER (PARTITION BY product_line), 2) AS pct_within_product_line
FROM sales
GROUP BY product_line, client_type
ORDER BY product_line, revenue DESC;

-- ------------------------------------------------------------
-- D. CLIENT TYPE BEHAVIOR (RETAIL VS WHOLESALE)
-- ------------------------------------------------------------

-- D1. Order volume, revenue, and basket size by client type
SELECT
    client_type,
    COUNT(*)                     AS orders,
    SUM(total)                   AS revenue,
    ROUND(AVG(quantity), 2)      AS avg_units_per_order,
    ROUND(AVG(total), 2)         AS avg_order_value
FROM sales
GROUP BY client_type;

-- D2. Preferred payment method by client type
SELECT
    client_type,
    payment,
    COUNT(*) AS orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY client_type), 2) AS pct_within_client_type
FROM sales
GROUP BY client_type, payment
ORDER BY client_type, orders DESC;

-- ------------------------------------------------------------
-- E. TIME TRENDS
-- ------------------------------------------------------------

-- E1. Daily revenue with a 7-day rolling average
WITH daily AS (
    SELECT order_date, SUM(total) AS revenue
    FROM sales
    GROUP BY order_date
)
SELECT
    order_date,
    revenue,
    ROUND(AVG(revenue) OVER (
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_7day_avg_revenue
FROM daily
ORDER BY order_date;

-- E2. Revenue by month
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(*)                         AS orders,
    SUM(total)                       AS revenue
FROM sales
GROUP BY month
ORDER BY month;

-- E3. Revenue by day of week
SELECT
    DAYNAME(order_date) AS day_of_week,
    COUNT(*)             AS orders,
    SUM(total)            AS revenue,
    ROUND(AVG(total), 2)  AS avg_order_value
FROM sales
GROUP BY day_of_week, DAYOFWEEK(order_date)
ORDER BY DAYOFWEEK(order_date);

-- E4. Running (cumulative) revenue total over the period
WITH daily AS (
    SELECT order_date, SUM(total) AS revenue
    FROM sales
    GROUP BY order_date
)
SELECT
    order_date,
    revenue,
    SUM(revenue) OVER (ORDER BY order_date) AS cumulative_revenue
FROM daily
ORDER BY order_date;

-- ------------------------------------------------------------
-- F. ORDER-LEVEL DEEP DIVES
-- ------------------------------------------------------------

-- F1. Top 10 highest-value orders
SELECT order_number, order_date, warehouse, client_type, product_line, total
FROM sales
ORDER BY total DESC
LIMIT 10;

-- F2. Distribution of order value into buckets
SELECT
    CASE
        WHEN total < 100  THEN '< $100'
        WHEN total < 500  THEN '$100 - $499'
        WHEN total < 1000 THEN '$500 - $999'
        ELSE '$1000+'
    END AS order_value_bucket,
    COUNT(*) AS orders,
    SUM(total) AS revenue
FROM sales
GROUP BY order_value_bucket
ORDER BY MIN(total);

-- F3. Each order's revenue rank within its warehouse (analytic ranking)
SELECT
    order_number,
    warehouse,
    total,
    DENSE_RANK() OVER (PARTITION BY warehouse ORDER BY total DESC) AS rank_in_warehouse
FROM sales
ORDER BY warehouse, rank_in_warehouse;
