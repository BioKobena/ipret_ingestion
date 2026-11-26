with clean as (
    select
        {{ nettoyer_code('cd_statut_pret') }}    as cd_statut_pret,
        {{ nettoyer_libelle('lb_statut_pret') }} as lb_statut_pret
    from {{ source('bronze', 'tb_statut_pret') }}
)
select *, row_number() over (partition by cd_statut_pret order by lb_statut_pret) as rn
from clean
