with clean as (
    select
        {{ nettoyer_code('cd_periodicite_remboursement') }}    as cd_periodicite_remboursement,
        {{ nettoyer_libelle('lb_periodicite_remboursement') }} as lb_periodicite_remboursement
    from {{ source('bronze', 'tb_periodicite_remboursement') }}
)
select *, row_number() over (partition by cd_periodicite_remboursement order by lb_periodicite_remboursement) as rn
from clean
