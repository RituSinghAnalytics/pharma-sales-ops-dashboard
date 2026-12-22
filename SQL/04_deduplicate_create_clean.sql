-- 04: Check duplicates and create the de-duplicated clean table
USE PharmaSalesOps;
GO
-- Duplicate check
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_orders
FROM dbo.fact_sales_raw;
GO

-- Keep one row per order_id
IF OBJECT_ID('dbo.fact_sales_clean', 'U') IS NOT NULL
    DROP TABLE dbo.fact_sales_clean;
GO
SELECT *
INTO dbo.fact_sales_clean
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY (SELECT NULL)) AS rn
    FROM dbo.fact_sales_raw
) t
WHERE rn = 1;
GO
ALTER TABLE dbo.fact_sales_clean DROP COLUMN rn;
GO
SELECT COUNT(*) AS clean_rows FROM dbo.fact_sales_clean;
GO