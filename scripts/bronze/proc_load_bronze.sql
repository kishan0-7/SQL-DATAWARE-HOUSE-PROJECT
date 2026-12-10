
/*
================================================================
                  BRONZE LAYER - DATA LOADING
================================================================

Purpose:
1. Create a stored procedure to load data into Bronze tables.
2. Truncate existing records before loading fresh data.
3. Import CSV files from CRM and ERP source systems.
4. Display the number of rows loaded into each table.
5. Calculate individual table loading durations.
6. Calculate the total execution duration.
7. Handle errors using TRY/CATCH-style exception handling.
8. Verify the existence of the stored procedure.
9. Validate the number of records loaded into each table.

TECHNOLOGIES USED:
- PostgreSQL
- PL/pgSQL
- COPY command
- Built-in functions
- Exception handling

IMPORTANT:
This procedure uses TRUNCATE before COPY.
Running it again replaces the existing Bronze data.

================================================================
*/


/*
================================================================
              1. CREATE BRONZE LOADING PROCEDURE
================================================================

Purpose:
Create or replace the stored procedure responsible for
loading all six CRM and ERP CSV files into Bronze tables.

CREATE OR REPLACE:
Creates the procedure if it does not exist, or updates
the existing procedure if it already exists.

================================================================
*/


CREATE OR REPLACE PROCEDURE bronze.load_bronze()

LANGUAGE plpgsql

AS $$

/*
================================================================
                    1.1 DECLARE VARIABLES
================================================================

Purpose:
Declare variables required for:
- Tracking the number of rows loaded.
- Recording the overall execution start time.
- Recording individual table loading start times.
- Storing error messages and diagnostic information.

================================================================
*/

DECLARE

    rows_loaded BIGINT;

    start_time TIMESTAMPTZ := clock_timestamp();

    table_start_time TIMESTAMPTZ;

    error_message TEXT;
    error_detail TEXT;
    error_hint TEXT;


/*
================================================================
                    1.2 BEGIN PROCEDURE
================================================================
*/

BEGIN

    /*
    ============================================================
                    TRY BLOCK - DATA LOADING
    ============================================================

    Purpose:
    Execute all six data-loading operations.

    If any operation fails, control moves to the EXCEPTION
    block, where the error is captured and handled.

    ============================================================
    */

    BEGIN

        RAISE NOTICE '';
        RAISE NOTICE '================================================';
        RAISE NOTICE '          BRONZE DATA LOADING STARTED            ';
        RAISE NOTICE '================================================';


        /*
        ========================================================
                1.2.1 CRM CUSTOMER INFORMATION
        ========================================================

        Purpose:
        Load customer information from the CRM source CSV.

        Steps:
        1. Record the starting time.
        2. Truncate existing customer records.
        3. Import fresh records using COPY.
        4. Capture the number of imported rows.
        5. Display row count and execution duration.

        ========================================================
        */

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> Loading CRM Customer Information...';

        TRUNCATE TABLE bronze.crm_cust_info;

        COPY bronze.crm_cust_info
        FROM '/Users/Shared/sql_dw_datasets/source_crm/cust_info.csv'
        WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

        GET DIAGNOSTICS rows_loaded = ROW_COUNT;

        RAISE NOTICE '   Rows loaded: %', rows_loaded;

        RAISE NOTICE '   Duration: %',
            clock_timestamp() - table_start_time;


        /*
        ========================================================
                1.2.2 CRM PRODUCT INFORMATION
        ========================================================

        Purpose:
        Load product information from the CRM source CSV.

        ========================================================
        */

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> Loading CRM Product Information...';

        TRUNCATE TABLE bronze.crm_prd_info;

        COPY bronze.crm_prd_info
        FROM '/Users/Shared/sql_dw_datasets/source_crm/prd_info.csv'
        WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

        GET DIAGNOSTICS rows_loaded = ROW_COUNT;

        RAISE NOTICE '   Rows loaded: %', rows_loaded;

        RAISE NOTICE '   Duration: %',
            clock_timestamp() - table_start_time;


        /*
        ========================================================
                  1.2.3 CRM SALES DETAILS
        ========================================================

        Purpose:
        Load sales transaction details from the CRM source CSV.

        ========================================================
        */

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> Loading CRM Sales Details...';

        TRUNCATE TABLE bronze.crm_sales_details;

        COPY bronze.crm_sales_details
        FROM '/Users/Shared/sql_dw_datasets/source_crm/sales_details.csv'
        WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

        GET DIAGNOSTICS rows_loaded = ROW_COUNT;

        RAISE NOTICE '   Rows loaded: %', rows_loaded;

        RAISE NOTICE '   Duration: %',
            clock_timestamp() - table_start_time;


        /*
        ========================================================
                  1.2.4 ERP CUSTOMER INFORMATION
        ========================================================

        Purpose:
        Load customer information from the ERP source CSV.

        ========================================================
        */

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> Loading ERP Customer Information...';

        TRUNCATE TABLE bronze.erp_cust;

        COPY bronze.erp_cust
        FROM '/Users/Shared/sql_dw_datasets/source_erp/CUST_AZ12.csv'
        WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

        GET DIAGNOSTICS rows_loaded = ROW_COUNT;

        RAISE NOTICE '   Rows loaded: %', rows_loaded;

        RAISE NOTICE '   Duration: %',
            clock_timestamp() - table_start_time;


        /*
        ========================================================
                  1.2.5 ERP LOCATION INFORMATION
        ========================================================

        Purpose:
        Load customer location information from the ERP CSV.

        ========================================================
        */

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> Loading ERP Location Information...';

        TRUNCATE TABLE bronze.erp_loc;

        COPY bronze.erp_loc
        FROM '/Users/Shared/sql_dw_datasets/source_erp/LOC_A101.csv'
        WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

        GET DIAGNOSTICS rows_loaded = ROW_COUNT;

        RAISE NOTICE '   Rows loaded: %', rows_loaded;

        RAISE NOTICE '   Duration: %',
            clock_timestamp() - table_start_time;


        /*
        ========================================================
                  1.2.6 ERP CATEGORY INFORMATION
        ========================================================

        Purpose:
        Load product category and maintenance information
        from the ERP source CSV.

        ========================================================
        */

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> Loading ERP Category Information...';

        TRUNCATE TABLE bronze.erp_cat;

        COPY bronze.erp_cat
        FROM '/Users/Shared/sql_dw_datasets/source_erp/PX_CAT_G1V2.csv'
        WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

        GET DIAGNOSTICS rows_loaded = ROW_COUNT;

        RAISE NOTICE '   Rows loaded: %', rows_loaded;

        RAISE NOTICE '   Duration: %',
            clock_timestamp() - table_start_time;


        /*
        ========================================================
                    1.3 TOTAL EXECUTION TIME
        ========================================================

        Purpose:
        Calculate and display the total duration taken by
        the Bronze data-loading process.

        clock_timestamp():
        Returns the actual current timestamp.

        EXTRACT(EPOCH FROM ...):
        Converts the elapsed time into numeric seconds.

        ========================================================
        */

        RAISE NOTICE '';
        RAISE NOTICE '================================================';
        RAISE NOTICE '       BRONZE DATA LOADING COMPLETED             ';
        RAISE NOTICE '================================================';

        RAISE NOTICE 'Total Duration: % seconds',
            EXTRACT(EPOCH FROM (clock_timestamp() - start_time));


    /*
    ============================================================
                    1.4 EXCEPTION BLOCK - ERROR HANDLING
    ============================================================

    Purpose:
    Handle errors that occur during the data-loading process.

    WHEN OTHERS:
    Catches most runtime errors.

    GET STACKED DIAGNOSTICS:
    Retrieves detailed information about the error.

    RAISE:
    Re-throws the original error after displaying its details.

    ============================================================
    */

    EXCEPTION

        WHEN OTHERS THEN

            GET STACKED DIAGNOSTICS
                error_message = MESSAGE_TEXT,
                error_detail = PG_EXCEPTION_DETAIL,
                error_hint = PG_EXCEPTION_HINT;


            RAISE NOTICE '';

            RAISE NOTICE '================================================';
            RAISE NOTICE '          BRONZE DATA LOADING FAILED              ';
            RAISE NOTICE '================================================';

            RAISE NOTICE 'Error Message: %',
                error_message;

            RAISE NOTICE 'Error Detail: %',
                COALESCE(error_detail, 'No additional detail');

            RAISE NOTICE 'Error Hint: %',
                COALESCE(error_hint, 'No additional hint');

            RAISE NOTICE 'Time Before Failure: % seconds',
                EXTRACT(EPOCH FROM (clock_timestamp() - start_time));


            -- Re-throw the original error
            RAISE;


    END;

END;

$$;


/*
================================================================
                  2. VERIFY STORED PROCEDURE
================================================================

Purpose:
Check whether the load_bronze procedure exists in the
Bronze schema after its creation.

pg_proc:
PostgreSQL system catalog storing function and procedure
information.

pg_namespace:
PostgreSQL system catalog storing schema information.

prokind = 'p':
Identifies PostgreSQL procedures.

IMPORTANT:
This query verifies the procedure's existence.
It does not execute the procedure or verify CSV loading.

================================================================
*/


SELECT
    n.nspname AS schema_name,
    p.proname AS procedure_name,
    p.prokind

FROM pg_proc p

JOIN pg_namespace n
    ON p.pronamespace = n.oid

WHERE n.nspname = 'bronze'
  AND p.proname = 'load_bronze'
  AND p.prokind = 'p';


/*
================================================================
                  3. EXECUTE BRONZE PROCEDURE
================================================================

Purpose:
Call the stored procedure to execute all six data-loading
operations.

CALL:
Executes an existing PostgreSQL stored procedure.

The procedure will:
1. Truncate existing records.
2. Import fresh CSV records.
3. Display individual table row counts.
4. Display individual loading durations.
5. Display total execution duration.
6. Handle and report runtime errors.

================================================================
*/


CALL bronze.load_bronze();


/*
================================================================
                  4. DATA VALIDATION
================================================================

Purpose:
Verify the total number of records loaded into each Bronze
table after successful procedure execution.

COUNT(*):
Returns the total number of rows in a table.

UNION ALL:
Combines the results of multiple SELECT statements
without removing duplicate rows.

================================================================
*/


SELECT
    'crm_cust_info' AS table_name,
    COUNT(*) AS total_rows
FROM bronze.crm_cust_info

UNION ALL

SELECT
    'crm_prd_info',
    COUNT(*)
FROM bronze.crm_prd_info

UNION ALL

SELECT
    'crm_sales_details',
    COUNT(*)
FROM bronze.crm_sales_details

UNION ALL

SELECT
    'erp_cust',
    COUNT(*)
FROM bronze.erp_cust

UNION ALL

SELECT
    'erp_loc',
    COUNT(*)
FROM bronze.erp_loc

UNION ALL

SELECT
    'erp_cat',
    COUNT(*)
FROM bronze.erp_cat;


/*
================================================================
                 END OF BRONZE DATA LOADING
================================================================
*/
