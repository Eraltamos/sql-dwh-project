/*
===============================================================================
Load Script: Bronze Layer (Source CSV -> Bronze Tables in DuckDB 2.0)
===============================================================================
Script Purpose:
    Truncates the six raw tables in the 'bronze' schema and loads fresh data
    from the local CSV files using relative paths from the project root.
===============================================================================
*/

-- Loading CRM Tables
TRUNCATE TABLE bronze.crm_cust_info;
COPY bronze.crm_cust_info FROM 'datasets/source_crm/cust_info.csv' (HEADER, DELIMITER ',');

TRUNCATE TABLE bronze.crm_prd_info;
COPY bronze.crm_prd_info FROM 'datasets/source_crm/prd_info.csv' (HEADER, DELIMITER ',');

TRUNCATE TABLE bronze.crm_sales_details;
COPY bronze.crm_sales_details FROM 'datasets/source_crm/sales_details.csv' (HEADER, DELIMITER ',');

-- Loading ERP Tables (matching exact filename casing)
TRUNCATE TABLE bronze.erp_loc_a101;
COPY bronze.erp_loc_a101 FROM 'datasets/source_erp/LOC_A101.csv' (HEADER, DELIMITER ',');

TRUNCATE TABLE bronze.erp_cust_az12;
COPY bronze.erp_cust_az12 FROM 'datasets/source_erp/CUST_AZ12.csv' (HEADER, DELIMITER ',');

TRUNCATE TABLE bronze.erp_px_cat_g1v2;
COPY bronze.erp_px_cat_g1v2 FROM 'datasets/source_erp/PX_CAT_G1V2.csv' (HEADER, DELIMITER ',');