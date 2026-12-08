WITH cleaned_type_emprunteur AS (
    SELECT
        NULLIF(TRIM(CD_TYPE_EMPRUNTEUR), '') AS CD_TYPE_EMPRUNTEUR,
        NULLIF(REGEXP_REPLACE(TRIM(LB_TYPE_EMPRUNTEUR), '\\s+', ' '), '') AS LB_TYPE_EMPRUNTEUR
    FROM {{ source('ipret_bronze', 'TB_TYPE_EMPRUNTEUR') }}
)
SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY CD_TYPE_EMPRUNTEUR
        ORDER BY LB_TYPE_EMPRUNTEUR ASC NULLS LAST
    ) AS rn
FROM cleaned_type_emprunteur
