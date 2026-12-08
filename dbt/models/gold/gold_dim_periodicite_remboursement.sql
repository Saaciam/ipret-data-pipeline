{{config(alias='dim_periodicite_remboursement')}}
 
select
    ID_DIM_PERIODICITE_REMBOURSEMENT,
    CD_PERIODICITE_REMBOURSEMENT,
    LB_PERIODICITE_REMBOURSEMENT
from {{ref('dim_periodicite_remboursement')}}