{{ config(materialized='ephemeral') }}

-- Jointure de chaque prêt propre avec toutes les dimensions (left join : on garde tout,
-- les clés NULL serviront à repérer les rejets). Modèle "ephemeral" = simple CTE, aucune table créée.
select
    p.id_pret,
    p.dt_pret,
    p.id_emprunteur,
    p.mt_pret,
    p.nb_duree_remboursement,
    p.tx_interet_pret,
    c.id_dim_calendar,
    e.id_dim_emprunteur,
    tp.id_dim_type_pret,
    sp.id_dim_statut_pret,
    pr.id_dim_periodicite_remboursement
from {{ ref('_stg_pret') }} p
left join {{ ref('dim_calendar') }} c on p.dt_pret = c.dt_calendar
-- version de l'emprunteur : la plus ancienne dont la période de validité n'est pas terminée
-- avant la date du prêt (valid_from volontairement ignoré : le 1er snapshot date d'aujourd'hui)
left join {{ ref('dim_emprunteur') }} e
    on p.id_emprunteur = e.id_emprunteur
   and (p.dt_pret < e.valid_to or e.valid_to is null)
left join {{ ref('dim_type_pret') }} tp on p.cd_type_pret = tp.cd_type_pret
left join {{ ref('dim_statut_pret') }} sp on p.cd_statut_pret = sp.cd_statut_pret
left join {{ ref('dim_periodicite_remboursement') }} pr
    on p.cd_periodicite_remboursement = pr.cd_periodicite_remboursement
qualify row_number() over (partition by p.id_pret order by e.valid_from) = 1
