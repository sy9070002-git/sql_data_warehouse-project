
/*
===============================================================================
Project: SQL Data Warehouse
Layer: Bronze Layer
File: 01_bronze_layer_setup.sql
===============================================================================

Description:
    This script creates a stored procedure named load_bronze().

    The procedure performs the following operations:
    1. Initializes the Bronze layer validation process.
    2. Validates all six CRM and ERP Bronze tables.
    3. Calculates the total number of records in each table.
    4. Measures the validation duration for each table.
    5. Captures errors using an exception handler.
    6. Displays all results in one consolidated result set.
    7. Calculates the total batch execution duration.

Note:
    CSV data must be loaded into the Bronze tables before executing
    this procedure. CSV loading is handled separately.

Usage:
    CALL load_bronze();

===============================================================================
*/

USE datawarehouse;

-- Drop the procedure if it already exists
DROP PROCEDURE IF EXISTS load_bronze;

DELIMITER $$

CREATE PROCEDURE load_bronze()
BEGIN

    -- Declare variables
    DECLARE v_batch_start DATETIME;
    DECLARE v_batch_end DATETIME;

    DECLARE v_start DATETIME;
    DECLARE v_end DATETIME;

    DECLARE v_duration INT;
    DECLARE v_rows BIGINT;

    DECLARE v_table VARCHAR(100);
    DECLARE v_error TEXT;

    -- Create temporary result table
    DROP TEMPORARY TABLE IF EXISTS temp_bronze_log;

    CREATE TEMPORARY TABLE temp_bronze_log (
        table_name VARCHAR(100),
        status VARCHAR(20),
        total_rows BIGINT,
        start_time DATETIME,
        end_time DATETIME,
        duration_seconds INT,
        error_message TEXT
    );

    -- Start batch execution timer
    SET v_batch_start = NOW();

    -- Error handling
    BEGIN

        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN

            GET DIAGNOSTICS CONDITION 1
                v_error = MESSAGE_TEXT;

            INSERT INTO temp_bronze_log
            VALUES (
                v_table,
                'FAILED',
                NULL,
                v_start,
                NOW(),
                NULL,
                v_error
            );

        END;

        -- ==========================================================
        -- CRM TABLES
        -- ==========================================================

        -- 1. CRM Customer Information
        SET v_table = 'bronze_crm_cust_info';
        SET v_start = NOW();

        SELECT COUNT(*) INTO v_rows
        FROM bronze_crm_cust_info;

        SET v_end = NOW();
        SET v_duration =
            TIMESTAMPDIFF(SECOND, v_start, v_end);

        INSERT INTO temp_bronze_log
        VALUES (
            v_table, 'SUCCESS', v_rows,
            v_start, v_end, v_duration, NULL
        );


        -- 2. CRM Product Information
        SET v_table = 'bronze_crm_prd_info';
        SET v_start = NOW();

        SELECT COUNT(*) INTO v_rows
        FROM bronze_crm_prd_info;

        SET v_end = NOW();
        SET v_duration =
            TIMESTAMPDIFF(SECOND, v_start, v_end);

        INSERT INTO temp_bronze_log
        VALUES (
            v_table, 'SUCCESS', v_rows,
            v_start, v_end, v_duration, NULL
        );


        -- 3. CRM Sales Details
        SET v_table = 'bronze_crm_sales_details';
        SET v_start = NOW();

        SELECT COUNT(*) INTO v_rows
        FROM bronze_crm_sales_details;

        SET v_end = NOW();
        SET v_duration =
            TIMESTAMPDIFF(SECOND, v_start, v_end);

        INSERT INTO temp_bronze_log
        VALUES (
            v_table, 'SUCCESS', v_rows,
            v_start, v_end, v_duration, NULL
        );


        -- ==========================================================
        -- ERP TABLES
        -- ==========================================================

        -- 4. ERP Customer AZ12
        SET v_table = 'bronze_erp_cust_az12';
        SET v_start = NOW();

        SELECT COUNT(*) INTO v_rows
        FROM bronze_erp_cust_az12;

        SET v_end = NOW();
        SET v_duration =
            TIMESTAMPDIFF(SECOND, v_start, v_end);

        INSERT INTO temp_bronze_log
        VALUES (
            v_table, 'SUCCESS', v_rows,
            v_start, v_end, v_duration, NULL
        );


        -- 5. ERP Location A101
        SET v_table = 'bronze_erp_loc_a101';
        SET v_start = NOW();

        SELECT COUNT(*) INTO v_rows
        FROM bronze_erp_loc_a101;

        SET v_end = NOW();
        SET v_duration =
            TIMESTAMPDIFF(SECOND, v_start, v_end);

        INSERT INTO temp_bronze_log
        VALUES (
            v_table, 'SUCCESS', v_rows,
            v_start, v_end, v_duration, NULL
        );


        -- 6. ERP Product Category
        SET v_table = 'bronze_erp_px_cat_g1v2';
        SET v_start = NOW();

        SELECT COUNT(*) INTO v_rows
        FROM bronze_erp_px_cat_g1v2;

        SET v_end = NOW();
        SET v_duration =
            TIMESTAMPDIFF(SECOND, v_start, v_end);

        INSERT INTO temp_bronze_log
        VALUES (
            v_table, 'SUCCESS', v_rows,
            v_start, v_end, v_duration, NULL
        );

    END;

    -- End batch execution timer
    SET v_batch_end = NOW();

    -- Display one consolidated result set
    SELECT
        table_name,
        status,
        total_rows,
        start_time,
        end_time,
        duration_seconds,
        error_message,
        TIMESTAMPDIFF(
            SECOND,
            v_batch_start,
            v_batch_end
        ) AS total_batch_duration_seconds
    FROM temp_bronze_log;

    -- Remove temporary table
    DROP TEMPORARY TABLE IF EXISTS temp_bronze_log;

END $$

DELIMITER ;


-- Execute Bronze validation procedure
CALL load_bronze();
