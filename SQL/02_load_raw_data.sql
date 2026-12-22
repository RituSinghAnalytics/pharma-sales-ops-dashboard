-- 02: Load the CSV into the raw table
-- Note: the CSV uses LF row terminators (0x0a); CR left in the last column is removed afterwards
USE PharmaSalesOps;
GO
TRUNCATE TABLE dbo.fact_sales_raw;
GO
BULK INSERT dbo.fact_sales_raw
FROM 'C:\Data\fact_sales_raw.csv'
WITH (
    FIRSTROW = 2,
    FORMAT = 'CSV',
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO
UPDATE dbo.fact_sales_raw
SET delivery_days = REPLACE(delivery_days, CHAR(13), '');
GO
SELECT COUNT(*) AS total_rows FROM dbo.fact_sales_raw;
SELECT TOP 5 order_id, order_date, quantity, delivery_days FROM dbo.fact_sales_raw;