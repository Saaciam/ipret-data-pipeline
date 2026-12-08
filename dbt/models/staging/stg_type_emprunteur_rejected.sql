{{ config(
    materialized='incremental',
    unique_key='rejection_id'
) }}

WITH rejected_candidates AS (
    SELECT
        *,
        CASE
            WHEN CD_TYPE_EMPRUNTEUR IS NULL THEN 'missing cd_type_emprunteur'
            WHEN LB_TYPE_EMPRUNTEUR IS NULL THEN 'missing lb_type_emprunteur'
            WHEN rn > 1 THEN 'duplicate cd_type_emprunteur'
        END AS rejected_reason
    FROM {{ ref('_stg_type_emprunteur_deduplicated') }} AS d
    WHERE
        CD_TYPE_EMPRUNTEUR IS NULL
        OR LB_TYPE_EMPRUNTEUR IS NULL
        OR rn > 1
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['CD_TYPE_EMPRUNTEUR', 'LB_TYPE_EMPRUNTEUR', 'rn']) }} AS rejection_id,
    CD_TYPE_EMPRUNTEUR,
    LB_TYPE_EMPRUNTEUR,
    rn,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    rejected_reason
FROM rejected_candidates
