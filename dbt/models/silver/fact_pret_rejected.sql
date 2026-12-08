-- Prêts exclus de fact_pret en raison d'une dimension non retrouvée.
-- La CTE et la sélection SCD Type 2 sont identiques à fact_pret.sql.
with join_detail as (
    select
        p.ID_PRET,
        p.DT_PRET,
        p.MT_PRET,
        p.NB_DUREE_REMBOURSEMENT,
        p.TX_INTERET_PRET,
        p.ID_EMPRUNTEUR,
        p.CD_TYPE_PRET,
        p.CD_STATUT_PRET,
        p.CD_PERIODICITE_REMBOURSEMENT,
        ca.ID_DIM_CALENDAR,
        e.ID_DIM_EMPRUNTEUR,
        tp.ID_DIM_TYPE_PRET,
        sp.ID_DIM_STATUT_PRET,
        pr.ID_DIM_PERIODICITE_REMBOURSEMENT
    from {{ ref('stg_pret') }} p
        left outer join {{ ref('dim_emprunteur') }} e
            on p.ID_EMPRUNTEUR = e.ID_EMPRUNTEUR
                and (p.DT_PRET < e.VALID_TO or e.VALID_TO is null)

        left outer join {{ ref('dim_calendar') }} ca
            on p.DT_PRET = ca.DT_CALENDAR

        left outer join {{ ref('dim_type_pret') }} tp
            on p.CD_TYPE_PRET = tp.CD_TYPE_PRET

        left outer join {{ ref('dim_statut_pret') }} sp
            on p.CD_STATUT_PRET = sp.CD_STATUT_PRET

        left outer join {{ ref('dim_periodicite_remboursement') }} pr
            on p.CD_PERIODICITE_REMBOURSEMENT = pr.CD_PERIODICITE_REMBOURSEMENT

    qualify row_number() over (
        partition by p.ID_PRET
        order by e.VALID_FROM desc, e.ID_DIM_EMPRUNTEUR desc
    ) = 1
)
select
    ID_PRET,
    DT_PRET,
    ID_EMPRUNTEUR,
    CD_TYPE_PRET,
    CD_STATUT_PRET,
    CD_PERIODICITE_REMBOURSEMENT,
    MT_PRET,
    NB_DUREE_REMBOURSEMENT,
    TX_INTERET_PRET,
    convert_timezone('Europe/Paris', current_timestamp()) as REJECTED_AT,
    case
        when ID_DIM_EMPRUNTEUR is null then 'unmatched emprunteur'
        when ID_DIM_CALENDAR is null then 'unmatched calendar date'
        when ID_DIM_TYPE_PRET is null then 'unmatched type_pret'
        when ID_DIM_STATUT_PRET is null then 'unmatched statut_pret'
        when ID_DIM_PERIODICITE_REMBOURSEMENT is null then 'unmatched periodicite_remboursement'
    end as REJECTED_REASON
from join_detail
where ID_DIM_CALENDAR is null
    or ID_DIM_EMPRUNTEUR is null
    or ID_DIM_TYPE_PRET is null
    or ID_DIM_STATUT_PRET is null
    or ID_DIM_PERIODICITE_REMBOURSEMENT is null
