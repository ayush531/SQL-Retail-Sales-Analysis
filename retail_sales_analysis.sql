-- SQL Retail Sales Analysis
-- Dialect: MySQL 8+
-- Expected table: retail_sales
-- Expected columns:
-- transaction_id, sale_date, customer_id, customer_type, gender,
-- product_line, unit_price, quantity, payment, rating
--
-- Update table/column names to match your actual dataset before running.

-- 1. Overall business KPIs
SELECT
    ROUND(SUM(unit_price * quantity), 2) AS total_sales,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND(SUM(unit_price * quantity) / NULLIF(COUNT(DISTINCT transaction_id), 0), 2)
        AS average_transaction_value,
    ROUND(AVG(rating), 2) AS average_rating
FROM retail_sales;

-- 2. Sales by product line
SELECT
    product_line,
    ROUND(SUM(unit_price * quantity), 2) AS total_sales,
    SUM(quantity) AS units_sold,
    COUNT(DISTINCT transaction_id) AS transactions
FROM retail_sales
GROUP BY product_line
ORDER BY total_sales DESC;

-- 3. Sales by customer type
SELECT
    customer_type,
    ROUND(SUM(unit_price * quantity), 2) AS total_sales,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY customer_type
ORDER BY total_sales DESC;

-- 4. Sales by payment method
SELECT
    payment,
    ROUND(SUM(unit_price * quantity), 2) AS total_sales,
    COUNT(*) AS transaction_rows
FROM retail_sales
GROUP BY payment
ORDER BY total_sales DESC;

-- 5. Monthly sales trend
SELECT
    DATE_FORMAT(sale_date, '%Y-%m') AS sales_month,
    ROUND(SUM(unit_price * quantity), 2) AS monthly_sales
FROM retail_sales
GROUP BY DATE_FORMAT(sale_date, '%Y-%m')
ORDER BY sales_month;

-- 6. Average rating by product line
SELECT
    product_line,
    ROUND(AVG(rating), 2) AS average_rating,
    COUNT(*) AS rated_rows
FROM retail_sales
WHERE rating IS NOT NULL
GROUP BY product_line
ORDER BY average_rating DESC;

-- 7. Top 5 customers by sales
SELECT
    customer_id,
    ROUND(SUM(unit_price * quantity), 2) AS customer_sales,
    COUNT(DISTINCT transaction_id) AS transactions
FROM retail_sales
GROUP BY customer_id
ORDER BY customer_sales DESC
LIMIT 5;

-- 8. Sales contribution by product line
WITH product_sales AS (
    SELECT
        product_line,
        SUM(unit_price * quantity) AS total_sales
    FROM retail_sales
    GROUP BY product_line
)
SELECT
    product_line,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(100 * total_sales / NULLIF(SUM(total_sales) OVER (), 0), 2)
        AS sales_contribution_percent
FROM product_sales
ORDER BY total_sales DESC;
