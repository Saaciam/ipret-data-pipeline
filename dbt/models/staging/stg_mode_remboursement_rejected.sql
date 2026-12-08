{{ config(
    materialized='incremental',
    unique_key='rejection_id'
) }}

WITH rejected_candidates AS (
    SELECT
        *,
        CASE
            WHEN CD_MODE_REMBOURSEMENT IS NULL THEN 'missing cd_mode_remboursement'
            WHEN LB_MODE_REMBOURSEMENT IS NULL THEN 'missing lb_mode_remboursement'
            WHEN rn > 1 THEN 'duplicate cd_mode_remboursement'
        END AS rejected_reason
    FROM {{ ref('_stg_mode_remboursement_deduplicated') }} AS d
    WHERE
        CD_MODE_REMBOURSEMENT IS NULL
        OR LB_MODE_REMBOURSEMENT IS NULL
        OR rn > 1
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['CD_MODE_REMBOURSEMENT', 'LB_MODE_REMBOURSEMENT', 'rn']) }} AS rejection_id,
    CD_MODE_REMBOURSEMENT,
    LB_MODE_REMBOURSEMENT,
    rn,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    rejected_reason
FROM rejected_candidates
