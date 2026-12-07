{{ config(alias='erp_px_cat_g1v2') }}

SELECT
    id,
    cat,
    subcat,
    maintenance,
    CAST(current_timestamp AS TIMESTAMP) AS dwh_create_date
FROM {{ ref('erp_px_cat_g1v2') }}