-- Grain : 1 remboursement par ID_REMBOURSEMENT.
-- Le remboursement reste present meme si le pret / emprunteur n'a pas encore ete recu.
with base as (
    select r.ID_REMBOURSEMENT, r.DT_REMBOURSEMENT, r.MT_REMBOURSE,
           r.MT_CAPITAL_PAYE, r.MT_INTERET_PAYE,
           r.CD_MODE_REMBOURSEMENT, r.ID_PRET,
           p.ID_EMPRUNTEUR, p.CD_TYPE_PRET, p.CD_STATUT_PRET,
           p.CD_PERIODICITE_REMBOURSEMENT
    from {{ ref('stg_remboursement') }} r
    left join {{ ref('stg_pret') }} p on r.ID_PRET = p.ID_PRET
), resolved as (
    select b.*,
           coalesce(ca.ID_DIM_CALENDAR, -1) as ID_DIM_CALENDAR,
           coalesce(e.ID_DIM_EMPRUNTEUR, -1) as ID_DIM_EMPRUNTEUR,
           coalesce(mr.ID_DIM_MODE_REMBOURSEMENT, -1) as ID_DIM_MODE_REMBOURSEMENT,
           coalesce(tp.ID_DIM_TYPE_PRET, -1) as ID_DIM_TYPE_PRET,
           coalesce(sp.ID_DIM_STATUT_PRET, -1) as ID_DIM_STATUT_PRET,
           coalesce(pr.ID_DIM_PERIODICITE_REMBOURSEMENT, -1) as ID_DIM_PERIODICITE_REMBOURSEMENT
    from base b
    left join {{ ref('dim_calendar') }} ca on b.DT_REMBOURSEMENT = ca.DT_CALENDAR
    left join {{ ref('dim_mode_remboursement') }} mr
      on b.CD_MODE_REMBOURSEMENT = mr.CD_MODE_REMBOURSEMENT
    left join {{ ref('dim_type_pret') }} tp on b.CD_TYPE_PRET = tp.CD_TYPE_PRET
    left join {{ ref('dim_statut_pret') }} sp on b.CD_STATUT_PRET = sp.CD_STATUT_PRET
    left join {{ ref('dim_periodicite_remboursement') }} pr
      on b.CD_PERIODICITE_REMBOURSEMENT = pr.CD_PERIODICITE_REMBOURSEMENT
    left join {{ ref('dim_emprunteur') }} e
      on b.ID_EMPRUNTEUR = e.ID_EMPRUNTEUR
     and e.ID_DIM_EMPRUNTEUR <> -1
    qualify row_number() over (
        partition by b.ID_REMBOURSEMENT
        order by
          case
            when b.DT_REMBOURSEMENT >= to_date(e.VALID_FROM)
             and (b.DT_REMBOURSEMENT < to_date(e.VALID_TO) or e.VALID_TO is null) then 0
            when e.IS_CURRENT_VERSION = 1 then 1
            else 2
          end,
          e.VALID_FROM desc nulls last, e.ID_DIM_EMPRUNTEUR desc nulls last
    ) = 1
)
select ID_REMBOURSEMENT, ID_PRET, DT_REMBOURSEMENT, ID_EMPRUNTEUR,
       CD_MODE_REMBOURSEMENT, CD_TYPE_PRET, CD_STATUT_PRET, CD_PERIODICITE_REMBOURSEMENT,
       ID_DIM_CALENDAR, ID_DIM_EMPRUNTEUR, ID_DIM_MODE_REMBOURSEMENT,
       ID_DIM_TYPE_PRET, ID_DIM_STATUT_PRET, ID_DIM_PERIODICITE_REMBOURSEMENT,
       MT_REMBOURSE, MT_CAPITAL_PAYE, MT_INTERET_PAYE,
       1 as NB_REMBOURSEMENT
from resolved
