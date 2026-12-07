SELECT
    CAST(cid AS VARCHAR)   AS cid,
    CAST(cntry AS VARCHAR) AS cntry
FROM {{ source('source_erp', 'loc_a101') }}