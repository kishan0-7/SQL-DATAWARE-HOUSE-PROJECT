
/*
================================================================
                  BRONZE LAYER - DATA LOADING
================================================================

Purpose:
1. Create a stored procedure to load data into Bronze tables.
2. Truncate existing records before loading fresh data.
3. Import six CSV files from CRM and ERP source systems.
4. Display the number of rows loaded into each table.
5. Calculate individual table loading durations.
6. Calculate total execution duration.
7. Handle errors using PL/pgSQL exception handling.
8. Identify the table responsible for a loading failure.

TECHNOLOGIES USED:
- PostgreSQL
- PL/pgSQL
- COPY command
- Built-in functions
- Exception handling

IMPORTANT:
TRUNCATE removes existing records before loading.
Running this procedure again replaces the existing Bronze data.

================================================================
*/


/*
================================================================
              1. CREATE BRONZE LOADING PROCEDURE
================================================================

Purpose:
Create or replace the procedure responsible for loading
all six CRM and ERP CSV files into Bronze tables.

================================================================
*/


CREATE OR REPLACE PROCEDURE bronze.load_bronze()

LANGUAGE plpgsql

AS $$

/*
================================================================
                    1.1 DECLARE VARIABLES
================================================================

rows_loaded:
Stores the number of rows imported by the last COPY command.

start_time:
Stores the overall procedure start time.

table_start_time:
Stores the starting time for each individual table load.

current_table:
Identifies the table currently being loaded.

Error variables:
Store error message and diagnostic information.

================================================================
*/

DECLARE

    rows_loaded BIGINT;

    start_time TIMESTAMPTZ := clock_timestamp();

    table_start_time TIMESTAMPTZ;

    current_table TEXT := 'Not started';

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
                    DATA LOADING BLOCK
    ============================================================

    All six loading operations are executed sequentially.

    If any operation fails, control moves to the EXCEPTION
    block and the loading changes within this inner block
    are rolled back.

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
        */

        current_table := 'crm_cust_info';

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> [1/6] Loading CRM Customer Information...';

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
        */

        current_table := 'crm_prd_info';

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> [2/6] Loading CRM Product Information...';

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
        */

        current_table := 'crm_sales_details';

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> [3/6] Loading CRM Sales Details...';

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
        */

        current_table := 'erp_cust';

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> [4/6] Loading ERP Customer Information...';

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
        */

        current_table := 'erp_loc';

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> [5/6] Loading ERP Location Information...';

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
        */

        current_table := 'erp_cat';

        table_start_time := clock_timestamp();

        RAISE NOTICE '';
        RAISE NOTICE '>> [6/6] Loading ERP Category Information...';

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

        EXTRACT(EPOCH FROM ...):
        Converts elapsed time into numeric seconds.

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
                    1.4 EXCEPTION BLOCK
    ============================================================

    WHEN OTHERS:
    Catches most runtime errors.

    GET STACKED DIAGNOSTICS:
    Retrieves information about the original error.

    RAISE:
    Re-throws the original error so PostgreSQL reports failure.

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

            RAISE NOTICE 'Failed Table: %',
                current_table;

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
Verify that the load_bronze procedure exists in the
Bronze schema.

pg_proc:
Stores PostgreSQL function and procedure information.

pg_namespace:
Stores PostgreSQL schema information.

prokind = 'p':
Identifies PostgreSQL procedures.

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
Execute all six data-loading operations.

CALL:
Executes an existing PostgreSQL stored procedure.

Check the Messages tab in pgAdmin for:
- Loading sequence.
- Rows loaded into each table.
- Individual loading durations.
- Total execution duration.
- Error details, if any.

================================================================
*/


CALL bronze.load_bronze();


/*
================================================================
                 END OF BRONZE DATA LOADING
================================================================
*/
