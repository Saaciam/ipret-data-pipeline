{{ config(
    materialized='incremental',
    unique_key='rejection_id'
) }}

WITH rejected_candidates AS (
    SELECT
        *,
        CASE
            WHEN CD_TYPE_PRET IS NULL THEN 'missing cd_type_pret'
            WHEN LB_TYPE_PRET IS NULL THEN 'missing lb_type_pret'
            WHEN rn > 1 THEN 'duplicate cd_type_pret'
        END AS rejected_reason
    FROM {{ ref('_stg_type_pret_deduplicated') }} AS d
    WHERE
        CD_TYPE_PRET IS NULL
        OR LB_TYPE_PRET IS NULL
        OR rn > 1
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['CD_TYPE_PRET', 'LB_TYPE_PRET', 'rn']) }} AS rejection_id,
    CD_TYPE_PRET,
    LB_TYPE_PRET,
    rn,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    rejected_reason
FROM rejected_candidates
