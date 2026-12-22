# Pharma Sales Operations Dashboard

End-to-end analytics project: SQL Server data cleaning + Power BI dashboard for pharmaceutical sales operations.

## Project Overview

This project loads raw pharma sales orders into SQL Server, cleans and validates them, exposes a reporting view (`vw_fact_sales`) and visualises sales, margin, returns, targets and operations performance in Power BI.

## Tools Used

- SQL Server
- Power BI (DAX)
- GitHub

## Repository Structure

| Folder | Content |
|---|---|
| `SQL` | Numbered SQL scripts (01 to 07), run in order |
| `Report` | Power BI report file |
| `PDF` | PDF export of the dashboard |
| `Screenshots` | Dashboard screenshots |
| `Docs` | `data_dictionary.md` and `project_overview.md` |

## SQL Scripts

Run the scripts in the `SQL` folder in this order (SQL Server, database `PharmaSalesOps`):

| # | File | Purpose |
|---|------|---------|
| 1 | `01_create_raw_table.sql` | Create the raw landing table `fact_sales_raw` (all text columns) |
| 2 | `02_load_raw_data.sql` | Bulk load `fact_sales_raw.csv` and strip stray carriage returns |
| 3 | `03_validate_tables.sql` | Row-count check of all dimension and fact tables |
| 4 | `04_deduplicate_create_clean.sql` | Remove duplicate orders and create `fact_sales_clean` |
| 5 | `05_data_quality_checks.sql` | Check nulls, data types, date formats, categories and ranges |
| 6 | `06_clean_transformations.sql` | Fix dates, quantity, net revenue, return flag and join keys |
| 7 | `07_create_vw_fact_sales.sql` | Create the `vw_fact_sales` view consumed by Power BI |

The Power BI model reads `vw_fact_sales` together with `dim_date`, `dim_product`, `dim_distributor`, `dim_geography`, `fact_targets` and `fact_inventory_production`.

## Documentation

- [Project Overview](Docs/project_overview.md)
- [Data Dictionary](Docs/data_dictionary.md)

## Author

Ritu Singh
