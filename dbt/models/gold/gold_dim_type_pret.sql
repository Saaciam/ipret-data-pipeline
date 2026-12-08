{{config(alias='dim_type_pret')}}
 
select
    ID_DIM_TYPE_PRET,
    CD_TYPE_PRET,
    LB_TYPE_PRET
from {{ref('dim_type_pret')}}