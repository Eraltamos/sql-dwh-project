SELECT
    CAST(cst_id AS INTEGER)             AS cst_id,
    CAST(cst_key AS VARCHAR)            AS cst_key,
    CAST(cst_firstname AS VARCHAR)      AS cst_firstname,
    CAST(cst_lastname AS VARCHAR)       AS cst_lastname,
    CAST(cst_marital_status AS VARCHAR) AS cst_marital_status,
    CAST(cst_gndr AS VARCHAR)           AS cst_gndr,
    CAST(cst_create_date AS DATE)       AS cst_create_date
FROM {{ source('source_crm', 'cust_info') }}