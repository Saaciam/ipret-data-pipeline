with remboursement_pret as(
select
    r.ID_REMBOURSEMENT,
    r.DT_REMBOURSEMENT,
    r.MT_REMBOURSE,
    r.MT_CAPITAL_PAYE,
    r.MT_INTERET_PAYE,
    r.CD_MODE_REMBOURSEMENT,
    r.ID_PRET,
    p.ID_EMPRUNTEUR,
    p.CD_TYPE_PRET,
    p.CD_STATUT_PRET,
    p.CD_PERIODICITE_REMBOURSEMENT
from {{ref('stg_remboursement')}} r
    left outer join {{ref('stg_pret')}} p
        on r.ID_PRET = p.ID_PRET
),
join_detail as(
select
    rp.*,
    ca.ID_DIM_CALENDAR,
    e.ID_DIM_EMPRUNTEUR,
    mr.ID_DIM_MODE_REMBOURSEMENT,
    tp.ID_DIM_TYPE_PRET,
    sp.ID_DIM_STATUT_PRET,
    pr.ID_DIM_PERIODICITE_REMBOURSEMENT
from remboursement_pret rp
    left outer join {{ref('dim_emprunteur')}} e
        on rp.ID_EMPRUNTEUR = e.ID_EMPRUNTEUR
            and (rp.DT_REMBOURSEMENT < e.VALID_TO or e.VALID_TO is null)
 
    left outer join {{ref('dim_calendar')}} ca
        on rp.DT_REMBOURSEMENT = ca.DT_CALENDAR
 
    left outer join {{ref('dim_mode_remboursement')}} mr
        on rp.CD_MODE_REMBOURSEMENT = mr.CD_MODE_REMBOURSEMENT
 
    left outer join {{ref('dim_type_pret')}} tp
        on rp.CD_TYPE_PRET = tp.CD_TYPE_PRET
 
    left outer join {{ref('dim_statut_pret')}} sp
        on rp.CD_STATUT_PRET = sp.CD_STATUT_PRET
 
    left outer join {{ref('dim_periodicite_remboursement')}} pr
        on rp.CD_PERIODICITE_REMBOURSEMENT = pr.CD_PERIODICITE_REMBOURSEMENT
 
    qualify row_number() over(
                partition by rp.ID_REMBOURSEMENT
                order by e.VALID_FROM desc
             ) = 1
)
select
    ID_REMBOURSEMENT,
    ID_PRET,
    DT_REMBOURSEMENT,
    ID_EMPRUNTEUR,
    CD_MODE_REMBOURSEMENT,
    CD_TYPE_PRET,
    CD_STATUT_PRET,
    CD_PERIODICITE_REMBOURSEMENT,
    convert_timezone('Europe/Paris', current_timestamp()) as REJECTED_AT,
    case
        when ID_EMPRUNTEUR is null then 'unmatched pret'
        when ID_DIM_EMPRUNTEUR is null then 'unmatched emprunteur'
        when ID_DIM_CALENDAR is null then 'unmatched calendar date'
        when ID_DIM_MODE_REMBOURSEMENT is null then 'unmatched mode_remboursement'
        when ID_DIM_TYPE_PRET is null then 'unmatched type_pret'
        when ID_DIM_STATUT_PRET is null then 'unmatched statut_pret'
        when ID_DIM_PERIODICITE_REMBOURSEMENT is null then 'unmatched periodicite_remboursement'
    end as REJECTED_REASON
from join_detail
    where ID_DIM_CALENDAR is null
        or ID_DIM_EMPRUNTEUR is null
        or ID_DIM_MODE_REMBOURSEMENT is null
        or ID_DIM_TYPE_PRET is null
        or ID_DIM_STATUT_PRET is null
        or ID_DIM_PERIODICITE_REMBOURSEMENT is null