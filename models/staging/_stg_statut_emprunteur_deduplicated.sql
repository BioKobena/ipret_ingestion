with clean as (
    select
        {{ nettoyer_code('cd_statut_emprunteur') }}    as cd_statut_emprunteur,
        {{ nettoyer_libelle('lb_statut_emprunteur') }} as lb_statut_emprunteur
    from {{ source('bronze', 'tb_statut_emprunteur') }}
)
select *, row_number() over (partition by cd_statut_emprunteur order by lb_statut_emprunteur) as rn
from clean
