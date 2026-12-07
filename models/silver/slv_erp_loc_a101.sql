{{ config(alias='erp_loc_a101') }}

SELECT
    REPLACE(cid, '-', '')                AS cid,
    CASE
        WHEN TRIM(cntry) = 'DE' THEN 'Germany'
        WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
        WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
        ELSE TRIM(cntry)
    END                                  AS cntry,
    CAST(current_timestamp AS TIMESTAMP) AS dwh_create_date
FROM {{ ref('erp_loc_a101') }}