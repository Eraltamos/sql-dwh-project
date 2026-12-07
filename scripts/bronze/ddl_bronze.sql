/*
===============================================================================
DDL Script: Create Bronze Tables (Idiomatic DuckDB 2.0)
===============================================================================
Script Purpose:
    Creates the six raw ingestion tables in the 'bronze' schema using native
    DuckDB 2.0 data types (unbounded VARCHAR, INTEGER, DATE, TIMESTAMP).
===============================================================================
*/

DROP TABLE IF EXISTS bronze.crm_cust_info;
CREATE TABLE bronze.crm_cust_info (
    cst_id              INTEGER,
    cst_key             VARCHAR,
    cst_firstname       VARCHAR,
    cst_lastname        VARCHAR,
    cst_marital_status  VARCHAR,
    cst_gndr            VARCHAR,
    cst_create_date     DATE
);

DROP TABLE IF EXISTS bronze.crm_prd_info;
CREATE TABLE bronze.crm_prd_info (
    prd_id       INTEGER,
    prd_key      VARCHAR,
    prd_nm       VARCHAR,
    prd_cost     INTEGER,
    prd_line     VARCHAR,
    prd_start_dt TIMESTAMP,
    prd_end_dt   TIMESTAMP
);

DROP TABLE IF EXISTS bronze.crm_sales_details;
CREATE TABLE bronze.crm_sales_details (
    sls_ord_num  VARCHAR,
    sls_prd_key  VARCHAR,
    sls_cust_id  INTEGER,
    sls_order_dt INTEGER,
    sls_ship_dt  INTEGER,
    sls_due_dt   INTEGER,
    sls_sales    INTEGER,
    sls_quantity INTEGER,
    sls_price    INTEGER
);

DROP TABLE IF EXISTS bronze.erp_loc_a101;
CREATE TABLE bronze.erp_loc_a101 (
    cid    VARCHAR,
    cntry  VARCHAR
);

DROP TABLE IF EXISTS bronze.erp_cust_az12;
CREATE TABLE bronze.erp_cust_az12 (
    cid    VARCHAR,
    bdate  DATE,
    gen    VARCHAR
);

DROP TABLE IF EXISTS bronze.erp_px_cat_g1v2;
CREATE TABLE bronze.erp_px_cat_g1v2 (
    id           VARCHAR,
    cat          VARCHAR,
    subcat       VARCHAR,
    maintenance  VARCHAR
);