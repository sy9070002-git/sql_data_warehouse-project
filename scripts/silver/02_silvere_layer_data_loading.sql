
/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
Database: datawarehouse
MySQL Version: 8.0.44

Purpose:
    Clean and transform Bronze data and load it into Silver tables.

Tables:
    1. silver_crm_cust_info
    2. silver_crm_prd_info
    3. silver_crm_sales_details
    4. silver_erp_cust_az12
    5. silver_erp_loc_a101
    6. silver_erp_px_cat_g1v2

===============================================================================
*/

USE datawarehouse;

DROP PROCEDURE IF EXISTS load_silver;

DELIMITER $$

CREATE PROCEDURE load_silver()

BEGIN

    DECLARE v_start_time DATETIME;
    DECLARE v_end_time DATETIME;
    DECLARE v_batch_start_time DATETIME;
    DECLARE v_batch_end_time DATETIME;
    DECLARE v_error_message TEXT;

    /* Error handler */
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1
            v_error_message = MESSAGE_TEXT;

        SELECT
            'FAILED' AS status,
            v_error_message AS error_message,
            NOW() AS error_time;
    END;

    SET v_batch_start_time = NOW();


    /* =========================================================
       1. CRM CUSTOMER INFORMATION
    ========================================================= */

    SET v_start_time = NOW();

    TRUNCATE TABLE silver_crm_cust_info;

    INSERT INTO silver_crm_cust_info
    (
        cst_id,
        cst_key,
        cst_firstname,
        cst_lastname,
        cst_marital_status,
        cst_gndr,
        cst_create_date
    )

    SELECT
        cst_id,
        cst_key,
        TRIM(cst_firstname),
        TRIM(cst_lastname),

        CASE
            WHEN UPPER(TRIM(cst_marital_status)) = 'S'
                THEN 'Single'
            WHEN UPPER(TRIM(cst_marital_status)) = 'M'
                THEN 'Married'
            ELSE 'n/a'
        END,

        CASE
            WHEN UPPER(TRIM(cst_gndr)) = 'F'
                THEN 'Female'
            WHEN UPPER(TRIM(cst_gndr)) = 'M'
                THEN 'Male'
            ELSE 'n/a'
        END,

        CASE
            WHEN cst_create_date IS NULL
                 OR TRIM(cst_create_date) = ''
                 OR TRIM(cst_create_date) = '0000-00-00'
            THEN NULL

            WHEN TRIM(cst_create_date)
                 REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN STR_TO_DATE(
                TRIM(cst_create_date),
                '%Y-%m-%d'
            )

            ELSE NULL
        END AS cst_create_date

    FROM
    (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY cst_id
                ORDER BY cst_create_date DESC
            ) AS flag_last

        FROM bronze_crm_cust_info
        WHERE cst_id IS NOT NULL

    ) AS ranked

    WHERE flag_last = 1;

    SET v_end_time = NOW();


    /* =========================================================
       2. CRM PRODUCT INFORMATION
    ========================================================= */

    SET v_start_time = NOW();

    TRUNCATE TABLE silver_crm_prd_info;

    INSERT INTO silver_crm_prd_info
    (
        prd_id,
        cat_id,
        prd_key,
        prd_nm,
        prd_cost,
        prd_line,
        prd_start_dt,
        prd_end_dt
    )

    SELECT
        prd_id,

        REPLACE(
            SUBSTRING(prd_key, 1, 5),
            '-',
            '_'
        ) AS cat_id,

        SUBSTRING(prd_key, 7) AS prd_key,

        prd_nm,

        IFNULL(prd_cost, 0) AS prd_cost,

        CASE
            WHEN UPPER(TRIM(prd_line)) = 'M'
                THEN 'Mountain'
            WHEN UPPER(TRIM(prd_line)) = 'R'
                THEN 'Road'
            WHEN UPPER(TRIM(prd_line)) = 'S'
                THEN 'Other Sales'
            WHEN UPPER(TRIM(prd_line)) = 'T'
                THEN 'Touring'
            ELSE 'n/a'
        END AS prd_line,

        prd_start_dt_clean AS prd_start_dt,

        DATE_SUB(
            next_start_dt,
            INTERVAL 1 DAY
        ) AS prd_end_dt

    FROM
    (
        SELECT
            *,
            LEAD(prd_start_dt_clean) OVER (
                PARTITION BY prd_key
                ORDER BY prd_start_dt_clean
            ) AS next_start_dt

        FROM
        (
            SELECT
                prd_id,
                prd_key,
                prd_nm,
                prd_cost,
                prd_line,

                CASE
                    WHEN prd_start_dt IS NULL
                         OR LEFT(
                             CAST(prd_start_dt AS CHAR), 10
                         ) = '0000-00-00'
                    THEN NULL

                    ELSE DATE(prd_start_dt)
                END AS prd_start_dt_clean

            FROM bronze_crm_prd_info

        ) AS product_clean

    ) AS product_dates;

    SET v_end_time = NOW();


    /* =========================================================
       3. CRM SALES DETAILS
    ========================================================= */

    SET v_start_time = NOW();

    TRUNCATE TABLE silver_crm_sales_details;

    INSERT INTO silver_crm_sales_details
    (
        sls_ord_num,
        sls_prd_key,
        sls_cust_id,
        sls_order_dt,
        sls_ship_dt,
        sls_due_dt,
        sls_sales,
        sls_quantity,
        sls_price
    )

    SELECT
        sls_ord_num,
        sls_prd_key,
        sls_cust_id,

        CASE
            WHEN sls_order_dt IS NULL
                 OR sls_order_dt = 0
                 OR CAST(sls_order_dt AS CHAR)
                    NOT REGEXP '^[0-9]{8}$'
            THEN NULL
            ELSE STR_TO_DATE(
                CAST(sls_order_dt AS CHAR),
                '%Y%m%d'
            )
        END AS sls_order_dt,

        CASE
            WHEN sls_ship_dt IS NULL
                 OR sls_ship_dt = 0
                 OR CAST(sls_ship_dt AS CHAR)
                    NOT REGEXP '^[0-9]{8}$'
            THEN NULL
            ELSE STR_TO_DATE(
                CAST(sls_ship_dt AS CHAR),
                '%Y%m%d'
            )
        END AS sls_ship_dt,

        CASE
            WHEN sls_due_dt IS NULL
                 OR sls_due_dt = 0
                 OR CAST(sls_due_dt AS CHAR)
                    NOT REGEXP '^[0-9]{8}$'
            THEN NULL
            ELSE STR_TO_DATE(
                CAST(sls_due_dt AS CHAR),
                '%Y%m%d'
            )
        END AS sls_due_dt,

        CASE
            WHEN sls_sales IS NULL
                 OR sls_sales <= 0
                 OR sls_sales <> sls_quantity * ABS(sls_price)
            THEN sls_quantity * ABS(sls_price)
            ELSE sls_sales
        END AS sls_sales,

        sls_quantity,

        CASE
            WHEN sls_price IS NULL OR sls_price <= 0
            THEN sls_sales / NULLIF(sls_quantity, 0)
            ELSE sls_price
        END AS sls_price

    FROM bronze_crm_sales_details;

    SET v_end_time = NOW();


    /* =========================================================
       4. ERP CUSTOMER INFORMATION
    ========================================================= */

    SET v_start_time = NOW();

    TRUNCATE TABLE silver_erp_cust_az12;

    INSERT INTO silver_erp_cust_az12
    (
        cid,
        bdate,
        gen
    )

    SELECT
        cid,

        CASE
            WHEN clean_bdate IS NULL
                 OR clean_bdate > CURDATE()
            THEN NULL
            ELSE clean_bdate
        END AS bdate,

        CASE
            WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE')
                THEN 'Female'
            WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')
                THEN 'Male'
            ELSE 'n/a'
        END AS gen

    FROM
    (
        SELECT
            CASE
                WHEN cid LIKE 'NAS%'
                    THEN SUBSTRING(cid, 4)
                ELSE cid
            END AS cid,

            CASE
                WHEN bdate IS NULL
                     OR CAST(bdate AS CHAR) = '0000-00-00'
                THEN NULL

                ELSE bdate
            END AS clean_bdate,

            gen

        FROM bronze_erp_cust_az12

    ) AS customer_clean;

    SET v_end_time = NOW();


    /* =========================================================
       5. ERP LOCATION INFORMATION
    ========================================================= */

    SET v_start_time = NOW();

    TRUNCATE TABLE silver_erp_loc_a101;

    INSERT INTO silver_erp_loc_a101
    (
        cid,
        cntry
    )

    SELECT
        REPLACE(cid, '-', '') AS cid,

        CASE
            WHEN UPPER(TRIM(cntry)) = 'DE'
                THEN 'Germany'

            WHEN UPPER(TRIM(cntry)) IN ('US', 'USA')
                THEN 'United States'

            WHEN cntry IS NULL OR TRIM(cntry) = ''
                THEN 'n/a'

            ELSE TRIM(cntry)
        END AS cntry

    FROM bronze_erp_loc_a101;

    SET v_end_time = NOW();


    /* =========================================================
       6. ERP PRODUCT CATEGORY INFORMATION
    ========================================================= */

    SET v_start_time = NOW();

    TRUNCATE TABLE silver_erp_px_cat_g1v2;

    INSERT INTO silver_erp_px_cat_g1v2
    (
        id,
        cat,
        subcat,
        maintenance
    )

    SELECT
        id,
        cat,
        subcat,
        maintenance

    FROM bronze_erp_px_cat_g1v2;

    SET v_end_time = NOW();


    /* =========================================================
       7. FINAL SUMMARY
    ========================================================= */

    SET v_batch_end_time = NOW();

    SELECT
        'SUCCESS' AS status,
        'Silver Layer Loaded Successfully' AS message,
        v_batch_start_time AS batch_start_time,
        v_batch_end_time AS batch_end_time,

        TIMESTAMPDIFF(
            SECOND,
            v_batch_start_time,
            v_batch_end_time
        ) AS total_duration_seconds;

END$$

DELIMITER ;


--Before running: check your Silver table datatypes
SHOW COLUMNS FROM silver_crm_cust_info;
SHOW COLUMNS FROM silver_crm_prd_info;
SHOW COLUMNS FROM silver_crm_sales_details;
SHOW COLUMNS FROM silver_erp_cust_az12;


-- Execute

CALL load_silver();
--Verify the six tables:
SELECT 'CRM Customer' AS table_name, COUNT(*) AS total_rows
FROM silver_crm_cust_info

UNION ALL

SELECT 'CRM Product', COUNT(*)
FROM silver_crm_prd_info

UNION ALL

SELECT 'CRM Sales', COUNT(*)
FROM silver_crm_sales_details

UNION ALL

SELECT 'ERP Customer', COUNT(*)
FROM silver_erp_cust_az12

UNION ALL

SELECT 'ERP Location', COUNT(*)
FROM silver_erp_loc_a101

UNION ALL

SELECT 'ERP Product Category', COUNT(*)
FROM silver_erp_px_cat_g1v2;















