/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates a new database named 'DataWarehouse' after checking if it already exists. 
    If the database exists, it is dropped and recreated. Additionally, the script sets up three schemas 
    within the database: 'bronze', 'silver', and 'gold'.
	
*/


-- ==========================================
-- 1. Drop existing databases
-- ==========================================

DROP DATABASE IF EXISTS bronze;
DROP DATABASE IF EXISTS silver;
DROP DATABASE IF EXISTS gold;
DROP DATABASE IF EXISTS datawarehouse;


-- ==========================================
-- 2. Create Data Warehouse database
-- ==========================================

CREATE DATABASE datawarehouse;

USE datawarehouse;


-- ==========================================
-- 3. Create Bronze, Silver and Gold databases
-- ==========================================

CREATE DATABASE bronze;
CREATE DATABASE silver;
CREATE DATABASE gold;


-- ==========================================
-- 4. Verify databases
-- ==========================================

SHOW DATABASES;
