-- Table de faits des prêts : 1 ligne par prêt, uniquement si toutes les dimensions existent.
select
    id_dim_calendar,
    id_dim_emprunteur,
    id_dim_type_pret,
    id_dim_statut_pret,
    id_dim_periodicite_remboursement,
    id_pret,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    1 as nb_pret
from {{ ref('fact_pret_joined') }}
where id_dim_calendar is not null
  and id_dim_emprunteur is not null
  and id_dim_type_pret is not null
  and id_dim_statut_pret is not null
  and id_dim_periodicite_remboursement is not null
