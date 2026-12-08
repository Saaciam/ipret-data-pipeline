{{ config(
    materialized='incremental',
    unique_key='rejection_id'
) }}

WITH rejected_candidates AS (
    SELECT
        *,
        CASE
            WHEN ID_REMBOURSEMENT IS NULL THEN 'missing repayment id'
            WHEN DT_REMBOURSEMENT IS NULL THEN 'missing or invalid repayment date'
            WHEN MT_REMBOURSE IS NULL THEN 'missing or invalid repayment amount'
            WHEN MT_CAPITAL_PAYE IS NULL THEN 'missing or invalid capital paid'
            WHEN MT_INTERET_PAYE IS NULL THEN 'missing or invalid interest paid'
            WHEN CD_MODE_REMBOURSEMENT IS NULL THEN 'missing repayment method code'
            WHEN ID_PRET IS NULL THEN 'missing loan id'
            WHEN rn > 1 THEN 'duplicate repayment id'
            WHEN NOT EXISTS (SELECT 1 FROM {{ ref('stg_mode_remboursement') }} AS m WHERE m.CD_MODE_REMBOURSEMENT = d.CD_MODE_REMBOURSEMENT) THEN 'unknown repayment method code'
            WHEN NOT EXISTS (SELECT 1 FROM {{ ref('stg_pret') }} AS p WHERE p.ID_PRET = d.ID_PRET) THEN 'unknown loan id'
        END AS rejected_reason
    FROM {{ ref('_stg_remboursement_deduplicated') }} AS d
    WHERE
        ID_REMBOURSEMENT IS NULL
        OR rn > 1
        OR DT_REMBOURSEMENT IS NULL
        OR MT_REMBOURSE IS NULL
        OR MT_CAPITAL_PAYE IS NULL
        OR MT_INTERET_PAYE IS NULL
        OR CD_MODE_REMBOURSEMENT IS NULL
        OR ID_PRET IS NULL
        OR (NOT EXISTS (SELECT 1 FROM {{ ref('stg_mode_remboursement') }} AS m WHERE m.CD_MODE_REMBOURSEMENT = d.CD_MODE_REMBOURSEMENT))
        OR (NOT EXISTS (SELECT 1 FROM {{ ref('stg_pret') }} AS p WHERE p.ID_PRET = d.ID_PRET))
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['ID_REMBOURSEMENT', 'DT_REMBOURSEMENT', 'MT_REMBOURSE', 'MT_CAPITAL_PAYE', 'MT_INTERET_PAYE', 'CD_MODE_REMBOURSEMENT', 'ID_PRET', 'rn']) }} AS rejection_id,
    ID_REMBOURSEMENT,
    DT_REMBOURSEMENT,
    MT_REMBOURSE,
    MT_CAPITAL_PAYE,
    MT_INTERET_PAYE,
    CD_MODE_REMBOURSEMENT,
    ID_PRET,
    rn,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    rejected_reason
FROM rejected_candidates
