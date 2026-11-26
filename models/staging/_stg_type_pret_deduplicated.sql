with clean as (
    select
        {{ nettoyer_code('cd_type_pret') }}    as cd_type_pret,
        {{ nettoyer_libelle('lb_type_pret') }} as lb_type_pret
    from {{ source('bronze', 'tb_type_pret') }}
)
select *, row_number() over (partition by cd_type_pret order by lb_type_pret) as rn
from clean
