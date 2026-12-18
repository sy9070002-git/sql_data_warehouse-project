
/*
===============================================================================
Project: SQL Data Warehouse
Layer: Bronze Layer
File: 02_bronze_layer_data_loading.sql
===============================================================================

Description:
    This script loads raw data from external CSV files into the
    Bronze layer tables of the datawarehouse database.

    Operations:
    1. Enables local file loading.
    2. Truncates existing Bronze table records.
    3. Imports CRM CSV files into CRM Bronze tables.
    4. Imports ERP CSV files into ERP Bronze tables.
    5. Verifies imported data using row counts.
    6. Displays a consolidated record count for all six tables.

Source Directories:
    CRM: datasets/source_crm/
    ERP: datasets/source_erp/

Important:
    Existing table data will be deleted before importing new records.
    Ensure LOCAL INFILE is enabled on both the MySQL server and client.

===============================================================================
*/

USE datawarehouse;

-- ==========================================================
-- STEP 1: ENABLE LOCAL FILE LOADING
-- ==========================================================

-- Run with appropriate privileges
SET GLOBAL local_infile = 1;


-- ==========================================================
-- STEP 2: LOAD CRM TABLES
-- ==========================================================

-- 1. CRM Customer Information

TRUNCATE TABLE bronze_crm_cust_info;

LOAD DATA LOCAL INFILE
'C:/Users/Dell/Desktop/SQL-DATA-WAREHOUSE PROJECT/datasets/source_crm/cust_info.csv'
INTO TABLE bronze_crm_cust_info
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 2. CRM Product Information

TRUNCATE TABLE bronze_crm_prd_info;

LOAD DATA LOCAL INFILE
'C:/Users/Dell/Desktop/SQL-DATA-WAREHOUSE PROJECT/datasets/source_crm/prd_info.csv'
INTO TABLE bronze_crm_prd_info
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 3. CRM Sales Details

TRUNCATE TABLE bronze_crm_sales_details;

LOAD DATA LOCAL INFILE
'C:/Users/Dell/Desktop/SQL-DATA-WAREHOUSE PROJECT/datasets/source_crm/sales_details.csv'
INTO TABLE bronze_crm_sales_details
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- ==========================================================
-- STEP 3: LOAD ERP TABLES
-- ==========================================================

-- 4. ERP Customer AZ12

TRUNCATE TABLE bronze_erp_cust_az12;

LOAD DATA LOCAL INFILE
'C:/Users/Dell/Desktop/SQL-DATA-WAREHOUSE PROJECT/datasets/source_erp/cust_az12.csv'
INTO TABLE bronze_erp_cust_az12
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 5. ERP Location A101

TRUNCATE TABLE bronze_erp_loc_a101;

LOAD DATA LOCAL INFILE
'C:/Users/Dell/Desktop/SQL-DATA-WAREHOUSE PROJECT/datasets/source_erp/loc_a101.csv'
INTO TABLE bronze_erp_loc_a101
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 6. ERP Product Category

TRUNCATE TABLE bronze_erp_px_cat_g1v2;

LOAD DATA LOCAL INFILE
'C:/Users/Dell/Desktop/SQL-DATA-WAREHOUSE PROJECT/datasets/source_erp/px_cat_g1v2.csv'
INTO TABLE bronze_erp_px_cat_g1v2
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- ==========================================================
-- STEP 4: VERIFY IMPORTED DATA
-- ==========================================================

SELECT
    'bronze_crm_cust_info' AS Table_Name,
    COUNT(*) AS Total_Rows
FROM bronze_crm_cust_info

UNION ALL

SELECT
    'bronze_crm_prd_info',
    COUNT(*)
FROM bronze_crm_prd_info

UNION ALL

SELECT
    'bronze_crm_sales_details',
    COUNT(*)
FROM bronze_crm_sales_details

UNION ALL

SELECT
    'bronze_erp_loc_a101',
    COUNT(*)
FROM bronze_erp_loc_a101

UNION ALL

SELECT
    'bronze_erp_cust_az12',
    COUNT(*)
FROM bronze_erp_cust_az12

UNION ALL

SELECT
    'bronze_erp_px_cat_g1v2',
    COUNT(*)
FROM bronze_erp_px_cat_g1v2;
