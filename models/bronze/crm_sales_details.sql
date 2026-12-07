SELECT
    CAST(sls_ord_num AS VARCHAR)  AS sls_ord_num,
    CAST(sls_prd_key AS VARCHAR)  AS sls_prd_key,
    CAST(sls_cust_id AS INTEGER)  AS sls_cust_id,
    CAST(sls_order_dt AS INTEGER) AS sls_order_dt,
    CAST(sls_ship_dt AS INTEGER)  AS sls_ship_dt,
    CAST(sls_due_dt AS INTEGER)   AS sls_due_dt,
    CAST(sls_sales AS INTEGER)    AS sls_sales,
    CAST(sls_quantity AS INTEGER) AS sls_quantity,
    CAST(sls_price AS INTEGER)    AS sls_price
FROM {{ source('source_crm', 'sales_details') }}