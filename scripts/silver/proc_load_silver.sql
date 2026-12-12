
/*
================================================================
              SILVER LAYER - LOAD PROCEDURE
================================================================
Purpose:
1. Load all six Bronze tables into Silver.
2. Apply data transformations.
3. Handle errors using EXCEPTION blocks.
4. Calculate execution time for each table.
5. Calculate total execution time.
================================================================
*/

CREATE OR REPLACE PROCEDURE silver.load_silver()

LANGUAGE plpgsql

AS $$

DECLARE

    -- Overall execution start time
    start_time TIMESTAMP;

    -- Individual table execution start time
    table_start_time TIMESTAMP;

    -- Execution duration
    duration INTERVAL;

    -- Number of inserted records
    rows_inserted BIGINT;

    -- Error message
    error_message TEXT;

BEGIN

    start_time := CLOCK_TIMESTAMP();

    RAISE NOTICE '========================================';
    RAISE NOTICE 'STARTING SILVER LAYER DATA LOAD';
    RAISE NOTICE '========================================';


    /*
    ============================================================
                    1. CRM CUSTOMER INFO
    ============================================================
    */

    table_start_time := CLOCK_TIMESTAMP();
    rows_inserted := 0;

    BEGIN

        TRUNCATE TABLE silver.crm_cust_info;

        INSERT INTO silver.crm_cust_info (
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
                WHEN UPPER(cst_marital_status) = 'M'
                    THEN 'Married'
                WHEN UPPER(cst_marital_status) = 'S'
                    THEN 'Single'
                ELSE 'N/A'
            END,

            CASE
                WHEN UPPER(cst_gndr) = 'M'
                    THEN 'Male'
                WHEN UPPER(cst_gndr) = 'F'
                    THEN 'Female'
                ELSE 'N/A'
            END,

            cst_create_date

        FROM (
            SELECT *,
                ROW_NUMBER() OVER (
                    PARTITION BY cst_id
                    ORDER BY cst_create_date DESC
                ) AS flag_last

            FROM bronze.crm_cust_info
        ) AS t

        WHERE flag_last = 1;

        GET DIAGNOSTICS rows_inserted = ROW_COUNT;

    EXCEPTION WHEN OTHERS THEN

        GET STACKED DIAGNOSTICS
            error_message = MESSAGE_TEXT;

        RAISE WARNING 'CRM CUSTOMER INFO FAILED: %', error_message;

    END;

    duration := CLOCK_TIMESTAMP() - table_start_time;

    RAISE NOTICE 'CRM CUSTOMER INFO: % rows | Time: %',
        rows_inserted, duration;


    /*
    ============================================================
                    2. CRM PRODUCT INFO
    ============================================================
    */

    table_start_time := CLOCK_TIMESTAMP();
    rows_inserted := 0;

    BEGIN

        TRUNCATE TABLE silver.crm_prd_info;

        INSERT INTO silver.crm_prd_info (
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

            REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_'),

            SUBSTRING(prd_key, 7, LENGTH(prd_key)),

            prd_nm,

            COALESCE(prd_cost, 0),

            CASE UPPER(TRIM(prd_line))
                WHEN 'M' THEN 'Mountain'
                WHEN 'R' THEN 'Road'
                WHEN 'S' THEN 'Other Sales'
                WHEN 'T' THEN 'Touring'
                ELSE 'N/A'
            END,

            CAST(prd_start_dt AS DATE),

            CAST(
                LEAD(prd_start_dt) OVER (
                    PARTITION BY prd_key
                    ORDER BY prd_start_dt
                ) - 1 AS DATE
            )

        FROM bronze.crm_prd_info;

        GET DIAGNOSTICS rows_inserted = ROW_COUNT;

    EXCEPTION WHEN OTHERS THEN

        GET STACKED DIAGNOSTICS
            error_message = MESSAGE_TEXT;

        RAISE WARNING 'CRM PRODUCT INFO FAILED: %', error_message;

    END;

    duration := CLOCK_TIMESTAMP() - table_start_time;

    RAISE NOTICE 'CRM PRODUCT INFO: % rows | Time: %',
        rows_inserted, duration;


    /*
    ============================================================
                    3. CRM SALES DETAILS
    ============================================================
    */

    table_start_time := CLOCK_TIMESTAMP();
    rows_inserted := 0;

    BEGIN

        TRUNCATE TABLE silver.crm_sales_details;

        INSERT INTO silver.crm_sales_details (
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

            TRIM(sls_ord_num),

            TRIM(sls_prd_key),

            sls_cust_id,

            CASE
                WHEN sls_order_dt = 0
                  OR LENGTH(CAST(sls_order_dt AS VARCHAR)) <> 8
                THEN NULL
                ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
            END,

            CASE
                WHEN sls_ship_dt = 0
                  OR LENGTH(CAST(sls_ship_dt AS VARCHAR)) <> 8
                THEN NULL
                ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
            END,

            CASE
                WHEN sls_due_dt = 0
                  OR LENGTH(CAST(sls_due_dt AS VARCHAR)) <> 8
                THEN NULL
                ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
            END,

            CASE
                WHEN sls_sales IS NULL
                  OR sls_sales <= 0
                  OR sls_sales <> sls_quantity * ABS(sls_price)
                THEN sls_quantity * ABS(sls_price)
                ELSE sls_sales
            END,

            sls_quantity,

            CASE
                WHEN sls_price IS NULL OR sls_price <= 0
                THEN sls_sales::NUMERIC / NULLIF(sls_quantity, 0)
                ELSE sls_price
            END

        FROM bronze.crm_sales_details;

        GET DIAGNOSTICS rows_inserted = ROW_COUNT;

    EXCEPTION WHEN OTHERS THEN

        GET STACKED DIAGNOSTICS
            error_message = MESSAGE_TEXT;

        RAISE WARNING 'CRM SALES DETAILS FAILED: %', error_message;

    END;

    duration := CLOCK_TIMESTAMP() - table_start_time;

    RAISE NOTICE 'CRM SALES DETAILS: % rows | Time: %',
        rows_inserted, duration;


    /*
    ============================================================
                    4. ERP CUSTOMER
    ============================================================
    */

    table_start_time := CLOCK_TIMESTAMP();
    rows_inserted := 0;

    BEGIN

        TRUNCATE TABLE silver.erp_cust;

        INSERT INTO silver.erp_cust (
            cid,
            bdate,
            gen
        )

        SELECT

            CASE
                WHEN cid LIKE 'NAS%'
                    THEN SUBSTRING(cid, 4)
                ELSE cid
            END,

            CASE
                WHEN bdate > CURRENT_DATE THEN NULL
                ELSE bdate
            END,

            CASE
                WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE')
                    THEN 'Female'
                WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')
                    THEN 'Male'
                ELSE 'N/A'
            END

        FROM bronze.erp_cust;

        GET DIAGNOSTICS rows_inserted = ROW_COUNT;

    EXCEPTION WHEN OTHERS THEN

        GET STACKED DIAGNOSTICS
            error_message = MESSAGE_TEXT;

        RAISE WARNING 'ERP CUSTOMER FAILED: %', error_message;

    END;

    duration := CLOCK_TIMESTAMP() - table_start_time;

    RAISE NOTICE 'ERP CUSTOMER: % rows | Time: %',
        rows_inserted, duration;


    /*
    ============================================================
                    5. ERP LOCATION
    ============================================================
    */

    table_start_time := CLOCK_TIMESTAMP();
    rows_inserted := 0;

    BEGIN

        TRUNCATE TABLE silver.erp_loc;

        INSERT INTO silver.erp_loc (
            cid,
            cntry
        )

        SELECT

            REPLACE(cid, '-', ''),

            CASE
                WHEN UPPER(TRIM(cntry)) = 'DE'
                    THEN 'Germany'

                WHEN UPPER(TRIM(cntry)) IN ('US', 'USA')
                    THEN 'United States'

                WHEN cntry IS NULL OR TRIM(cntry) = ''
                    THEN 'N/A'

                ELSE TRIM(cntry)
            END

        FROM bronze.erp_loc;

        GET DIAGNOSTICS rows_inserted = ROW_COUNT;

    EXCEPTION WHEN OTHERS THEN

        GET STACKED DIAGNOSTICS
            error_message = MESSAGE_TEXT;

        RAISE WARNING 'ERP LOCATION FAILED: %', error_message;

    END;

    duration := CLOCK_TIMESTAMP() - table_start_time;

    RAISE NOTICE 'ERP LOCATION: % rows | Time: %',
        rows_inserted, duration;


    /*
    ============================================================
                    6. ERP PRODUCT CATEGORY
    ============================================================
    */

    table_start_time := CLOCK_TIMESTAMP();
    rows_inserted := 0;

    BEGIN

        TRUNCATE TABLE silver.erp_cat;

        INSERT INTO silver.erp_cat (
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

        FROM bronze.erp_cat;

        GET DIAGNOSTICS rows_inserted = ROW_COUNT;

    EXCEPTION WHEN OTHERS THEN

        GET STACKED DIAGNOSTICS
            error_message = MESSAGE_TEXT;

        RAISE WARNING 'ERP PRODUCT CATEGORY FAILED: %',
            error_message;

    END;

    duration := CLOCK_TIMESTAMP() - table_start_time;

    RAISE NOTICE 'ERP PRODUCT CATEGORY: % rows | Time: %',
        rows_inserted, duration;


    /*
    ============================================================
                    TOTAL EXECUTION TIME
    ============================================================
    */

    duration := CLOCK_TIMESTAMP() - start_time;

    RAISE NOTICE '========================================';
    RAISE NOTICE 'SILVER LAYER DATA LOAD COMPLETED';
    RAISE NOTICE 'TOTAL EXECUTION TIME: %', duration;
    RAISE NOTICE '========================================';

END;

$$;


CALL silver.load_silver();
