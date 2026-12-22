-- 06: Cleaning transformations on fact_sales_clean
-- Run only right after 04 (04 recreates the table, so the ALTER statements do not clash)
USE PharmaSalesOps;
GO

-- 1. Clean order_date (dd/mm/yyyy when day > 12, otherwise mm/dd/yyyy or ISO)
ALTER TABLE dbo.fact_sales_clean ADD order_date_clean DATE;
GO
UPDATE dbo.fact_sales_clean
SET order_date_clean = CASE
    WHEN order_date LIKE '[0-3][0-9]/[0-1][0-9]/[0-9][0-9][0-9][0-9]'
         AND CAST(LEFT(order_date,2) AS INT) > 12
        THEN TRY_CONVERT(DATE, order_date, 103)
    ELSE TRY_CONVERT(DATE, order_date, 101)
END;
GO
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN order_date_clean IS NULL THEN 1 ELSE 0 END) AS still_null,
    MIN(order_date_clean) AS min_date,
    MAX(order_date_clean) AS max_date
FROM dbo.fact_sales_clean;
GO

-- 2. Clean quantity (recover missing/zero from revenue, make negatives positive)
ALTER TABLE dbo.fact_sales_clean ADD quantity_clean INT;
GO
UPDATE dbo.fact_sales_clean
SET quantity_clean = CASE
    WHEN TRY_CAST(quantity AS INT) IS NULL OR TRY_CAST(quantity AS INT) = 0
        THEN ROUND(TRY_CAST(net_revenue AS FLOAT) /
             NULLIF(TRY_CAST(unit_price AS FLOAT) * (1 - TRY_CAST(discount_pct AS FLOAT)/100.0), 0), 0)
    ELSE ABS(TRY_CAST(quantity AS INT))
END;
GO

-- 3. Clean net_revenue and flag recomputed rows
ALTER TABLE dbo.fact_sales_clean ADD net_revenue_clean DECIMAL(18,2), dq_flag VARCHAR(30);
GO
UPDATE dbo.fact_sales_clean
SET net_revenue_clean = CASE
        WHEN quantity_clean IS NOT NULL AND TRY_CAST(discount_pct AS FLOAT) IS NOT NULL
             AND ABS(quantity_clean * TRY_CAST(unit_price AS FLOAT) * (1 - TRY_CAST(discount_pct AS FLOAT)/100.0)
                     - TRY_CAST(net_revenue AS FLOAT)) > 1
            THEN ROUND(quantity_clean * TRY_CAST(unit_price AS FLOAT) * (1 - TRY_CAST(discount_pct AS FLOAT)/100.0), 2)
        ELSE TRY_CAST(net_revenue AS DECIMAL(18,2))
    END,
    dq_flag = CASE
        WHEN quantity_clean IS NULL THEN 'qty_unrecoverable'
        WHEN TRY_CAST(discount_pct AS FLOAT) IS NOT NULL
             AND ABS(quantity_clean * TRY_CAST(unit_price AS FLOAT) * (1 - TRY_CAST(discount_pct AS FLOAT)/100.0)
                     - TRY_CAST(net_revenue AS FLOAT)) > 1
            THEN 'revenue_recomputed'
    END;
GO
SELECT dq_flag, COUNT(*) AS rows_count
FROM dbo.fact_sales_clean
GROUP BY dq_flag;
GO

-- 4. Standardise return_flag to Yes / No
ALTER TABLE dbo.fact_sales_clean ADD return_flag_clean VARCHAR(3);
GO
UPDATE dbo.fact_sales_clean
SET return_flag_clean = CASE
    WHEN UPPER(LTRIM(RTRIM(return_flag))) IN ('Y','YES') THEN 'Yes'
    WHEN UPPER(LTRIM(RTRIM(return_flag))) IN ('N','NO') THEN 'No'
END;
GO
SELECT return_flag_clean, COUNT(*) AS cnt
FROM dbo.fact_sales_clean
GROUP BY return_flag_clean;
GO

-- 5. Numeric keys for joining with the dimension tables
ALTER TABLE dbo.fact_sales_clean ADD product_key INT, distributor_key INT;
GO
UPDATE dbo.fact_sales_clean
SET product_key = TRY_CAST(SUBSTRING(LTRIM(RTRIM(product_id)), 2, 10) AS INT),
    distributor_key = TRY_CAST(SUBSTRING(LTRIM(RTRIM(distributor_id)), 2, 10) AS INT);
GO

-- 6. Orphan key check against the dimensions (all should be 0)
SELECT
    SUM(CASE WHEN p.product_id IS NULL THEN 1 ELSE 0 END) AS orphan_product,
    SUM(CASE WHEN d.distributor_id IS NULL THEN 1 ELSE 0 END) AS orphan_distributor,
    SUM(CASE WHEN s.product_key IS NULL OR s.distributor_key IS NULL THEN 1 ELSE 0 END) AS bad_key_rows
FROM dbo.fact_sales_clean s
LEFT JOIN dbo.dim_product p ON s.product_key = CAST(p.product_id AS INT)
LEFT JOIN dbo.dim_distributor d ON s.distributor_key = CAST(d.distributor_id AS INT);
GO