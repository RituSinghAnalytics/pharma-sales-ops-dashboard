-- 05: Data quality checks on fact_sales_clean (read-only, no changes)
USE PharmaSalesOps;
GO

-- 1. Null / blank values per column
SELECT
    SUM(CASE WHEN order_id IS NULL OR LTRIM(RTRIM(order_id)) = '' THEN 1 ELSE 0 END) AS null_order,
    SUM(CASE WHEN order_date IS NULL OR LTRIM(RTRIM(order_date)) = '' THEN 1 ELSE 0 END) AS null_date,
    SUM(CASE WHEN distributor_id IS NULL OR LTRIM(RTRIM(distributor_id)) = '' THEN 1 ELSE 0 END) AS null_distributor,
    SUM(CASE WHEN product_id IS NULL OR LTRIM(RTRIM(product_id)) = '' THEN 1 ELSE 0 END) AS null_product,
    SUM(CASE WHEN geo_id IS NULL OR LTRIM(RTRIM(geo_id)) = '' THEN 1 ELSE 0 END) AS null_geo,
    SUM(CASE WHEN quantity IS NULL OR LTRIM(RTRIM(quantity)) = '' THEN 1 ELSE 0 END) AS null_quantity,
    SUM(CASE WHEN discount_pct IS NULL OR LTRIM(RTRIM(discount_pct)) = '' THEN 1 ELSE 0 END) AS null_discount,
    SUM(CASE WHEN unit_price IS NULL OR LTRIM(RTRIM(unit_price)) = '' THEN 1 ELSE 0 END) AS null_price,
    SUM(CASE WHEN net_revenue IS NULL OR LTRIM(RTRIM(net_revenue)) = '' THEN 1 ELSE 0 END) AS null_revenue,
    SUM(CASE WHEN cogs IS NULL OR LTRIM(RTRIM(cogs)) = '' THEN 1 ELSE 0 END) AS null_cogs,
    SUM(CASE WHEN return_flag IS NULL OR LTRIM(RTRIM(return_flag)) = '' THEN 1 ELSE 0 END) AS null_return_flag,
    SUM(CASE WHEN payment_days IS NULL OR LTRIM(RTRIM(payment_days)) = '' THEN 1 ELSE 0 END) AS null_payment_days,
    SUM(CASE WHEN order_status IS NULL OR LTRIM(RTRIM(order_status)) = '' THEN 1 ELSE 0 END) AS null_status,
    SUM(CASE WHEN delivery_days IS NULL OR LTRIM(RTRIM(delivery_days)) = '' THEN 1 ELSE 0 END) AS null_delivery
FROM dbo.fact_sales_clean;
GO

-- 2. Invalid data types and non-positive values
SELECT
    SUM(CASE WHEN TRY_CAST(quantity AS INT) IS NULL THEN 1 ELSE 0 END) AS bad_quantity,
    SUM(CASE WHEN TRY_CAST(unit_price AS DECIMAL(18,2)) IS NULL THEN 1 ELSE 0 END) AS bad_price,
    SUM(CASE WHEN TRY_CAST(net_revenue AS DECIMAL(18,2)) IS NULL THEN 1 ELSE 0 END) AS bad_revenue,
    SUM(CASE WHEN TRY_CAST(cogs AS DECIMAL(18,2)) IS NULL THEN 1 ELSE 0 END) AS bad_cogs,
    SUM(CASE WHEN TRY_CAST(order_date AS DATE) IS NULL THEN 1 ELSE 0 END) AS bad_date,
    SUM(CASE WHEN TRY_CAST(quantity AS INT) <= 0 THEN 1 ELSE 0 END) AS qty_zero_or_neg,
    SUM(CASE WHEN TRY_CAST(net_revenue AS DECIMAL(18,2)) < 0 THEN 1 ELSE 0 END) AS neg_revenue
FROM dbo.fact_sales_clean;
GO

-- 3. Date formats (yyyy-mm-dd vs dd/mm/yyyy vs other)
SELECT
    SUM(CASE WHEN TRY_CONVERT(DATE, order_date, 23) IS NOT NULL THEN 1 ELSE 0 END) AS fmt_yyyy_mm_dd,
    SUM(CASE WHEN order_date LIKE '[0-3][0-9]/[0-1][0-9]/[0-9][0-9][0-9][0-9]' THEN 1 ELSE 0 END) AS fmt_dd_mm_yyyy,
    SUM(CASE WHEN TRY_CONVERT(DATE, order_date, 23) IS NULL
              AND order_date NOT LIKE '[0-3][0-9]/[0-1][0-9]/[0-9][0-9][0-9][0-9]' THEN 1 ELSE 0 END) AS other_format
FROM dbo.fact_sales_clean;
GO

-- 4. Slash dates: which part is the day and which is the month
SELECT
    SUM(CASE WHEN CAST(LEFT(order_date,2) AS INT) > 12 THEN 1 ELSE 0 END) AS first_part_gt12,
    SUM(CASE WHEN CAST(SUBSTRING(order_date,4,2) AS INT) > 12 THEN 1 ELSE 0 END) AS second_part_gt12,
    SUM(CASE WHEN CAST(LEFT(order_date,2) AS INT) <= 12
              AND CAST(SUBSTRING(order_date,4,2) AS INT) <= 12 THEN 1 ELSE 0 END) AS ambiguous
FROM dbo.fact_sales_clean
WHERE order_date LIKE '[0-3][0-9]/[0-1][0-9]/[0-9][0-9][0-9][0-9]';
GO

-- 5. Distinct values of categorical columns
SELECT 'order_status' AS col, order_status AS val, COUNT(*) AS cnt FROM dbo.fact_sales_clean GROUP BY order_status
UNION ALL
SELECT 'return_flag', return_flag, COUNT(*) FROM dbo.fact_sales_clean GROUP BY return_flag
UNION ALL
SELECT 'return_reason', return_reason, COUNT(*) FROM dbo.fact_sales_clean GROUP BY return_reason
ORDER BY col, cnt DESC;
GO

-- 6. Numeric ranges
SELECT 'discount_pct' AS col, MIN(TRY_CAST(discount_pct AS FLOAT)) AS min_v, MAX(TRY_CAST(discount_pct AS FLOAT)) AS max_v, AVG(TRY_CAST(discount_pct AS FLOAT)) AS avg_v FROM dbo.fact_sales_clean
UNION ALL SELECT 'unit_price', MIN(TRY_CAST(unit_price AS FLOAT)), MAX(TRY_CAST(unit_price AS FLOAT)), AVG(TRY_CAST(unit_price AS FLOAT)) FROM dbo.fact_sales_clean
UNION ALL SELECT 'cogs', MIN(TRY_CAST(cogs AS FLOAT)), MAX(TRY_CAST(cogs AS FLOAT)), AVG(TRY_CAST(cogs AS FLOAT)) FROM dbo.fact_sales_clean
UNION ALL SELECT 'payment_days', MIN(TRY_CAST(payment_days AS FLOAT)), MAX(TRY_CAST(payment_days AS FLOAT)), AVG(TRY_CAST(payment_days AS FLOAT)) FROM dbo.fact_sales_clean
UNION ALL SELECT 'delivery_days', MIN(TRY_CAST(delivery_days AS FLOAT)), MAX(TRY_CAST(delivery_days AS FLOAT)), AVG(TRY_CAST(delivery_days AS FLOAT)) FROM dbo.fact_sales_clean;
GO