-- Zone Gold - Dimension CALENDAR partagee par les deux faits.
-- Une dimension ne depend pas d'une autre dimension, ni des faits Gold.
-- On conserve toutes les dates Silver pour couvrir PRET et REMBOURSEMENT.

{{ config(alias='dim_calendar') }}

select
    ID_DIM_CALENDAR,
    DT_CALENDAR,
    NB_JOUR,
    LB_JOUR,
    NB_MOIS,
    LB_MOIS,
    LB_MOIS_COURT,
    NB_TRIMESTRE,
    LB_TRIMESTRE,
    NB_SEMESTRE,
    LB_SEMESTRE,
    NB_ANNEE
from {{ ref('dim_calendar') }}
