# Project Overview

## Project Title
Pharma Sales Operations Dashboard

## Objective
Build an end-to-end analytics solution that cleans pharmaceutical sales data in SQL Server and presents sales, margin, returns, targets and operations performance in a Power BI dashboard.

## Tools Used
- SQL Server (data loading, cleaning, reporting view)
- Power BI (data model, DAX measures, dashboard)
- GitHub (version control and documentation)

## Data Sources

| Table / View | Description |
|---|---|
| `fact_sales_raw` | Raw sales orders loaded from `fact_sales_raw.csv` |
| `fact_targets` | Sales targets |
| `fact_inventory_production` | Inventory and production data |
| `dim_date`, `dim_product`, `dim_distributor`, `dim_geography`, `dim_plant` | Dimension tables |

## Workflow

1. Create the raw table and load the CSV into SQL Server.
2. Validate row counts of all tables.
3. Remove duplicate orders and create `fact_sales_clean`.
4. Run data quality checks (nulls, data types, date formats, categories, ranges).
5. Clean dates, quantity, net revenue, return flag and join keys.
6. Create the reporting view `vw_fact_sales`.
7. Load `vw_fact_sales` and the dimension tables into Power BI, build relationships and DAX measures.
8. Design the dashboard and publish the report and screenshots.

## Data Quality Handling

- Duplicate orders were removed (one row per `order_id`).
- Mixed date formats were standardised.
- Missing, zero and negative quantities were corrected using price and revenue.
- Net revenue was recalculated where it did not match quantity x price x (1 - discount); such rows are marked in `dq_flag`.
- Return flag values were standardised to Yes / No.

## Business Areas Covered

- Sales and net revenue
- Gross margin (net revenue minus COGS)
- Discounts
- Returns and return reasons
- Payment days and delivery days
- Order status
- Sales vs targets
- Inventory and production

## Repository Structure

| Folder | Content |
|---|---|
| `SQL` | Numbered SQL scripts (01 to 07), run in order |
| `Report` | Power BI report file |
| `PDF` | PDF export of the dashboard |
| `Screenshots` | Dashboard screenshots |
| `Docs` | `data_dictionary.md` and `project_overview.md` |

See `Docs/data_dictionary.md` for column-level details.