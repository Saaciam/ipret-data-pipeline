{{ config(
    materialized='incremental',
    unique_key='rejection_id'
) }}

WITH rejected_candidates AS (
    SELECT
        *,
        CASE
            WHEN CD_PERIODICITE_REMBOURSEMENT IS NULL THEN 'missing cd_periodicite_remboursement'
            WHEN LB_PERIODICITE_REMBOURSEMENT IS NULL THEN 'missing lb_periodicite_remboursement'
            WHEN rn > 1 THEN 'duplicate cd_periodicite_remboursement'
        END AS rejected_reason
    FROM {{ ref('_stg_periodicite_remboursement_deduplicated') }} AS d
    WHERE
        CD_PERIODICITE_REMBOURSEMENT IS NULL
        OR LB_PERIODICITE_REMBOURSEMENT IS NULL
        OR rn > 1
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['CD_PERIODICITE_REMBOURSEMENT', 'LB_PERIODICITE_REMBOURSEMENT', 'rn']) }} AS rejection_id,
    CD_PERIODICITE_REMBOURSEMENT,
    LB_PERIODICITE_REMBOURSEMENT,
    rn,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    rejected_reason
FROM rejected_candidates
