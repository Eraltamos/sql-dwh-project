SELECT
    CAST(id AS VARCHAR)          AS id,
    CAST(cat AS VARCHAR)         AS cat,
    CAST(subcat AS VARCHAR)      AS subcat,
    CAST(maintenance AS VARCHAR) AS maintenance
FROM {{ source('source_erp', 'px_cat_g1v2') }}