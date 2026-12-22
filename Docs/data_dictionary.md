# Data Dictionary

Database: `PharmaSalesOps` (SQL Server)

## Data Flow

`fact_sales_raw.csv` → `dbo.fact_sales_raw` → `dbo.fact_sales_clean` → `dbo.vw_fact_sales` → Power BI

## Tables Overview

| Table / View | Type | Description |
|---|---|---|
| `fact_sales_raw` | Raw table | Sales orders loaded as text from CSV, no cleaning |
| `fact_sales_clean` | Staging table | De-duplicated orders with cleaned columns added |
| `vw_fact_sales` | View (fact) | Final sales fact used by Power BI |
| `fact_targets` | Fact table | Sales targets |
| `fact_inventory_production` | Fact table | Inventory and production data |
| `dim_date` | Dimension | Calendar dates |
| `dim_product` | Dimension | Product details (for example brand name, therapeutic area) |
| `dim_distributor` | Dimension | Distributor details (for example distributor name, geography) |
| `dim_geography` | Dimension | Geography details |
| `dim_plant` | Dimension | Plant details |

## vw_fact_sales (Final Sales Fact)

| Column | Type | Description |
|---|---|---|
| `order_id` | VARCHAR | Unique order identifier (one row per order) |
| `order_date` | DATE | Order date after format cleaning |
| `product_key` | INT | Numeric product key, joins to `dim_product` |
| `distributor_key` | INT | Numeric distributor key, joins to `dim_distributor` |
| `geo_id` | INT | Geography key, joins to `dim_geography` |
| `quantity` | INT | Units sold (missing or zero values recovered, negatives made positive) |
| `unit_price` | DECIMAL(18,2) | Price per unit before discount |
| `discount_pct` | DECIMAL(5,2) | Discount percentage |
| `net_revenue` | DECIMAL(18,2) | Revenue after discount (recomputed where the source value was wrong) |
| `cogs` | DECIMAL(18,2) | Cost of goods sold |
| `gross_margin` | DECIMAL(18,2) | `net_revenue - cogs` |
| `return_flag` | VARCHAR(3) | Yes / No |
| `return_reason` | VARCHAR(100) | Reason for return |
| `payment_days` | INT | Days taken to receive payment |
| `order_status` | VARCHAR(30) | Order status |
| `delivery_days` | INT | Days taken to deliver |
| `dq_flag` | VARCHAR(30) | Data quality flag (see below) |

## Data Quality Flag (dq_flag)

| Value | Meaning |
|---|---|
| `revenue_recomputed` | Source net revenue did not match quantity x price x (1 - discount), so it was recalculated |
| `qty_unrecoverable` | Quantity could not be recovered |
| NULL | No issue found |

## Cleaning Rules

- Duplicate orders: one row kept per `order_id`.
- Dates: the source has mixed formats; values with day greater than 12 are read as dd/mm/yyyy, others as mm/dd/yyyy or ISO.
- Quantity: missing or zero is derived from net revenue / (unit price x (1 - discount)); negative values are converted to positive.
- Return flag: Y / YES become Yes, N / NO become No.
- Keys: `product_key` and `distributor_key` are the numeric part of `product_id` and `distributor_id` (the first character is removed).

## Relationships

| From (`vw_fact_sales`) | To |
|---|---|
| `product_key` | `dim_product.product_id` |
| `distributor_key` | `dim_distributor.distributor_id` |
| `geo_id` | `dim_geography.geo_id` |
| `order_date` | `dim_date` (date column) |