/*
=============================
Script: Preparation for gold view 
=============================
Script Purpose:
    This script is the preparation for creating  Gold layer view in the data warehouse. 

Usage:
    - Checking duplicates beteen souces keys
    - Resolve the data integration issues between sources
    - To check duplicate for prd key
    - Foreign key integrity (Dimension)
==============================
*/
-- Checking Duplicate between Souces key
-- if e found no duplicates it means the result is correct
SELECT cst_id, COUNT(*) FROM
(SELECT
ci.cst_id,
ci.cst_key,
ci.cst_firstname,
ci.cst_lastname,
ci.cst_marital_status,
ci.cst_gndr,
ci.cst_create_date,
ca.bdate,
ca.gen,
la.cntry
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
ON		  ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 la
ON		  ci.cst_key = la.cid
)t GROUP BY cst_id
HAVING COUNT (*) >1

-- Resolve data integration issues between sources
-- NULL that is created because of joins
SELECT DISTINCT
	ci.cst_gndr,
	ca.gen,
	CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr -- CRM is the master for gender
			  ELSE COALESCE(ca.gen, 'n/a')
	END AS new_gen
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
ON		  ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 la
ON		  ci.cst_key = la.cid
ORDER BY 1,2

SELECT*
FROM gold.dim_customers

-- To check duplicate for prd key
SELECT prd_key, Count(*) FROM(
SELECT 
	pn.prd_id,
	pn.cat_id,
	pn.prd_key,
	pn.prd_nm,
	pn.prd_cost,
	pn.prd_line,
	pn.prd_start_dt,
	pc.cat,
	pc.subcat,
	pc.maintenance
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_glv2 pc
ON pn.cat_id = pc.id
WHERE prd_end_dt IS NULL -- To filter all the historical data
)t GROUP BY prd_key
HAVING COUNT (*) > 1


-- Foreign key integrity (Dimension)
SELECT*
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key = f.customer_key
WHERE c.customer_key IS NULL;

