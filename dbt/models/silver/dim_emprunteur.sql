-- SCD2 : toutes les versions du snapshot sont conservees.
-- Cle substitutive deterministe depuis DBT_SCD_ID (stable au rechargement).
-- Toute information de reference manquante est attribuee a une dimension -1.
with versions as (
    select
        hash('EMPRUNTEUR_SCD|' || to_varchar(se.DBT_SCD_ID)) as ID_DIM_EMPRUNTEUR,
        se.DBT_VALID_FROM as VALID_FROM,
        se.DBT_VALID_TO as VALID_TO,
        iff(se.DBT_VALID_TO is null, 1, 0) as IS_CURRENT_VERSION,
        se.ID_EMPRUNTEUR,
        se.LB_CIVILITE_EMPRUNTEUR,
        se.LB_NOM_EMPRUNTEUR,
        se.LB_PRENOM_EMPRUNTEUR,
        se.DT_NAISSANCE_EMPRUNTEUR,
        se.LB_EMAIL_EMPRUNTEUR,
        se.CD_POSTAL_EMPRUNTEUR,
        coalesce(co.ID_DIM_POSTAL_CODE, -1) as ID_DIM_POSTAL_CODE,
        coalesce(te.ID_DIM_TYPE_EMPRUNTEUR, -1) as ID_DIM_TYPE_EMPRUNTEUR,
        coalesce(st.ID_DIM_STATUT_EMPRUNTEUR, -1) as ID_DIM_STATUT_EMPRUNTEUR
    from {{ ref('snap_emprunteur') }} se
    left join {{ ref('dim_postal_code') }} co
      on lpad(trim(to_varchar(se.CD_POSTAL_EMPRUNTEUR)), 5, '0') = co.CD_POSTAL
    left join {{ ref('dim_type_emprunteur') }} te
      on trim(to_varchar(se.CD_TYPE_EMPRUNTEUR)) = te.CD_TYPE_EMPRUNTEUR
    left join {{ ref('dim_statut_emprunteur') }} st
      on trim(to_varchar(se.CD_STATUT_EMPRUNTEUR)) = st.CD_STATUT_EMPRUNTEUR
)
select * from versions
union all
select -1 as ID_DIM_EMPRUNTEUR,
       to_timestamp_ntz('1900-01-01') as VALID_FROM,
       cast(null as timestamp_ntz) as VALID_TO,
       1 as IS_CURRENT_VERSION,
       '__UNKNOWN__' as ID_EMPRUNTEUR,
       'Inconnu' as LB_CIVILITE_EMPRUNTEUR,
       'Inconnu' as LB_NOM_EMPRUNTEUR,
       'Inconnu' as LB_PRENOM_EMPRUNTEUR,
       cast(null as date) as DT_NAISSANCE_EMPRUNTEUR,
       cast(null as varchar) as LB_EMAIL_EMPRUNTEUR,
       cast(null as varchar) as CD_POSTAL_EMPRUNTEUR,
       -1 as ID_DIM_POSTAL_CODE,
       -1 as ID_DIM_TYPE_EMPRUNTEUR,
       -1 as ID_DIM_STATUT_EMPRUNTEUR
