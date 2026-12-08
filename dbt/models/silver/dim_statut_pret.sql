select row_number()over(order by CD_STATUT_PRET) as id_dim_statut_pret,
    CD_STATUT_PRET, LB_STATUT_PRET,
from {{ref('stg_statut_pret')}}