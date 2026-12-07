{{ config(alias='crm_sales_details') }}

SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    CASE
        WHEN sls_order_dt = 0 OR length(CAST(sls_order_dt AS VARCHAR)) != 8 THEN NULL
        ELSE strptime(CAST(sls_order_dt AS VARCHAR), '%Y%m%d')::DATE
    END                                  AS sls_order_dt,
    CASE
        WHEN sls_ship_dt = 0 OR length(CAST(sls_ship_dt AS VARCHAR)) != 8 THEN NULL
        ELSE strptime(CAST(sls_ship_dt AS VARCHAR), '%Y%m%d')::DATE
    END                                  AS sls_ship_dt,
    CASE
        WHEN sls_due_dt = 0 OR length(CAST(sls_due_dt AS VARCHAR)) != 8 THEN NULL
        ELSE strptime(CAST(sls_due_dt AS VARCHAR), '%Y%m%d')::DATE
    END                                  AS sls_due_dt,
    CASE
        WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
            THEN sls_quantity * ABS(sls_price)
        ELSE sls_sales
    END                                  AS sls_sales,
    sls_quantity,
    CAST(
        CASE
            WHEN sls_price IS NULL OR sls_price <= 0
                THEN sls_sales / NULLIF(sls_quantity, 0)
            ELSE sls_price
        END AS INTEGER
    )                                    AS sls_price,
    CAST(current_timestamp AS TIMESTAMP) AS dwh_create_date
FROM {{ ref('crm_sales_details') }}