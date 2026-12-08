WITH cleaned_statut_pret AS (
    SELECT
        NULLIF(TRIM(CD_STATUT_PRET), '') AS CD_STATUT_PRET,
        NULLIF(REGEXP_REPLACE(TRIM(LB_STATUT_PRET), '\\s+', ' '), '') AS LB_STATUT_PRET
    FROM {{ source('ipret_bronze', 'TB_STATUT_PRET') }}
)
SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY CD_STATUT_PRET
        ORDER BY LB_STATUT_PRET ASC NULLS LAST
    ) AS rn
FROM cleaned_statut_pret
