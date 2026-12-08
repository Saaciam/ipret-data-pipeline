{{ config(
    materialized='incremental',
    unique_key='rejection_id'
) }}

WITH rejected_candidates AS (
    SELECT
        *,
        CASE
            WHEN CD_STATUT_PRET IS NULL THEN 'missing cd_statut_pret'
            WHEN LB_STATUT_PRET IS NULL THEN 'missing lb_statut_pret'
            WHEN rn > 1 THEN 'duplicate cd_statut_pret'
        END AS rejected_reason
    FROM {{ ref('_stg_statut_pret_deduplicated') }} AS d
    WHERE
        CD_STATUT_PRET IS NULL
        OR LB_STATUT_PRET IS NULL
        OR rn > 1
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['CD_STATUT_PRET', 'LB_STATUT_PRET', 'rn']) }} AS rejection_id,
    CD_STATUT_PRET,
    LB_STATUT_PRET,
    rn,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    rejected_reason
FROM rejected_candidates
