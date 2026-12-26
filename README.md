# SQL Data Warehouse Project

## Problem

Business data is often stored in separate CRM and ERP sources with inconsistent formats, duplicate records, missing values, unclear codes, and incompatible date and currency fields. Analysts cannot safely use this raw data directly because it may contain invalid dates, blank names, inconsistent gender and country values, incorrect sales calculations, or broken relationships between customers, products, and sales.

This project solves that problem by building a SQL data warehouse that separates raw data, cleaned data, and reporting-ready data into a clear Bronze-Silver-Gold structure.

## What I Built

I created a MySQL data warehouse project that:

- Loads raw CRM and ERP CSV data into Bronze tables.
- Cleans, standardizes, validates, and enriches CRM and ERP data in the Silver layer.
- Builds customer and product dimensions and a sales fact view in the Gold layer.
- Uses a star-schema design for reporting and analytics.
- Includes SQL quality checks for Silver and Gold data.
- Records batch and table execution information for traceability.

## Architecture

```text
CRM CSV files  ----+
                   |
ERP CSV files  -----+--> Bronze Layer --> Silver Layer --> Gold Star Schema
                           Raw data         Clean data       Reporting views
```

### Bronze Layer

The Bronze layer is the landing area for source data. It uses six tables for:

- CRM customer information
- CRM product information
- CRM sales details
- ERP customer data
- ERP location data
- ERP product category data

The `load_bronze()` procedure validates the loaded tables, counts records, measures execution time, and reports successes or SQL errors.

### Silver Layer

The Silver layer transforms the raw data into standardized and usable tables. The transformations include:

- Trimming text fields
- Removing duplicate customer records
- Converting codes such as `S`, `M`, `F`, and `M` into readable values
- Converting `YYYYMMDD` values into date fields
- Replacing invalid or future birthdates with `NULL`
- Standardizing country and gender values
- Creating product category keys and product lifecycle dates
- Recalculating missing or invalid sales and price values
- Adding warehouse timestamps to loaded records

### Gold Layer

The Gold layer provides analytics-ready views:

- `gold_dim_customers`: combined CRM and ERP customer information
- `gold_dim_products`: current product information with category details
- `gold_fact_sales`: sales records connected to customer and product dimensions

The dimensions and fact view form a star schema that can be used for customer, product, regional, and sales analysis.

## How the Problem Is Solved

1. **Raw data is isolated:** CRM and ERP records are first loaded into the Bronze layer without being mixed with cleaned data.
2. **Source data is standardized:** The Silver transformation procedure removes formatting differences and converts abbreviated or inconsistent values.
3. **Invalid values are controlled:** The project replaces unusable dates, missing costs, invalid sales values, and unknown categories with defined fallback values or `NULL`.
4. **Entities are connected:** CRM and ERP customer keys, product keys, and sales references are joined during Gold view creation.
5. **Business keys become reporting keys:** Surrogate customer and product keys are generated for the star-schema dimensions.
6. **Data quality is tested:** SQL checks verify uniqueness, referential integrity, date ranges, formatting, standardized values, and sales calculations.

## Project Structure

```text
scripts/
├── int_database.sql
├── bronze/
│   ├── ddl_bronze.sql
│   ├── 01_bronze_layer_setup.sql
│   └── 02_bronze_layer_data_loading.sql
├── silver/
│   ├── 01_silver_layer_ddl.sql
│   └── 02_silvere_layer_data_loading.sql
└── gold/
    └── gold_layer_view.sql
tests/
├── silver_quality_check.sql
└── gold_quality_checks.sql
datasets/
└── placeholder
├── source_crm/
│   ├── cust_info.csv
│   ├── prd_info.csv
│   └── sales_details.csv
└── source_erp/
    ├── CUST_AZ12.csv
    ├── LOC_A101.csv
    └── PX_CAT_G1V2.csv
```

## Running the Project

### Requirements

- MySQL 8.0 or newer
- A MySQL client with `LOCAL INFILE` support
- CRM and ERP CSV source files

### Execution Order

Run the SQL scripts in this order:

1. `scripts/int_database.sql`
2. `scripts/bronze/ddl_bronze.sql`
3. `scripts/bronze/02_bronze_layer_data_loading.sql`
4. `scripts/bronze/01_bronze_layer_setup.sql`
5. `scripts/silver/01_silver_layer_ddl.sql`
6. `scripts/silver/02_silvere_layer_data_loading.sql`
7. `scripts/gold/gold_layer_view.sql`
8. `tests/silver_quality_check.sql`
9. `tests/gold_quality_checks.sql`

For the best results, run each script in a MySQL client while connected to the `datawarehouse` database.

## CSV Setup

The Bronze loading script expects CRM and ERP CSV files under separate source folders. The current loading script contains an example Windows path:

```text
C:/Users/Dell/Desktop/SQL-DATA-WAREHOUSE PROJECT/datasets/
```

Update each `LOAD DATA LOCAL INFILE` path to the location of your own source files before running it. Source files should be placed under `datasets/source_crm/` and `datasets/source_erp/`, or the script should be adjusted to match the directory used in your environment.

Enable local file loading if required:

```sql
SET GLOBAL local_infile = 1;
```

The server and client must also permit `LOCAL INFILE`.

> The source CSV files are not currently included in this repository. Only placeholder files are present in the `datasets` directory.

## Data Quality Validation

The Silver checks validate:

- Duplicate and missing primary keys
- Leading or trailing spaces
- Standardized categorical values
- Invalid date ranges
- Invalid sales and price relationships
- Product and customer consistency

The Gold checks validate:

- Unique surrogate customer and product keys
- Fact rows with missing customer or product matches
- Star-schema relationship integrity

## Technology

- MySQL 8.0
- SQL stored procedures
- Views
- Window functions
- CSV loading with `LOAD DATA LOCAL INFILE`
- Data quality testing in SQL

## License

This project is licensed under the terms in `LICENSE`.
