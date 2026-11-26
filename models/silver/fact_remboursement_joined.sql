{{ config(materialized='ephemeral') }}

select
    r.id_remboursement,
    r.dt_remboursement,
    r.id_pret,
    r.mt_rembourse,
    r.mt_capital_paye,
    r.mt_interet_paye,
    c.id_dim_calendar,
    m.id_dim_mode_remboursement,
    fp.id_pret as id_pret_valide
from {{ ref('_stg_remboursement') }} r
left join {{ ref('dim_calendar') }} c on r.dt_remboursement = c.dt_calendar
left join {{ ref('dim_mode_remboursement') }} m on r.cd_mode_remboursement = m.cd_mode_remboursement
left join {{ ref('fact_pret') }} fp on r.id_pret = fp.id_pret
