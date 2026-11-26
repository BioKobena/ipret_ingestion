{{ config(materialized='incremental', unique_key='rejected_id') }}

with rejects as (
    select
        {{ dbt_utils.generate_surrogate_key(['id_pret', 'dt_pret', 'mt_pret', 'rn']) }} as rejected_id,
        id_pret, dt_pret, mt_pret, id_emprunteur,
        case
            when id_pret is null                         then 'id_pret manquant ou invalide'
            when dt_pret is null                         then 'date de prêt invalide'
            when mt_pret is null or mt_pret <= 0         then 'montant du prêt invalide'
            when nb_duree_remboursement is null
              or nb_duree_remboursement <= 0             then 'durée invalide'
            when tx_interet_pret is null
              or tx_interet_pret < 0                     then 'taux d''intérêt invalide'
            when cd_type_pret is null                    then 'type de prêt manquant'
            when id_emprunteur is null                   then 'id_emprunteur manquant'
            when cd_statut_pret is null                  then 'statut de prêt manquant'
            when cd_periodicite_remboursement is null    then 'périodicité manquante'
            when rn > 1                                  then 'doublon sur la clé'
        end as rejected_reason,
        convert_timezone('Europe/Paris', current_timestamp()) as rejected_at
    from {{ ref('_stg_pret_deduplicated') }}
    where rn > 1 or id_pret is null or dt_pret is null
       or mt_pret is null or mt_pret <= 0
       or nb_duree_remboursement is null or nb_duree_remboursement <= 0
       or tx_interet_pret is null or tx_interet_pret < 0
       or cd_type_pret is null or id_emprunteur is null
       or cd_statut_pret is null or cd_periodicite_remboursement is null
)
select * from rejects
{% if is_incremental() %}
where rejected_id not in (select rejected_id from {{ this }})
{% endif %}
