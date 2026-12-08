select row_number()over(order by CD_TYPE_EMPRUNTEUR) as id_dim_type_emprunteur,
    CD_TYPE_EMPRUNTEUR, LB_TYPE_EMPRUNTEUR,
from {{ref('stg_type_emprunteur')}}