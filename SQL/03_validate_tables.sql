-- 03: Validate that all tables are loaded (row counts)
-- One-time fix already applied: EXEC sp_rename 'dbo.fact_target', 'fact_targets';
USE PharmaSalesOps;
GO
SELECT 'dim_date' AS table_name, COUNT(*) AS total_rows FROM dbo.dim_date
UNION ALL SELECT 'dim_distributor', COUNT(*) FROM dbo.dim_distributor
UNION ALL SELECT 'dim_product', COUNT(*) FROM dbo.dim_product
UNION ALL SELECT 'dim_geography', COUNT(*) FROM dbo.dim_geography
UNION ALL SELECT 'dim_plant', COUNT(*) FROM dbo.dim_plant
UNION ALL SELECT 'fact_targets', COUNT(*) FROM dbo.fact_targets
UNION ALL SELECT 'fact_inventory_production', COUNT(*) FROM dbo.fact_inventory_production
UNION ALL SELECT 'fact_sales_raw', COUNT(*) FROM dbo.fact_sales_raw;
GO