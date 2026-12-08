{{ config(
    materialized='incremental',
    unique_key='rejection_id'
) }}

WITH rejected_candidates AS (
    SELECT
        *,
        CASE
            WHEN CD_STATUT_EMPRUNTEUR IS NULL THEN 'missing cd_statut_emprunteur'
            WHEN LB_STATUT_EMPRUNTEUR IS NULL THEN 'missing lb_statut_emprunteur'
            WHEN rn > 1 THEN 'duplicate cd_statut_emprunteur'
        END AS rejected_reason
    FROM {{ ref('_stg_statut_emprunteur_deduplicated') }} AS d
    WHERE
        CD_STATUT_EMPRUNTEUR IS NULL
        OR LB_STATUT_EMPRUNTEUR IS NULL
        OR rn > 1
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['CD_STATUT_EMPRUNTEUR', 'LB_STATUT_EMPRUNTEUR', 'rn']) }} AS rejection_id,
    CD_STATUT_EMPRUNTEUR,
    LB_STATUT_EMPRUNTEUR,
    rn,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    rejected_reason
FROM rejected_candidates
