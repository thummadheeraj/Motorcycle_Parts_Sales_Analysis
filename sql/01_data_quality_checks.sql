-- ============================================================
-- Motorcycle Parts Sales Analysis
-- 01_data_quality_checks.sql
-- Validates the sales data before analysis. Assumes the `sales`
-- table has already been imported into MySQL. Every check below
-- is expected to return zero rows on a clean dataset.
-- ============================================================

USE motorcycle_parts_sales;

-- 1. Duplicate order numbers
SELECT order_number, COUNT(*) AS occurrences
FROM sales
GROUP BY order_number
HAVING COUNT(*) > 1;

-- 2. Missing values in required fields
SELECT *
FROM sales
WHERE order_number IS NULL
   OR order_date IS NULL
   OR warehouse IS NULL
   OR client_type IS NULL
   OR product_line IS NULL
   OR quantity IS NULL
   OR unit_price IS NULL
   OR total IS NULL
   OR payment IS NULL;

-- 3. total should equal quantity * unit_price (allow 1 cent rounding)
SELECT order_number, quantity, unit_price, total,
       ROUND(quantity * unit_price, 2) AS expected_total
FROM sales
WHERE ABS(total - ROUND(quantity * unit_price, 2)) > 0.01;

-- 4. Negative or zero quantities / prices
SELECT *
FROM sales
WHERE quantity <= 0 OR unit_price <= 0;

-- 5. Unexpected category values
SELECT DISTINCT warehouse FROM sales;
SELECT DISTINCT client_type FROM sales;
SELECT DISTINCT product_line FROM sales;
SELECT DISTINCT payment FROM sales;

-- 6. payment_fee should be a fixed rate per payment method
SELECT payment, GROUP_CONCAT(DISTINCT payment_fee) AS fee_rates
FROM sales
GROUP BY payment;
