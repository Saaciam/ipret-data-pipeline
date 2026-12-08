SELECT
    CD_TYPE_PRET,
    LB_TYPE_PRET
FROM {{ ref('_stg_type_pret_deduplicated') }}
WHERE rn = 1
  AND CD_TYPE_PRET IS NOT NULL
  AND LB_TYPE_PRET IS NOT NULL
