-- Grain : 1 pret par ID_PRET, aucun rejet pour un manque dimensionnel.
-- SCD2 : validite de la version si connue; sinon version courante (historique
-- non reconstructible avant la premiere capture du snapshot dbt).
with resolved as (
    select
        p.ID_PRET, p.DT_PRET, p.MT_PRET, p.NB_DUREE_REMBOURSEMENT,
        p.TX_INTERET_PRET, p.ID_EMPRUNTEUR,
        p.CD_TYPE_PRET, p.CD_STATUT_PRET, p.CD_PERIODICITE_REMBOURSEMENT,
        coalesce(ca.ID_DIM_CALENDAR, -1) as ID_DIM_CALENDAR,
        coalesce(e.ID_DIM_EMPRUNTEUR, -1) as ID_DIM_EMPRUNTEUR,
        coalesce(tp.ID_DIM_TYPE_PRET, -1) as ID_DIM_TYPE_PRET,
        coalesce(sp.ID_DIM_STATUT_PRET, -1) as ID_DIM_STATUT_PRET,
        coalesce(pr.ID_DIM_PERIODICITE_REMBOURSEMENT, -1) as ID_DIM_PERIODICITE_REMBOURSEMENT
    from {{ ref('stg_pret') }} p
    left join {{ ref('dim_calendar') }} ca on p.DT_PRET = ca.DT_CALENDAR
    left join {{ ref('dim_type_pret') }} tp on p.CD_TYPE_PRET = tp.CD_TYPE_PRET
    left join {{ ref('dim_statut_pret') }} sp on p.CD_STATUT_PRET = sp.CD_STATUT_PRET
    left join {{ ref('dim_periodicite_remboursement') }} pr
      on p.CD_PERIODICITE_REMBOURSEMENT = pr.CD_PERIODICITE_REMBOURSEMENT
    left join {{ ref('dim_emprunteur') }} e
      on p.ID_EMPRUNTEUR = e.ID_EMPRUNTEUR
     and e.ID_DIM_EMPRUNTEUR <> -1
    qualify row_number() over (
        partition by p.ID_PRET
        order by
          case
            when p.DT_PRET >= to_date(e.VALID_FROM)
             and (p.DT_PRET < to_date(e.VALID_TO) or e.VALID_TO is null) then 0
            when e.IS_CURRENT_VERSION = 1 then 1
            else 2
          end,
          e.VALID_FROM desc nulls last, e.ID_DIM_EMPRUNTEUR desc nulls last
    ) = 1
)
select ID_PRET, DT_PRET, ID_EMPRUNTEUR,
       CD_TYPE_PRET, CD_STATUT_PRET, CD_PERIODICITE_REMBOURSEMENT,
       ID_DIM_CALENDAR, ID_DIM_EMPRUNTEUR, ID_DIM_TYPE_PRET,
       ID_DIM_STATUT_PRET, ID_DIM_PERIODICITE_REMBOURSEMENT,
       MT_PRET, NB_DUREE_REMBOURSEMENT, TX_INTERET_PRET,
       1 as NB_PRET
from resolved
