

/*
================================================================
                        GOLD LAYER
                  DIMENSION AND FACT VIEWS
================================================================

Purpose:
1. Create a customer dimension view.
2. Create a product dimension view.
3. Create a sales fact view.
4. Generate surrogate keys using ROW_NUMBER().
5. Connect fact records with customer and product dimensions.

Architecture:
    Silver Layer  -->  Gold Layer

    crm_cust_info  -->  customer_info
    crm_prd_info   -->  product_info
    crm_sales_details --> sales_info

================================================================
*/


-- ==============================================================
-- 1. CREATE GOLD SCHEMA
-- ==============================================================

CREATE SCHEMA IF NOT EXISTS gold;


-- ==============================================================
-- 2. DROP EXISTING VIEWS
-- ==============================================================

-- Drop dependent views first to avoid dependency errors.

DROP VIEW IF EXISTS gold.sales_info;
DROP VIEW IF EXISTS gold.product_info;
DROP VIEW IF EXISTS gold.customer_info;


-- ==============================================================
-- 3. CUSTOMER DIMENSION VIEW
-- ==============================================================

/*
Purpose:
- Combine CRM customer information with ERP customer and location data.
- Generate a unique customer surrogate key.
- Standardize customer gender using CRM and ERP information.
*/

CREATE VIEW gold.customer_info AS

SELECT
    -- Generate surrogate key
    ROW_NUMBER() OVER (
        ORDER BY ci.cst_id
    ) AS customer_key,

    -- Customer identification
    ci.cst_id AS customer_id,
    ci.cst_key AS customer_number,

    -- Customer details
    ci.cst_firstname AS first_name,
    ci.cst_lastname AS last_name,
    ci.cst_marital_status AS marital_status,

    -- Use CRM gender when available; otherwise use ERP gender
    CASE
        WHEN ci.cst_gndr <> 'N/A'
            THEN ci.cst_gndr
        ELSE COALESCE(ce.gen, 'N/A')
    END AS gender,

    -- Location information
    cl.cntry AS country,

    -- Additional customer information
    ci.cst_create_date AS create_date,
    ce.bdate AS birth_date

FROM silver.crm_cust_info AS ci

LEFT JOIN silver.erp_cust AS ce
    ON ci.cst_key = ce.cid

LEFT JOIN silver.erp_loc AS cl
    ON ci.cst_key = cl.cid;


-- ==============================================================
-- 4. PRODUCT DIMENSION VIEW
-- ==============================================================

/*
Purpose:
- Combine CRM product information with ERP product categories.
- Generate a unique product surrogate key.
- Include only currently active product versions.
*/

CREATE VIEW gold.product_info AS

SELECT
    -- Generate surrogate key
    ROW_NUMBER() OVER (
        ORDER BY p.prd_start_dt, p.prd_key
    ) AS product_key,

    -- Product identification
    p.prd_id AS product_id,
    p.prd_key AS product_number,
    p.prd_nm AS product_name,

    -- Product category information
    p.cat_id AS category_id,
    c.cat AS category,
    c.subcat AS subcategory,
    c.maintenance AS maintenance,

    -- Additional product information
    p.prd_cost AS cost,
    p.prd_line AS product_line,
    p.prd_start_dt AS start_date

FROM silver.crm_prd_info AS p

LEFT JOIN silver.erp_cat AS c
    ON p.cat_id = c.id

-- Include only currently active product versions
WHERE p.prd_end_dt IS NULL;


-- ==============================================================
-- 5. SALES FACT VIEW
-- ==============================================================

/*
Purpose:
- Create a business-ready sales view.
- Connect sales transactions with customer and product dimensions.
- Use customer_key and product_key as surrogate keys.
- Include sales measures and transaction dates.
*/

CREATE VIEW gold.sales_info AS

SELECT
    -- Sales identification
    s.sls_ord_num AS order_number,

    -- Dimension surrogate keys
    p.product_key AS product_key,
    c.customer_key AS customer_key,

    -- Natural customer identifier for traceability
    c.customer_id AS customer_id,

    -- Transaction dates
    s.sls_order_dt AS order_date,
    s.sls_ship_dt AS shipping_date,
    s.sls_due_dt AS due_date,

    -- Sales measures
    s.sls_sales AS sales_amount,
    s.sls_quantity AS quantity,
    s.sls_price AS price

FROM silver.crm_sales_details AS s

-- Connect sales with product dimension
LEFT JOIN gold.product_info AS p
    ON s.sls_prd_key = p.product_number

-- Connect sales with customer dimension
LEFT JOIN gold.customer_info AS c
    ON s.sls_cust_id = c.customer_id;


-- ==============================================================
-- 6. VALIDATE GOLD VIEWS
-- ==============================================================

-- Check customer dimension
SELECT *
FROM gold.customer_info;

-- Check product dimension
SELECT *
FROM gold.product_info;

-- Check sales fact
SELECT *
FROM gold.sales_info;


-- ==============================================================
-- 7. CHECK RECORD COUNTS
-- ==============================================================

SELECT COUNT(*) AS total_customers
FROM gold.customer_info;

SELECT COUNT(*) AS total_products
FROM gold.product_info;

SELECT COUNT(*) AS total_sales
FROM gold.sales_info;


/*
================================================================
                    GOLD LAYER COMPLETED
================================================================
*/
