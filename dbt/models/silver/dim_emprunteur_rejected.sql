select
    se.ID_EMPRUNTEUR,
    se.LB_CIVILITE_EMPRUNTEUR,
    se.LB_NOM_EMPRUNTEUR,
    se.LB_PRENOM_EMPRUNTEUR,
    se.DT_NAISSANCE_EMPRUNTEUR,
    se.LB_EMAIL_EMPRUNTEUR,
    se.CD_POSTAL_EMPRUNTEUR,
    se.CD_TYPE_EMPRUNTEUR,
    se.CD_STATUT_EMPRUNTEUR,
    convert_timezone('Europe/Paris', current_timestamp()) as REJECTED_AT,
    case
        when co.cd_postal is null then 'unmatched postal code'
        when te.CD_TYPE_EMPRUNTEUR is null then 'missing type_emprunteur'
        when st.CD_STATUT_EMPRUNTEUR is null then 'missing statut_emprunteur'
    end as REJECTED_REASON
 
from {{ref('snap_emprunteur')}} se
    left outer join {{ref('dim_postal_code')}} co
        on LPAD(TRIM(TO_VARCHAR(se.CD_POSTAL_EMPRUNTEUR)), 5, '0') = co.cd_postal
    left outer join {{ref('dim_type_emprunteur')}} te
        on se.CD_TYPE_EMPRUNTEUR = te.CD_TYPE_EMPRUNTEUR
    left outer join {{ref('dim_statut_emprunteur')}} st
        on se.CD_STATUT_EMPRUNTEUR = st.CD_STATUT_EMPRUNTEUR
where co.cd_postal is null
    or te.CD_TYPE_EMPRUNTEUR is null
    or st.CD_STATUT_EMPRUNTEUR is null
