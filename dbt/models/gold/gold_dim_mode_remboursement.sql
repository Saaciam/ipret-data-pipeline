{{config(alias='dim_mode_remboursement')}}
 
select
    ID_DIM_MODE_REMBOURSEMENT,
    CD_MODE_REMBOURSEMENT,
    LB_MODE_REMBOURSEMENT
from {{ref('dim_mode_remboursement')}}