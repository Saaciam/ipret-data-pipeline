{{config(alias='dim_statut_pret')}}
 
select
    ID_DIM_STATUT_PRET,
    CD_STATUT_PRET,
    LB_STATUT_PRET
from {{ref('dim_statut_pret')}}