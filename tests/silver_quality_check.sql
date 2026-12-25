/*
===============================================================================
Quality Checks - Silver Layer
===============================================================================
Database       : datawarehouse
MySQL Version  : 8.0.44
Script Purpose:
    Performs quality checks for data consistency, accuracy,
    and standardization across the Silver layer.
Checks Include:
    1. NULL and duplicate primary keys.
    2. Unwanted spaces in string fields.
    3. Data standardization and consistency.
    4. Invalid date ranges and orders.
    5. Data consistency between related fields.
Usage:
    Run after loading the Silver Layer.
===============================================================================
*/
USE datawarehouse;

/* ====================================================================
   1. CHECKING silver_crm_cust_info
==================================================================== */
-- Check NULLs or Duplicates in Primary Key
-- Expectation: No Results
SELECT
    cst_id,
    COUNT(*) AS duplicate_count
FROM silver_crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;


-- Check Unwanted Spaces
-- Expectation: No Results
SELECT
    cst_key
FROM silver_crm_cust_info
WHERE cst_key <> TRIM(cst_key);


-- Data Standardization and Consistency
SELECT DISTINCT
    cst_marital_status
FROM silver_crm_cust_info;


/* ====================================================================
   2. CHECKING silver_crm_prd_info
==================================================================== */

-- Check NULLs or Duplicates in Primary Key
-- Expectation: No Results

SELECT
    prd_id,
    COUNT(*) AS duplicate_count
FROM silver_crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;


-- Check Unwanted Spaces
-- Expectation: No Results
SELECT
    prd_nm
FROM silver_crm_prd_info
WHERE prd_nm <> TRIM(prd_nm);


-- Check NULL or Negative Values in Cost
-- Expectation: No Results
SELECT
    prd_cost
FROM silver_crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL;


-- Data Standardization and Consistency
SELECT DISTINCT
    prd_line
FROM silver_crm_prd_info;


-- Check Invalid Date Orders (Start Date > End Date)
-- Expectation: No Results
SELECT *
FROM silver_crm_prd_info
WHERE prd_end_dt < prd_start_dt;


/* ====================================================================
   3. CHECKING silver_crm_sales_details
==================================================================== */

-- Check Invalid Dates in Bronze Source
-- Expectation: No Invalid Dates

SELECT
    sls_due_dt,
    CASE
        WHEN sls_due_dt IS NULL OR sls_due_dt = 0
            THEN NULL
        ELSE CAST(sls_due_dt AS CHAR)
    END AS checked_due_date
FROM bronze_crm_sales_details
WHERE sls_due_dt <= 0
   OR CHAR_LENGTH(CAST(sls_due_dt AS CHAR)) <> 8
   OR sls_due_dt > 20500101
   OR sls_due_dt < 19000101;


-- Check Invalid Date Orders
-- Order Date should not be greater than Shipping or Due Date
-- Expectation: No Results

SELECT *
FROM silver_crm_sales_details
WHERE sls_order_dt > sls_ship_dt
   OR sls_order_dt > sls_due_dt;


-- Check Data Consistency:
-- Sales = Quantity * Price
-- Expectation: No Results

SELECT DISTINCT
    sls_sales,
    sls_quantity,
    sls_price
FROM silver_crm_sales_details
WHERE sls_sales <> sls_quantity * sls_price
   OR sls_sales IS NULL
   OR sls_quantity IS NULL
   OR sls_price IS NULL
   OR sls_sales <= 0
   OR sls_quantity <= 0
   OR sls_price <= 0
ORDER BY
    sls_sales,
    sls_quantity,
    sls_price;


/* ====================================================================
   4. CHECKING silver_erp_cust_az12
==================================================================== */
-- Identify Out-of-Range Birthdates
-- Expectation: Birthdates between 1924-01-01 and Today
SELECT DISTINCT
    bdate
FROM silver_erp_cust_az12
WHERE bdate < '1924-01-01'
   OR bdate > CURDATE();


-- Data Standardization and Consistency
SELECT DISTINCT
    gen
FROM silver_erp_cust_az12;


/* ====================================================================
   5. CHECKING silver_erp_loc_a101
==================================================================== */
-- Data Standardization and Consistency
SELECT DISTINCT
    cntry
FROM silver_erp_loc_a101
ORDER BY cntry;


/* ====================================================================
   6. CHECKING silver_erp_px_cat_g1v2
==================================================================== */
-- Check Unwanted Spaces
-- Expectation: No Results
SELECT *
FROM silver_erp_px_cat_g1v2
WHERE cat <> TRIM(cat)
   OR subcat <> TRIM(subcat)
   OR maintenance <> TRIM(maintenance);


-- Data Standardization and Consistency
SELECT DISTINCT
    maintenance
FROM silver_erp_px_cat_g1v2;


/* ====================================================================
   QUALITY CHECKS COMPLETED
==================================================================== */
