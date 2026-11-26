select
    id_dim_calendar,
    id_dim_mode_remboursement,
    id_pret,
    id_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    1 as nb_remboursement
from {{ ref('fact_remboursement_joined') }}
where id_dim_calendar is not null
  and id_dim_mode_remboursement is not null
  and id_pret_valide is not null
