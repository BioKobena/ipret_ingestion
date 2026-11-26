{{ config(materialized='incremental', unique_key='rejected_id') }}

with rejects as (
    select
        {{ dbt_utils.generate_surrogate_key(['id_emprunteur', 'lb_nom_emprunteur', 'dt_naissance_emprunteur', 'rn']) }} as rejected_id,
        id_emprunteur, lb_nom_emprunteur, dt_naissance_emprunteur, cd_type_emprunteur, cd_statut_emprunteur,
        case
            when id_emprunteur is null           then 'id_emprunteur manquant ou invalide'
            when dt_naissance_emprunteur is null then 'date de naissance invalide'
            when cd_type_emprunteur is null      then 'type emprunteur manquant'
            when cd_statut_emprunteur is null    then 'statut emprunteur manquant'
            when rn > 1                          then 'doublon sur la clé'
        end as rejected_reason,
        convert_timezone('Europe/Paris', current_timestamp()) as rejected_at
    from {{ ref('_stg_emprunteur_deduplicated') }}
    where rn > 1 or id_emprunteur is null or dt_naissance_emprunteur is null
       or cd_type_emprunteur is null or cd_statut_emprunteur is null
)
select * from rejects
{% if is_incremental() %}
where rejected_id not in (select rejected_id from {{ this }})
{% endif %}
