with clean as (
    select
        try_to_number(trim(id_remboursement))             as id_remboursement,
        {{ nettoyer_date('dt_remboursement') }}           as dt_remboursement,
        {{ nettoyer_nombre('mt_rembourse', 18, 2) }}      as mt_rembourse,
        {{ nettoyer_nombre('mt_capital_paye', 18, 2) }}   as mt_capital_paye,
        {{ nettoyer_nombre('mt_interet_paye', 18, 2) }}   as mt_interet_paye,
        {{ nettoyer_code('cd_mode_remboursement') }}      as cd_mode_remboursement,
        try_to_number(trim(id_pret))                      as id_pret
    from {{ source('bronze', 'tb_remboursement') }}
)
select *,
    row_number() over (
        partition by id_remboursement
        order by iff(dt_remboursement is null or mt_rembourse is null or mt_rembourse <= 0, 1, 0), dt_remboursement, mt_rembourse
    ) as rn
from clean
