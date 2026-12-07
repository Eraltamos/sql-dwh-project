/*
===============================================================================
DDL Script: Create Silver Tables (Idiomatic DuckDB 2.0)
===============================================================================
Script Purpose:
    Creates the six cleansed and standardized tables in the 'silver' schema,
    dropping existing tables if they already exist.
    Includes technical audit metadata ('dwh_create_date') populated automatically.
===============================================================================
*/

DROP TABLE IF EXISTS silver.crm_cust_info;
CREATE TABLE silver.crm_cust_info (
    cst_id             INTEGER,
    cst_key            VARCHAR,
    cst_firstname      VARCHAR,
    cst_lastname       VARCHAR,
    cst_marital_status VARCHAR,
    cst_gndr           VARCHAR,
    cst_create_date    DATE,
    dwh_create_date    TIMESTAMP DEFAULT current_timestamp
);

DROP TABLE IF EXISTS silver.crm_prd_info;
CREATE TABLE silver.crm_prd_info (
    prd_id          INTEGER,
    cat_id          VARCHAR,
    prd_key         VARCHAR,
    prd_nm          VARCHAR,
    prd_cost        INTEGER,
    prd_line        VARCHAR,
    prd_start_dt    DATE,
    prd_end_dt      DATE,
    dwh_create_date TIMESTAMP DEFAULT current_timestamp
);

DROP TABLE IF EXISTS silver.crm_sales_details;
CREATE TABLE silver.crm_sales_details (
    sls_ord_num     VARCHAR,
    sls_prd_key     VARCHAR,
    sls_cust_id     INTEGER,
    sls_order_dt    DATE,
    sls_ship_dt     DATE,
    sls_due_dt      DATE,
    sls_sales       INTEGER,
    sls_quantity    INTEGER,
    sls_price       INTEGER,
    dwh_create_date TIMESTAMP DEFAULT current_timestamp
);

DROP TABLE IF EXISTS silver.erp_loc_a101;
CREATE TABLE silver.erp_loc_a101 (
    cid             VARCHAR,
    cntry           VARCHAR,
    dwh_create_date TIMESTAMP DEFAULT current_timestamp
);

DROP TABLE IF EXISTS silver.erp_cust_az12;
CREATE TABLE silver.erp_cust_az12 (
    cid             VARCHAR,
    bdate           DATE,
    gen             VARCHAR,
    dwh_create_date TIMESTAMP DEFAULT current_timestamp
);

DROP TABLE IF EXISTS silver.erp_px_cat_g1v2;
CREATE TABLE silver.erp_px_cat_g1v2 (
    id              VARCHAR,
    cat             VARCHAR,
    subcat          VARCHAR,
    maintenance     VARCHAR,
    dwh_create_date TIMESTAMP DEFAULT current_timestamp
);
