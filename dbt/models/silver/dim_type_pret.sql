select row_number()over(order by CD_TYPE_PRET) as id_dim_type_pret,
    CD_TYPE_PRET, LB_TYPE_PRET,
from {{ref('stg_type_pret')}}