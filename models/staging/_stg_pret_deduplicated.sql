with clean as (
    select
        try_to_number(trim(id_pret))                          as id_pret,
        {{ nettoyer_date('dt_pret') }}                        as dt_pret,
        {{ nettoyer_nombre('mt_pret', 18, 2) }}               as mt_pret,
        try_to_number(trim(nb_duree_remboursement))           as nb_duree_remboursement,
        {{ nettoyer_nombre('tx_interet_pret', 8, 2) }}        as tx_interet_pret,
        {{ nettoyer_code('cd_type_pret') }}                   as cd_type_pret,
        try_to_number(trim(id_emprunteur))                    as id_emprunteur,
        {{ nettoyer_code('cd_statut_pret') }}                 as cd_statut_pret,
        {{ nettoyer_code('cd_periodicite_remboursement') }}   as cd_periodicite_remboursement
    from {{ source('bronze', 'tb_pret') }}
)
select *,
    row_number() over (
        partition by id_pret
        order by iff(dt_pret is null or mt_pret is null or mt_pret <= 0, 1, 0), dt_pret, mt_pret
    ) as rn
from clean
