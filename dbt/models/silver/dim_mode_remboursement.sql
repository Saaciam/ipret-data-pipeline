select row_number()over(order by CD_MODE_REMBOURSEMENT) as id_dim_mode_remboursement,
    CD_MODE_REMBOURSEMENT, LB_MODE_REMBOURSEMENT,
from {{ref('stg_mode_remboursement')}}