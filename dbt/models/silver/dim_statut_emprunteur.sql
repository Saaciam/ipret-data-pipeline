select row_number()over(order by CD_STATUT_EMPRUNTEUR) as id_dim_statut_emprunteur,
    CD_STATUT_EMPRUNTEUR, LB_STATUT_EMPRUNTEUR,
from {{ref('stg_statut_emprunteur')}}