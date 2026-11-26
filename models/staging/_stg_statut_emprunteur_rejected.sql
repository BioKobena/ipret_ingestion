{{ config(materialized='incremental', unique_key='rejected_id') }}

with rejects as (
    select
        {{ dbt_utils.generate_surrogate_key(['cd_statut_emprunteur', 'lb_statut_emprunteur', 'rn']) }} as rejected_id,
        cd_statut_emprunteur, lb_statut_emprunteur,
        case
            when cd_statut_emprunteur is null then 'code manquant'
            when lb_statut_emprunteur is null then 'libellé manquant'
            when rn > 1       then 'doublon sur la clé'
        end as rejected_reason,
        convert_timezone('Europe/Paris', current_timestamp()) as rejected_at
    from {{ ref('_stg_statut_emprunteur_deduplicated') }}
    where rn > 1 or cd_statut_emprunteur is null or lb_statut_emprunteur is null
)
select * from rejects
{% if is_incremental() %}
where rejected_id not in (select rejected_id from {{ this }})
{% endif %}
