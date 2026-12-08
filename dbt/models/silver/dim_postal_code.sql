-- Un code postal peut couvrir plusieurs communes, parfois plusieurs departements.
-- Pas de selection arbitraire d'un departement en cas d'ambiguite : on utilise -1.
with normalized as (
 select lpad(trim(to_varchar(zg.code_postal)), 5, '0') as CD_POSTAL,
        nullif(trim(zg.postal_commune_name), '') as POSTAL_COMMUNE_NAME,
        coalesce(d.ID_DIM_DEPARTMENT, -1) as ID_DIM_DEPARTMENT
 from {{ ref('stg_FILE_ZONE_GEOGRAPHIQUE') }} zg
 left join {{ ref('dim_department') }} d
   on trim(to_varchar(zg.code_department)) = d.CD_DEPARTMENT
 where regexp_like(trim(to_varchar(zg.code_postal)), '^[0-9]{1,5}$')
), unique_postal as (
 select CD_POSTAL,
        case when count(distinct POSTAL_COMMUNE_NAME) = 1
             then max(POSTAL_COMMUNE_NAME) else 'Plusieurs communes' end as POSTAL_COMMUNE_NAME,
        case when count(distinct ID_DIM_DEPARTMENT) = 1
             then min(ID_DIM_DEPARTMENT) else -1 end as ID_DIM_DEPARTMENT
 from normalized group by CD_POSTAL
)
select row_number() over (order by CD_POSTAL) as ID_DIM_POSTAL_CODE,
       CD_POSTAL, POSTAL_COMMUNE_NAME, ID_DIM_DEPARTMENT
from unique_postal
union all
select -1, '__UNKNOWN__', 'Inconnue', -1
