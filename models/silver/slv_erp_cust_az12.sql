{{ config(alias='erp_cust_az12') }}

SELECT
    CASE
        WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, length(cid))
        ELSE cid
    END                                  AS cid,
    CASE
        WHEN bdate > current_date THEN NULL
        ELSE bdate
    END                                  AS bdate,
    CASE
        WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
        WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
        ELSE 'n/a'
    END                                  AS gen,
    CAST(current_timestamp AS TIMESTAMP) AS dwh_create_date
FROM {{ ref('erp_cust_az12') }}