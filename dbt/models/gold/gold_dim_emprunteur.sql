-- Dimension Gold DE NORMALISEE : les informations geographiques / statut / type
-- sont des ATTRIBUTS et aucune dimension Gold n'en reference une autre.
{{ config(alias='dim_emprunteur') }}
with geographic_area as (
    select pc.ID_DIM_POSTAL_CODE, pc.CD_POSTAL, pc.POSTAL_COMMUNE_NAME,
           d.CD_DEPARTMENT, d.DEPARTMENT_NAME,
           r.CD_REGION, r.REGION_NAME,
           c.CD_COUNTRY, c.LIB_COUNTRY
    from {{ ref('dim_postal_code') }} pc
    left join {{ ref('dim_department') }} d on pc.ID_DIM_DEPARTMENT = d.ID_DIM_DEPARTMENT
    left join {{ ref('dim_region') }} r on d.ID_DIM_REGION = r.ID_DIM_REGION
    left join {{ ref('dim_country') }} c on r.ID_DIM_COUNTRY = c.ID_DIM_COUNTRY
)
select e.ID_DIM_EMPRUNTEUR, e.VALID_FROM, e.VALID_TO, e.IS_CURRENT_VERSION,
       e.ID_EMPRUNTEUR, e.LB_CIVILITE_EMPRUNTEUR,
       coalesce(e.LB_NOM_EMPRUNTEUR, 'Inconnu') as LB_NOM_EMPRUNTEUR,
       coalesce(e.LB_PRENOM_EMPRUNTEUR, 'Inconnu') as LB_PRENOM_EMPRUNTEUR,
       e.DT_NAISSANCE_EMPRUNTEUR, e.LB_EMAIL_EMPRUNTEUR,
       e.CD_POSTAL_EMPRUNTEUR as CD_POSTAL_SOURCE,
       iff(e.ID_DIM_POSTAL_CODE = -1, 1, 0) as IS_GEO_UNKNOWN,
       coalesce(te.LB_TYPE_EMPRUNTEUR, 'Inconnu') as LB_TYPE_EMPRUNTEUR,
       coalesce(st.LB_STATUT_EMPRUNTEUR, 'Inconnu') as LB_STATUT_EMPRUNTEUR,
       coalesce(ga.CD_POSTAL, '__UNKNOWN__') as CD_POSTAL,
       coalesce(ga.POSTAL_COMMUNE_NAME, 'Inconnue') as POSTAL_COMMUNE_NAME,
       coalesce(ga.CD_DEPARTMENT, '__UNKNOWN__') as CD_DEPARTMENT,
       coalesce(ga.DEPARTMENT_NAME, 'Inconnu') as DEPARTMENT_NAME,
       coalesce(ga.CD_REGION, '__UNKNOWN__') as CD_REGION,
       coalesce(ga.REGION_NAME, 'Inconnue') as REGION_NAME,
       coalesce(ga.CD_COUNTRY, '__UNKNOWN__') as CD_COUNTRY,
       coalesce(ga.LIB_COUNTRY, 'Inconnu') as LIB_COUNTRY
from {{ ref('dim_emprunteur') }} e
left join {{ ref('dim_type_emprunteur') }} te on e.ID_DIM_TYPE_EMPRUNTEUR = te.ID_DIM_TYPE_EMPRUNTEUR
left join {{ ref('dim_statut_emprunteur') }} st on e.ID_DIM_STATUT_EMPRUNTEUR = st.ID_DIM_STATUT_EMPRUNTEUR
left join geographic_area ga on e.ID_DIM_POSTAL_CODE = ga.ID_DIM_POSTAL_CODE
