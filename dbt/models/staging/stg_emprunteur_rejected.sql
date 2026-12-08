{{ config(
    materialized='incremental',
    unique_key='rejection_id'
) }}

WITH rejected_candidates AS (
    SELECT
        *,
        CASE
            WHEN ID_EMPRUNTEUR IS NULL THEN 'missing borrower id'
            WHEN LB_NOM_EMPRUNTEUR IS NULL THEN 'missing borrower last name'
            WHEN LB_PRENOM_EMPRUNTEUR IS NULL THEN 'missing borrower first name'
            WHEN DT_NAISSANCE_EMPRUNTEUR IS NULL THEN 'missing or invalid birth date'
            WHEN CD_TYPE_EMPRUNTEUR IS NULL THEN 'missing borrower type code'
            WHEN CD_STATUT_EMPRUNTEUR IS NULL THEN 'missing borrower status code'
            WHEN rn > 1 THEN 'duplicate borrower id'
            WHEN NOT EXISTS (SELECT 1 FROM {{ ref('stg_type_emprunteur') }} AS t WHERE t.CD_TYPE_EMPRUNTEUR = d.CD_TYPE_EMPRUNTEUR) THEN 'unknown borrower type code'
            WHEN NOT EXISTS (SELECT 1 FROM {{ ref('stg_statut_emprunteur') }} AS s WHERE s.CD_STATUT_EMPRUNTEUR = d.CD_STATUT_EMPRUNTEUR) THEN 'unknown borrower status code'
        END AS rejected_reason
    FROM {{ ref('_stg_emprunteur_deduplicated') }} AS d
    WHERE
        ID_EMPRUNTEUR IS NULL
        OR rn > 1
        OR LB_NOM_EMPRUNTEUR IS NULL
        OR LB_PRENOM_EMPRUNTEUR IS NULL
        OR DT_NAISSANCE_EMPRUNTEUR IS NULL
        OR CD_TYPE_EMPRUNTEUR IS NULL
        OR CD_STATUT_EMPRUNTEUR IS NULL
        OR (NOT EXISTS (SELECT 1 FROM {{ ref('stg_type_emprunteur') }} AS t WHERE t.CD_TYPE_EMPRUNTEUR = d.CD_TYPE_EMPRUNTEUR))
        OR (NOT EXISTS (SELECT 1 FROM {{ ref('stg_statut_emprunteur') }} AS s WHERE s.CD_STATUT_EMPRUNTEUR = d.CD_STATUT_EMPRUNTEUR))
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['ID_EMPRUNTEUR', 'LB_CIVILITE_EMPRUNTEUR', 'LB_NOM_EMPRUNTEUR', 'LB_PRENOM_EMPRUNTEUR', 'DT_NAISSANCE_EMPRUNTEUR', 'LB_EMAIL_EMPRUNTEUR', 'CD_POSTAL_EMPRUNTEUR', 'CD_TYPE_EMPRUNTEUR', 'CD_STATUT_EMPRUNTEUR', 'rn']) }} AS rejection_id,
    ID_EMPRUNTEUR,
    LB_CIVILITE_EMPRUNTEUR,
    LB_NOM_EMPRUNTEUR,
    LB_PRENOM_EMPRUNTEUR,
    DT_NAISSANCE_EMPRUNTEUR,
    LB_EMAIL_EMPRUNTEUR,
    CD_POSTAL_EMPRUNTEUR,
    CD_TYPE_EMPRUNTEUR,
    CD_STATUT_EMPRUNTEUR,
    rn,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    rejected_reason
FROM rejected_candidates
