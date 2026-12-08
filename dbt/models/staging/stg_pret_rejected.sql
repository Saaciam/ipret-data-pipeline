{{ config(
    materialized='incremental',
    unique_key='rejection_id'
) }}

WITH rejected_candidates AS (
    SELECT
        *,
        CASE
            WHEN ID_PRET IS NULL THEN 'missing loan id'
            WHEN DT_PRET IS NULL THEN 'missing or invalid loan date'
            WHEN MT_PRET IS NULL THEN 'missing or invalid loan amount'
            WHEN NB_DUREE_REMBOURSEMENT IS NULL THEN 'missing or invalid repayment duration'
            WHEN TX_INTERET_PRET IS NULL THEN 'missing or invalid interest rate'
            WHEN CD_TYPE_PRET IS NULL THEN 'missing loan type code'
            WHEN ID_EMPRUNTEUR IS NULL THEN 'missing borrower id'
            WHEN CD_STATUT_PRET IS NULL THEN 'missing loan status code'
            WHEN CD_PERIODICITE_REMBOURSEMENT IS NULL THEN 'missing repayment frequency code'
            WHEN rn > 1 THEN 'duplicate loan id'
            WHEN NOT EXISTS (SELECT 1 FROM {{ ref('stg_emprunteur') }} AS e WHERE e.ID_EMPRUNTEUR = d.ID_EMPRUNTEUR) THEN 'unknown borrower id'
            WHEN NOT EXISTS (SELECT 1 FROM {{ ref('stg_type_pret') }} AS t WHERE t.CD_TYPE_PRET = d.CD_TYPE_PRET) THEN 'unknown loan type code'
            WHEN NOT EXISTS (SELECT 1 FROM {{ ref('stg_statut_pret') }} AS s WHERE s.CD_STATUT_PRET = d.CD_STATUT_PRET) THEN 'unknown loan status code'
            WHEN NOT EXISTS (SELECT 1 FROM {{ ref('stg_periodicite_remboursement') }} AS pr WHERE pr.CD_PERIODICITE_REMBOURSEMENT = d.CD_PERIODICITE_REMBOURSEMENT) THEN 'unknown repayment frequency code'
        END AS rejected_reason
    FROM {{ ref('_stg_pret_deduplicated') }} AS d
    WHERE
        ID_PRET IS NULL
        OR rn > 1
        OR DT_PRET IS NULL
        OR MT_PRET IS NULL
        OR NB_DUREE_REMBOURSEMENT IS NULL
        OR TX_INTERET_PRET IS NULL
        OR CD_TYPE_PRET IS NULL
        OR ID_EMPRUNTEUR IS NULL
        OR CD_STATUT_PRET IS NULL
        OR CD_PERIODICITE_REMBOURSEMENT IS NULL
        OR (NOT EXISTS (SELECT 1 FROM {{ ref('stg_emprunteur') }} AS e WHERE e.ID_EMPRUNTEUR = d.ID_EMPRUNTEUR))
        OR (NOT EXISTS (SELECT 1 FROM {{ ref('stg_type_pret') }} AS t WHERE t.CD_TYPE_PRET = d.CD_TYPE_PRET))
        OR (NOT EXISTS (SELECT 1 FROM {{ ref('stg_statut_pret') }} AS s WHERE s.CD_STATUT_PRET = d.CD_STATUT_PRET))
        OR (NOT EXISTS (SELECT 1 FROM {{ ref('stg_periodicite_remboursement') }} AS pr WHERE pr.CD_PERIODICITE_REMBOURSEMENT = d.CD_PERIODICITE_REMBOURSEMENT))
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['ID_PRET', 'DT_PRET', 'MT_PRET', 'NB_DUREE_REMBOURSEMENT', 'TX_INTERET_PRET', 'CD_TYPE_PRET', 'ID_EMPRUNTEUR', 'CD_STATUT_PRET', 'CD_PERIODICITE_REMBOURSEMENT', 'rn']) }} AS rejection_id,
    ID_PRET,
    DT_PRET,
    MT_PRET,
    NB_DUREE_REMBOURSEMENT,
    TX_INTERET_PRET,
    CD_TYPE_PRET,
    ID_EMPRUNTEUR,
    CD_STATUT_PRET,
    CD_PERIODICITE_REMBOURSEMENT,
    rn,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    rejected_reason
FROM rejected_candidates
