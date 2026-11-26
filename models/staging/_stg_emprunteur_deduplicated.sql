with clean as (
    select
        try_to_number(trim(id_emprunteur))                    as id_emprunteur,
        {{ nettoyer_texte('lb_civilite_emprunteur') }}         as lb_civilite_emprunteur,
        {{ nettoyer_texte('lb_nom_emprunteur') }}              as lb_nom_emprunteur,
        {{ nettoyer_texte('lb_prenom_emprunteur') }}           as lb_prenom_emprunteur,
        {{ nettoyer_date('dt_naissance_emprunteur') }}         as dt_naissance_emprunteur,
        -- e-mail invalide -> NULL (on garde l'emprunteur)
        case
            when regexp_like(lower(trim(lb_email_emprunteur)), '[a-z0-9._%+-]+@[a-z0-9.-]+\\.[a-z]{2,}')
            then lower(trim(lb_email_emprunteur))
        end                                                    as lb_email_emprunteur,
        -- code postal : 5 chiffres, sinon NULL (N/A, -, NULL, vide)
        case
            when regexp_like(trim(cd_postal_emprunteur), '\\d{5}') then trim(cd_postal_emprunteur)
        end                                                    as cd_postal_emprunteur,
        {{ nettoyer_code('cd_type_emprunteur') }}              as cd_type_emprunteur,
        {{ nettoyer_code('cd_statut_emprunteur') }}            as cd_statut_emprunteur
    from {{ source('bronze', 'tb_emprunteur') }}
)
select *,
    row_number() over (
        partition by id_emprunteur
        order by iff(dt_naissance_emprunteur is null, 1, 0), lb_nom_emprunteur
    ) as rn
from clean
