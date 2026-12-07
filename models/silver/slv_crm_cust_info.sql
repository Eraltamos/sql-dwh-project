{{ config(alias='crm_cust_info') }}

WITH ranked_customers AS (
    SELECT
        cst_id,
        cst_key,
        cst_firstname,
        cst_lastname,
        cst_marital_status,
        cst_gndr,
        cst_create_date,
        ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
    FROM {{ ref('crm_cust_info') }}
    WHERE cst_id IS NOT NULL
)

SELECT
    cst_id,
    cst_key,
    TRIM(cst_firstname)                  AS cst_firstname,
    TRIM(cst_lastname)                   AS cst_lastname,
    CASE
        WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
        WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
        ELSE 'n/a'
    END                                  AS cst_marital_status,
    CASE
        WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
        WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
        ELSE 'n/a'
    END                                  AS cst_gndr,
    cst_create_date,
    CAST(current_timestamp AS TIMESTAMP) AS dwh_create_date
FROM ranked_customers
WHERE flag_last = 1