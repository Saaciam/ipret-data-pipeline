WITH cleaned_type_pret AS (
    SELECT
        NULLIF(TRIM(CD_TYPE_PRET), '') AS CD_TYPE_PRET,
        NULLIF(REGEXP_REPLACE(TRIM(LB_TYPE_PRET), '\\s+', ' '), '') AS LB_TYPE_PRET
    FROM {{ source('ipret_bronze', 'TB_TYPE_PRET') }}
)
SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY CD_TYPE_PRET
        ORDER BY LB_TYPE_PRET ASC NULLS LAST
    ) AS rn
FROM cleaned_type_pret
