-- 01: Create raw landing table (all columns as text so the CSV loads without type errors)
USE PharmaSalesOps;
GO
IF OBJECT_ID('dbo.fact_sales_raw', 'U') IS NOT NULL
    DROP TABLE dbo.fact_sales_raw;
GO
CREATE TABLE dbo.fact_sales_raw (
    order_id        VARCHAR(20),
    order_date      VARCHAR(30),
    distributor_id  VARCHAR(20),
    product_id      VARCHAR(20),
    geo_id          VARCHAR(20),
    quantity        VARCHAR(20),
    discount_pct    VARCHAR(20),
    unit_price      VARCHAR(30),
    net_revenue     VARCHAR(30),
    cogs            VARCHAR(30),
    gross_margin    VARCHAR(30),
    return_flag     VARCHAR(10),
    return_reason   VARCHAR(100),
    payment_days    VARCHAR(20),
    order_status    VARCHAR(30),
    delivery_days   VARCHAR(20)
);
GO