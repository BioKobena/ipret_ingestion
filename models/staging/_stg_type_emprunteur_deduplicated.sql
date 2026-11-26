with clean as (
    select
        {{ nettoyer_code('cd_type_emprunteur') }}    as cd_type_emprunteur,
        {{ nettoyer_libelle('lb_type_emprunteur') }} as lb_type_emprunteur
    from {{ source('bronze', 'tb_type_emprunteur') }}
)
select *, row_number() over (partition by cd_type_emprunteur order by lb_type_emprunteur) as rn
from clean
