with clean as (
    select
        {{ nettoyer_code('cd_mode_remboursement') }}    as cd_mode_remboursement,
        {{ nettoyer_libelle('lb_mode_remboursement') }} as lb_mode_remboursement
    from {{ source('bronze', 'tb_mode_remboursement') }}
)
select *, row_number() over (partition by cd_mode_remboursement order by lb_mode_remboursement) as rn
from clean
