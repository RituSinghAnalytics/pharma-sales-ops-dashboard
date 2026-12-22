-- 07: Final reporting view used by Power BI
USE PharmaSalesOps;
GO
CREATE OR ALTER VIEW dbo.vw_fact_sales AS
SELECT
    order_id,
    order_date_clean AS order_date,
    product_key,
    distributor_key,
    TRY_CAST(geo_id AS INT) AS geo_id,
    quantity_clean AS quantity,
    TRY_CAST(unit_price AS DECIMAL(18,2)) AS unit_price,
    TRY_CAST(discount_pct AS DECIMAL(5,2)) AS discount_pct,
    net_revenue_clean AS net_revenue,
    TRY_CAST(cogs AS DECIMAL(18,2)) AS cogs,
    net_revenue_clean - TRY_CAST(cogs AS DECIMAL(18,2)) AS gross_margin,
    return_flag_clean AS return_flag,
    return_reason,
    TRY_CAST(payment_days AS INT) AS payment_days,
    order_status,
    TRY_CAST(delivery_days AS INT) AS delivery_days,
    dq_flag
FROM dbo.fact_sales_clean;
GO

-- Sanity check
SELECT COUNT(*) AS total_rows,
       SUM(net_revenue) AS total_revenue,
       SUM(gross_margin) AS total_margin
FROM dbo.vw_fact_sales;
GO