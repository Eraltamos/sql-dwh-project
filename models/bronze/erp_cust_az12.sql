SELECT
    CAST(cid AS VARCHAR) AS cid,
    CAST(bdate AS DATE)  AS bdate,
    CAST(gen AS VARCHAR) AS gen
FROM {{ source('source_erp', 'cust_az12') }}