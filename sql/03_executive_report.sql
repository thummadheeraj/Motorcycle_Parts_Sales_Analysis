-- ============================================================
-- Motorcycle Parts Sales Analysis
-- 03_executive_report.sql
-- One query per business question, organized by theme (Executive,
-- Product, Customer, Time Series, Payment, Operational, Advanced).
-- Each query is numbered (e.g. E1, P3, C2) for easy reference.
-- ============================================================

USE motorcycle_parts_sales;

-- ============================================================
-- SECTION 1: EXECUTIVE PERFORMANCE
-- ============================================================

-- E1. Overall sales performance: revenue, orders, quantity, AOV
SELECT
    COUNT(*)                AS total_orders,
    SUM(total)               AS total_revenue,
    SUM(quantity)             AS total_units_sold,
    ROUND(AVG(total), 2)      AS avg_order_value
FROM sales;

-- E2. Warehouse with highest revenue and most orders
SELECT
    warehouse,
    COUNT(*)              AS orders,
    ROUND(SUM(total), 2)  AS revenue
FROM sales
GROUP BY warehouse
ORDER BY revenue DESC;

-- E3. Warehouse share of total revenue
SELECT
    warehouse,
    ROUND(SUM(total), 2) AS revenue,
    ROUND(SUM(total) * 100.0 / SUM(SUM(total)) OVER (), 2) AS pct_of_total_revenue
FROM sales
GROUP BY warehouse
ORDER BY revenue DESC;

-- E4. Warehouse average order value
SELECT
    warehouse,
    ROUND(AVG(total), 2) AS avg_order_value
FROM sales
GROUP BY warehouse
ORDER BY avg_order_value DESC;


-- ============================================================
-- SECTION 2: PRODUCT PERFORMANCE
-- ============================================================

-- P1. Highest-revenue product lines
SELECT
    product_line,
    ROUND(SUM(total), 2) AS revenue
FROM sales
GROUP BY product_line
ORDER BY revenue DESC;

-- P2. Highest-quantity product lines
SELECT
    product_line,
    SUM(quantity) AS units_sold
FROM sales
GROUP BY product_line
ORDER BY units_sold DESC;

-- P3. Best-performing product line per warehouse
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

-- P4. High-volume, low-revenue-per-unit product lines
SELECT
    product_line,
    SUM(quantity)                              AS units_sold,
    ROUND(SUM(total), 2)                       AS revenue,
    ROUND(SUM(total) / SUM(quantity), 2)       AS revenue_per_unit
FROM sales
GROUP BY product_line
ORDER BY units_sold DESC;


-- ============================================================
-- SECTION 3: CUSTOMER ANALYSIS
-- ============================================================

-- C1. Revenue contribution by client type
SELECT
    client_type,
    COUNT(*)                 AS orders,
    ROUND(SUM(total), 2)     AS revenue,
    ROUND(SUM(total) * 100.0 / SUM(SUM(total)) OVER (), 2) AS pct_of_total_revenue
FROM sales
GROUP BY client_type
ORDER BY revenue DESC;

-- C2. Average order value by client type
SELECT
    client_type,
    ROUND(AVG(total), 2) AS avg_order_value
FROM sales
GROUP BY client_type
ORDER BY avg_order_value DESC;

-- C3. Best-performing warehouse for each client type
WITH client_warehouse AS (
    SELECT
        client_type,
        warehouse,
        SUM(total) AS revenue,
        RANK() OVER (PARTITION BY client_type ORDER BY SUM(total) DESC) AS revenue_rank
    FROM sales
    GROUP BY client_type, warehouse
)
SELECT client_type, warehouse, revenue
FROM client_warehouse
WHERE revenue_rank = 1;


-- ============================================================
-- SECTION 4: TIME SERIES ANALYSIS
-- ============================================================

-- T1. Monthly revenue trend
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS month,
    COUNT(*)                         AS orders,
    ROUND(SUM(total), 2)             AS revenue
FROM sales
GROUP BY month
ORDER BY month;

-- T2. Highest and lowest revenue months
SELECT month, revenue FROM (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        SUM(total) AS revenue
    FROM sales
    GROUP BY month
) monthly
ORDER BY revenue DESC;
-- Highest = first row, lowest = last row of the result set.

-- T3. Month-over-month growth/decline by warehouse
WITH warehouse_month AS (
    SELECT
        warehouse,
        DATE_FORMAT(order_date, '%Y-%m') AS month,
        SUM(total) AS revenue
    FROM sales
    GROUP BY warehouse, month
)
SELECT
    warehouse,
    month,
    revenue,
    revenue - LAG(revenue) OVER (PARTITION BY warehouse ORDER BY month) AS mom_change,
    ROUND(
        (revenue - LAG(revenue) OVER (PARTITION BY warehouse ORDER BY month)) * 100.0
        / LAG(revenue) OVER (PARTITION BY warehouse ORDER BY month), 2
    ) AS mom_pct_change
FROM warehouse_month
ORDER BY warehouse, month;

-- T4. Overall revenue growth trend (cumulative + rolling 7-day avg)
WITH daily AS (
    SELECT order_date, SUM(total) AS revenue
    FROM sales
    GROUP BY order_date
)
SELECT
    order_date,
    revenue,
    ROUND(AVG(revenue) OVER (
        ORDER BY order_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_7day_avg,
    ROUND(SUM(revenue) OVER (ORDER BY order_date), 2) AS cumulative_revenue
FROM daily
ORDER BY order_date;


-- ============================================================
-- SECTION 5: PAYMENT ANALYSIS
-- ============================================================

-- PM1. Payment method usage frequency
SELECT
    payment,
    COUNT(*) AS orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM sales
GROUP BY payment
ORDER BY orders DESC;

-- PM2. Revenue by payment method
SELECT
    payment,
    ROUND(SUM(total), 2) AS revenue
FROM sales
GROUP BY payment
ORDER BY revenue DESC;

-- PM3. Processing fees by payment method
SELECT
    payment,
    ROUND(SUM(total * payment_fee), 2) AS fees_paid
FROM sales
GROUP BY payment
ORDER BY fees_paid DESC;

-- PM4. Percentage of total revenue lost to payment fees
SELECT
    ROUND(SUM(total * payment_fee), 2)                     AS total_fees,
    ROUND(SUM(total), 2)                                   AS total_revenue,
    ROUND(SUM(total * payment_fee) * 100.0 / SUM(total), 2) AS pct_revenue_lost_to_fees
FROM sales;


-- ============================================================
-- SECTION 6: OPERATIONAL ANALYSIS
-- ============================================================

-- O1. Warehouse with the highest order count
SELECT warehouse, COUNT(*) AS orders
FROM sales
GROUP BY warehouse
ORDER BY orders DESC;

-- O2. Warehouse with the highest average quantity per order
SELECT warehouse, ROUND(AVG(quantity), 2) AS avg_quantity_per_order
FROM sales
GROUP BY warehouse
ORDER BY avg_quantity_per_order DESC;

-- O3. Most efficient warehouse by revenue per order
SELECT
    warehouse,
    ROUND(SUM(total) / COUNT(*), 2) AS revenue_per_order
FROM sales
GROUP BY warehouse
ORDER BY revenue_per_order DESC;


-- ============================================================
-- SECTION 7: ADVANCED BUSINESS INSIGHTS
-- ============================================================

-- A1. Product lines worth additional inventory investment
-- (high revenue-per-unit AND healthy total revenue = efficient use of shelf space)
SELECT
    product_line,
    SUM(quantity)                        AS units_sold,
    ROUND(SUM(total), 2)                 AS revenue,
    ROUND(SUM(total) / SUM(quantity), 2) AS revenue_per_unit
FROM sales
GROUP BY product_line
ORDER BY revenue_per_unit DESC;

-- A2. Warehouses underperforming vs. the company average order value
WITH warehouse_aov AS (
    SELECT warehouse, SUM(total) / COUNT(*) AS aov
    FROM sales
    GROUP BY warehouse
),
company_avg AS (
    SELECT SUM(total) / COUNT(*) AS company_aov FROM sales
)
SELECT
    warehouse,
    ROUND(aov, 2)          AS warehouse_aov,
    ROUND(company_aov, 2)  AS company_aov,
    ROUND(aov - company_aov, 2) AS diff_vs_company
FROM warehouse_aov, company_avg
ORDER BY diff_vs_company ASC;

-- A3. Highest-revenue warehouse x product line combinations
SELECT
    warehouse,
    product_line,
    ROUND(SUM(total), 2) AS revenue
FROM sales
GROUP BY warehouse, product_line
ORDER BY revenue DESC
LIMIT 10;

-- A4. Warehouse management should prioritize for improvement
-- (lowest revenue share, lowest AOV, and negative MoM trend -> see T3 + A2)
SELECT
    warehouse,
    COUNT(*)                              AS orders,
    ROUND(SUM(total), 2)                  AS revenue,
    ROUND(SUM(total) * 100.0 / SUM(SUM(total)) OVER (), 2) AS pct_of_total_revenue,
    ROUND(AVG(total), 2)                  AS avg_order_value
FROM sales
GROUP BY warehouse
ORDER BY revenue ASC;

-- A5. Client type x product line revenue (identify growth whitespace)
SELECT
    client_type,
    product_line,
    COUNT(*)              AS orders,
    ROUND(SUM(total), 2)  AS revenue,
    ROUND(SUM(total) / COUNT(*), 2) AS avg_order_value
FROM sales
GROUP BY client_type, product_line
ORDER BY client_type, revenue DESC;
