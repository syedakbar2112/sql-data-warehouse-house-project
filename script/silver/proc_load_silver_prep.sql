/*
===============================================================================
Script: preperation for creating silver table 
===============================================================================
Script Purpose:
    This script highlight the key issues of data table  the script quried the
    table rows by row and column by column for understanding the data and the issues
    
===============================================================================
*/
-- Check for Nulls or dublicate in primary key
-- Expectation No Result

SELECT
cst_id,
COUNT(*)
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL

-- Check for unwanted Spaces
-- Expectation No Result

SELECT cst_firstname
FROM bronze.crm_cust_info
WHERE cst_firstname != TRIM (cst_firstname)


-- Check for Nulls or dublicate in primary key
-- Expectation No Result

SELECT
cst_id,
COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL

-- Check for unwanted Spaces
-- Expectation No Result

SELECT cst_firstname
FROM silver.crm_cust_info
WHERE cst_firstname != TRIM (cst_firstname)

SELECT cst_lastname
FROM silver.crm_cust_info
WHERE cst_lastname != TRIM (cst_lastname)

SELECT cst_gndr
FROM silver.crm_cust_info
WHERE cst_gndr != TRIM (cst_gndr)

-- Data Standardization & Consistancy
--
SELECT DISTINCT cst_gndr
FROM silver.crm_cust_info

SELECT DISTINCT cst_marital_status
FROM silver.crm_cust_info

-- Check for Nulls or dublicate in primary key
-- Expectation No Result

SELECT
prd_id,
COUNT(*)
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL

-- Check for unwanted Spaces
-- Expectation No Result

SELECT prd_nm
FROM bronze.crm_prd_info
WHERE prd_nm != TRIM (prd_nm)


-- Check for NULLs or Negative Number
-- Expectation No Result

SELECT prd_cost
FROM bronze.crm_prd_info
WHERE prd_cost <0 OR prd_cost IS NULL

-- Data Standardization & Consistancy
--
SELECT DISTINCT prd_line
FROM bronze.crm_prd_info

--Check the invalid date
SELECT
NULLIF (sls_order_dt,0)sls_order_dt
FROM bronze.crm_sales_details
WHERE sls_order_dt <= 0 OR len(sls_order_dt)!=8

SELECT
NULLIF (sls_ship_dt,0)sls_ship_dt
FROM bronze.crm_sales_details
WHERE sls_ship_dt <= 0 OR len(sls_ship_dt)!=8

--Check for invalid date order
SELECT*
FROM bronze.crm_sales_details
WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt

--Check data consistancy between sales quantity and price
-- Sales = Quantity * Price
-- Values must not be Null , zero or negative
SELECT DISTINCT
sls_sales AS old_sls_sales,
sls_quantity,
sls_price AS old_sls_price,
CASE WHEN sls_sales IS NULL OR sls_sales <=0 OR sls_sales != sls_quantity * ABS(sls_price)
	THEN sls_quantity * ABS(sls_price)
ELSE sls_sales
END AS sls_sales,
CASE WHEN sls_price IS NULL OR sls_price <= 0
	THEN sls_sales / NULLIF (sls_quantity,0)
	ELSE sls_price
END AS sls_price
FROM bronze.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
OR sls_sales <=0 OR sls_quantity <=0 OR sls_price <=0
ORDER BY sls_sales,
sls_quantity,
sls_price

-- Check Data Quantity of silver layer
SELECT DISTINCT
sls_sales,
sls_quantity,
sls_price 
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
OR sls_sales <=0 OR sls_quantity <=0 OR sls_price <=0
ORDER BY sls_sales,
sls_quantity,
sls_price

SELECT*
FROM silver.crm_sales_details

-- identify out of range date 
SELECT DISTINCT
bdate
FROM bronze.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > GETDATE()

-- Data Standardization and Consistancy
SELECT DISTINCT
gen,
CASE WHEN UPPER(TRIM(gen)) IN ('F', 'Female') THEN 'Female'
	 WHEN UPPER(TRIM(gen)) IN ('M', 'Male') THEN 'Male'
	 ELSE 'n/a'
END AS gen
from BRONZE.erp_cust_az12

-- identify out of range date of silver layer
SELECT DISTINCT
bdate
FROM silver.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > GETDATE()

SELECT*
FROM silver.erp_cust_az12


SELECT 
REPLACE (cid, '-' , '') cid,
cntry
FROM bronze.erp_loc_a101 WHERE REPLACE (cid, '-' , '') NOT IN 
(SELECT cst_key FROM silver.crm_cust_info)

SELECT 
REPLACE (cid, '-' , '') cid,
cntry
FROM bronze.erp_loc_a101

--Data Standardization and consistency
SELECT DISTINCT
cntry
FROM bronze.erp_loc_a101
ORDER BY cntry

SELECT DISTINCT
cntry
FROM silver.erp_loc_a101
ORDER BY cntry

SELECT *
FROM silver.erp_loc_a101

SELECT
id,
cat,
subcat,
maintenance
FROM bronze.erp_px_cat_glv2
;

--Checkfor unated spaces
SELECT*
FROM bronze.erp_px_cat_glv2
WHERE cat!= TRIM( cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance);

-- Data standardization and consistency
SELECT DISTINCT
cat
FROM bronze.erp_px_cat_glv2

SELECT DISTINCT
subcat
FROM bronze.erp_px_cat_glv2

SELECT DISTINCT
maintenance
FROM bronze.erp_px_cat_glv2

SELECT*
FROM silver.erp_px_cat_glv2
