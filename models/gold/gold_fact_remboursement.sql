{{ config(alias='fact_remboursement') }}

select
    id_dim_calendar,
    id_dim_mode_remboursement,
    id_pret,
    id_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    nb_remboursement
from {{ ref('fact_remboursement') }}
