

/*
=========================================================
 SILVER LAYER - DATA QUALITY CHECKS
=========================================================
 Purpose:
    1. NULL Value Checks
    2. Blank Space / Whitespace Checks
    3. Zero and Negative Value Checks
    4. Invalid Date Checks
    5. Duplicate Checks
    6. Invalid Standardized Value Checks

 Layer: Silver
 Database: data_warehouse
=========================================================
*/


/*
=========================================================
 1. CRM CUSTOMER INFO
=========================================================
*/

-- 1.1 NULL Value Check
SELECT *
FROM silver.crm_cust_info
WHERE cst_id IS NULL
   OR cst_key IS NULL
   OR cst_firstname IS NULL
   OR cst_lastname IS NULL
   OR cst_create_date IS NULL;

-- 1.2 Blank Space Check
SELECT *
FROM silver.crm_cust_info
WHERE TRIM(cst_key) = ''
   OR TRIM(cst_firstname) = ''
   OR TRIM(cst_lastname) = '';

-- 1.3 Duplicate Customer ID Check
SELECT cst_id, COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;

-- 1.4 Invalid Marital Status Check
SELECT *
FROM silver.crm_cust_info
WHERE cst_marital_status NOT IN ('Married', 'Single', 'N/A')
   OR cst_marital_status IS NULL;

-- 1.5 Invalid Gender Check
SELECT *
FROM silver.crm_cust_info
WHERE cst_gndr NOT IN ('Male', 'Female', 'N/A')
   OR cst_gndr IS NULL;

-- 1.6 Unwanted Leading / Trailing Spaces Check
SELECT *
FROM silver.crm_cust_info
WHERE cst_firstname <> TRIM(cst_firstname)
   OR cst_lastname <> TRIM(cst_lastname)
   OR cst_key <> TRIM(cst_key);


/*
=========================================================
 2. CRM PRODUCT INFO
=========================================================
*/

-- 2.1 NULL Value Check
SELECT *
FROM silver.crm_prd_info
WHERE prd_id IS NULL
   OR prd_key IS NULL
   OR prd_nm IS NULL
   OR prd_start_dt IS NULL;

-- 2.2 Blank Space Check
SELECT *
FROM silver.crm_prd_info
WHERE TRIM(prd_key) = ''
   OR TRIM(prd_nm) = '';

-- 2.3 Duplicate Product ID Check
SELECT prd_id, COUNT(*)
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1;

-- 2.4 Zero and Negative Product Cost Check
SELECT *
FROM silver.crm_prd_info
WHERE prd_cost <= 0
   OR prd_cost IS NULL;

-- 2.5 Invalid Product Line Check
SELECT *
FROM silver.crm_prd_info
WHERE prd_line NOT IN (
    'Mountain', 'Road', 'Other Sales', 'Touring', 'N/A'
)
OR prd_line IS NULL;

-- 2.6 Invalid Product Date Range Check
SELECT *
FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

-- 2.7 Overlapping Product Date Check
SELECT
    p1.prd_key,
    p1.prd_start_dt,
    p1.prd_end_dt,
    p2.prd_start_dt,
    p2.prd_end_dt
FROM silver.crm_prd_info p1
JOIN silver.crm_prd_info p2
    ON p1.prd_key = p2.prd_key
   AND p1.prd_id <> p2.prd_id
   AND p1.prd_start_dt <= p2.prd_end_dt
   AND p2.prd_start_dt <= p1.prd_end_dt;


/*
=========================================================
 3. CRM SALES DETAILS
=========================================================
*/

-- 3.1 NULL Value Check
SELECT *
FROM silver.crm_sales_details
WHERE sls_ord_num IS NULL
   OR sls_prd_key IS NULL
   OR sls_cust_id IS NULL
   OR sls_order_dt IS NULL
   OR sls_ship_dt IS NULL
   OR sls_due_dt IS NULL
   OR sls_sales IS NULL
   OR sls_quantity IS NULL
   OR sls_price IS NULL;

-- 3.2 Blank Space Check
SELECT *
FROM silver.crm_sales_details
WHERE TRIM(sls_ord_num) = ''
   OR TRIM(sls_prd_key) = '';

-- 3.3 Zero and Negative Sales Check
SELECT *
FROM silver.crm_sales_details
WHERE sls_sales <= 0
   OR sls_quantity <= 0
   OR sls_price <= 0;

-- 3.4 Invalid Date Sequence Check
SELECT *
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt
   OR sls_ship_dt > sls_due_dt;

-- 3.5 Sales Calculation Consistency Check
SELECT *
FROM silver.crm_sales_details
WHERE sls_sales <> sls_quantity * sls_price;

-- 3.6 Duplicate Order and Product Check
SELECT
    sls_ord_num,
    sls_prd_key,
    COUNT(*) AS duplicate_count
FROM silver.crm_sales_details
GROUP BY sls_ord_num, sls_prd_key
HAVING COUNT(*) > 1;


/*
=========================================================
 4. ERP CUSTOMER
=========================================================
*/

-- 4.1 NULL Value Check
SELECT *
FROM silver.erp_cust
WHERE cid IS NULL;

-- 4.2 Blank Space Check
SELECT *
FROM silver.erp_cust
WHERE TRIM(cid) = '';

-- 4.3 Duplicate Customer ID Check
SELECT cid, COUNT(*)
FROM silver.erp_cust
GROUP BY cid
HAVING COUNT(*) > 1;

-- 4.4 Future Birth Date Check
SELECT *
FROM silver.erp_cust
WHERE bdate > CURRENT_DATE;

-- 4.5 Invalid Gender Check
SELECT *
FROM silver.erp_cust
WHERE gen NOT IN ('Male', 'Female', 'N/A')
   OR gen IS NULL;

-- 4.6 Unwanted NAS Prefix Check
SELECT *
FROM silver.erp_cust
WHERE cid LIKE 'NAS%';


/*
=========================================================
 5. ERP LOCATION
=========================================================
*/

-- 5.1 NULL Value Check
SELECT *
FROM silver.erp_loc
WHERE cid IS NULL
   OR cntry IS NULL;

-- 5.2 Blank Space Check
SELECT *
FROM silver.erp_loc
WHERE TRIM(cid) = ''
   OR TRIM(cntry) = '';

-- 5.3 Duplicate Customer ID Check
SELECT cid, COUNT(*)
FROM silver.erp_loc
GROUP BY cid
HAVING COUNT(*) > 1;

-- 5.4 Unwanted Hyphen Check
SELECT *
FROM silver.erp_loc
WHERE cid LIKE '%-%';

-- 5.5 Unstandardized Country Code Check
SELECT *
FROM silver.erp_loc
WHERE UPPER(TRIM(cntry)) IN ('DE', 'US', 'USA');


/*
=========================================================
 6. ERP CATEGORY
=========================================================
*/

-- 6.1 NULL Value Check
SELECT *
FROM silver.erp_cat
WHERE id IS NULL
   OR cat IS NULL
   OR subcat IS NULL
   OR maintenance IS NULL;

-- 6.2 Blank Space Check
SELECT *
FROM silver.erp_cat
WHERE TRIM(id) = ''
   OR TRIM(cat) = ''
   OR TRIM(subcat) = ''
   OR TRIM(maintenance) = '';

-- 6.3 Duplicate Category ID Check
SELECT id, COUNT(*)
FROM silver.erp_cat
GROUP BY id
HAVING COUNT(*) > 1;


/*
=========================================================
 7. CROSS-TABLE DATA QUALITY CHECKS
=========================================================
*/

-- 7.1 Sales Without Matching Customer
SELECT s.*
FROM silver.crm_sales_details s
LEFT JOIN silver.crm_cust_info c
    ON s.sls_cust_id = c.cst_id
WHERE c.cst_id IS NULL;

-- 7.2 Sales Without Matching Product
SELECT s.*
FROM silver.crm_sales_details s
LEFT JOIN silver.crm_prd_info p
    ON s.sls_prd_key = p.prd_key
WHERE p.prd_key IS NULL;

-- 7.3 Product Without Matching Category
SELECT p.*
FROM silver.crm_prd_info p
LEFT JOIN silver.erp_cat e
    ON p.cat_id = e.id
WHERE e.id IS NULL;


/*
=========================================================
 8. DATA WAREHOUSE AUDIT CHECKS
=========================================================
*/

-- 8.1 DWH Creation Date NULL Check
SELECT *
FROM silver.crm_cust_info
WHERE dwh_create_date IS NULL;

SELECT *
FROM silver.crm_prd_info
WHERE dwh_create_date IS NULL;

SELECT *
FROM silver.crm_sales_details
WHERE dwh_create_date IS NULL;

SELECT *
FROM silver.erp_cust
WHERE dwh_create_date IS NULL;

SELECT *
FROM silver.erp_loc
WHERE dwh_create_date IS NULL;

SELECT *
FROM silver.erp_cat
WHERE dwh_create_date IS NULL;


/*
=========================================================
 9. SILVER TABLE RECORD COUNT
=========================================================
*/

SELECT 'crm_cust_info' AS table_name, COUNT(*) AS total_records
FROM silver.crm_cust_info

UNION ALL

SELECT 'crm_prd_info', COUNT(*)
FROM silver.crm_prd_info

UNION ALL

SELECT 'crm_sales_details', COUNT(*)
FROM silver.crm_sales_details

UNION ALL

SELECT 'erp_cust', COUNT(*)
FROM silver.erp_cust

UNION ALL

SELECT 'erp_loc', COUNT(*)
FROM silver.erp_loc

UNION ALL

SELECT 'erp_cat', COUNT(*)
FROM silver.erp_cat;
