{{ config(materialized='incremental', unique_key='rejected_id') }}

with rejects as (
    select
        {{ dbt_utils.generate_surrogate_key(['cd_type_pret', 'lb_type_pret', 'rn']) }} as rejected_id,
        cd_type_pret, lb_type_pret,
        case
            when cd_type_pret is null then 'code manquant'
            when lb_type_pret is null then 'libellé manquant'
            when rn > 1       then 'doublon sur la clé'
        end as rejected_reason,
        convert_timezone('Europe/Paris', current_timestamp()) as rejected_at
    from {{ ref('_stg_type_pret_deduplicated') }}
    where rn > 1 or cd_type_pret is null or lb_type_pret is null
)
select * from rejects
{% if is_incremental() %}
where rejected_id not in (select rejected_id from {{ this }})
{% endif %}
