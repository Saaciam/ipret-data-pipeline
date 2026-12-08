-- Zone Gold - Fait PRET
-- Grain : une ligne par pret (ID_PRET).
-- Les cles ID_DIM_* referencent directement les dimensions Gold correspondantes.
-- Pas de relation entre dimensions dans le modele en etoile.

{{ config(alias='fact_pret') }}

select
    ID_PRET,
    ID_DIM_CALENDAR,
    ID_DIM_EMPRUNTEUR,
    ID_DIM_TYPE_PRET,
    ID_DIM_STATUT_PRET,
    ID_DIM_PERIODICITE_REMBOURSEMENT,
    MT_PRET,
    NB_DUREE_REMBOURSEMENT,
    TX_INTERET_PRET,
    NB_PRET
from {{ ref('fact_pret') }}
