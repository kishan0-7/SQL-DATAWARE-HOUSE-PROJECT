
/*
================================================================
                BRONZE LAYER - DATABASE SETUP
================================================================

Purpose:
1. Drop and recreate the Bronze schema.
2. Create CRM and ERP tables inside the Bronze schema.
3. Import source CSV data into Bronze tables.
4. Verify the imported data.
5. Provide queries to inspect active database connections.

WARNING:
DROP SCHEMA CASCADE permanently removes the existing Bronze
schema and all its objects, including tables and data.

================================================================
*/


/*
================================================================
                    1. CREATE BRONZE SCHEMA
================================================================
Purpose:
Remove the existing Bronze schema, if present, and create
a fresh Bronze schema.
================================================================
*/

DROP SCHEMA IF EXISTS bronze CASCADE;

CREATE SCHEMA bronze;


/*
================================================================
              2. CRM CUSTOMER INFORMATION TABLE
================================================================
Purpose:
Create a table to store customer information from the CRM
source system.
================================================================
*/

DROP TABLE IF EXISTS bronze.crm_cust_info;

CREATE TABLE IF NOT EXISTS bronze.crm_cust_info (
    cst_id INT,
    cst_key VARCHAR(50),
    cst_firstname VARCHAR(50),
    cst_lastname VARCHAR(50),
    cst_marital_status VARCHAR(50),
    cst_gndr VARCHAR(50),
    cst_create_date DATE
);


/*
================================================================
              3. CRM PRODUCT INFORMATION TABLE
================================================================
Purpose:
Create a table to store product information from the CRM
source system.
================================================================
*/

DROP TABLE IF EXISTS bronze.crm_prd_info;

CREATE TABLE IF NOT EXISTS bronze.crm_prd_info (
    prd_id INT,
    prd_key VARCHAR(50),
    prd_nm VARCHAR(50),
    prd_cost INT,
    prd_line VARCHAR(50),
    prd_start_dt DATE,
    prd_end_dt DATE
);


/*
================================================================
                4. CRM SALES DETAILS TABLE
================================================================
Purpose:
Create a table to store sales transaction details from CRM.
================================================================
*/

DROP TABLE IF EXISTS bronze.crm_sales_details;

CREATE TABLE IF NOT EXISTS bronze.crm_sales_details (
    sls_ord_num VARCHAR(50),
    sls_prd_key VARCHAR(50),
    sls_cust_id INT,
    sls_order_dt INT,
    sls_ship_dt INT,
    sls_due_dt INT,
    sls_sales INT,
    sls_quantity INT,
    sls_price INT
);


/*
================================================================
              5. ERP CUSTOMER INFORMATION TABLE
================================================================
Purpose:
Create a table to store customer information from ERP.
================================================================
*/

DROP TABLE IF EXISTS bronze.erp_cust;

CREATE TABLE IF NOT EXISTS bronze.erp_cust (
    cid VARCHAR(50),
    bdate DATE,
    gen VARCHAR(50)
);


/*
================================================================
                6. ERP LOCATION INFORMATION TABLE
================================================================
Purpose:
Create a table to store customer location information.
================================================================
*/

DROP TABLE IF EXISTS bronze.erp_loc;

CREATE TABLE IF NOT EXISTS bronze.erp_loc (
    cid VARCHAR(50),
    cntry VARCHAR(50)
);


/*
================================================================
                7. ERP CATEGORY INFORMATION TABLE
================================================================
Purpose:
Create a table to store product category and maintenance
information from ERP.
================================================================
*/

DROP TABLE IF EXISTS bronze.erp_cat;

CREATE TABLE IF NOT EXISTS bronze.erp_cat (
    id VARCHAR(50),
    cat VARCHAR(50),
    subcat VARCHAR(50),
    maintenance VARCHAR(50)
);
