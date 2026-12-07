SELECT
    CAST(prd_id AS INTEGER)         AS prd_id,
    CAST(prd_key AS VARCHAR)        AS prd_key,
    CAST(prd_nm AS VARCHAR)         AS prd_nm,
    CAST(prd_cost AS INTEGER)       AS prd_cost,
    CAST(prd_line AS VARCHAR)       AS prd_line,
    CAST(prd_start_dt AS TIMESTAMP) AS prd_start_dt,
    CAST(prd_end_dt AS TIMESTAMP)   AS prd_end_dt
FROM {{ source('source_crm', 'prd_info') }}