
/*
===============================================================================
Quality Checks - Gold Layer
===============================================================================
Database       : datawarehouse
MySQL Version  : 8.0.44

Script Purpose:
    Validate the integrity, consistency, and accuracy of the Gold Layer.

Checks Include:
    1. Uniqueness of surrogate keys in dimension views.
    2. Referential integrity between fact and dimension views.
    3. Validation of relationships in the data model.

Usage:
    Run after creating Gold Layer views.

===============================================================================
*/

USE datawarehouse;

/* ====================================================================
   1. CHECKING gold_dim_customers
==================================================================== */
-- Check Uniqueness of Customer Key
-- Expectation: No Results
SELECT
    customer_key,
    COUNT(*) AS duplicate_count
FROM gold_dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1;


/* ====================================================================
   2. CHECKING gold_dim_products
==================================================================== */
-- Check Uniqueness of Product Key
-- Expectation: No Results
SELECT
    product_key,
    COUNT(*) AS duplicate_count
FROM gold_dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;


/* ====================================================================
   3. CHECKING gold_fact_sales
==================================================================== */
-- Check Data Model Connectivity
-- Expectation: No Results
-- Find fact records without matching customer or product dimensions.
SELECT
    f.*
FROM gold_fact_sales f
LEFT JOIN gold_dim_customers c
    ON c.customer_key = f.customer_key
LEFT JOIN gold_dim_products p
    ON p.product_key = f.product_key
WHERE p.product_key IS NULL
   OR c.customer_key IS NULL;

/* ====================================================================
   GOLD LAYER QUALITY CHECKS COMPLETED
==================================================================== */
