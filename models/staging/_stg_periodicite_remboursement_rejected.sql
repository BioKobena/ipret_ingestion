{{ config(materialized='incremental', unique_key='rejected_id') }}

with rejects as (
    select
        {{ dbt_utils.generate_surrogate_key(['cd_periodicite_remboursement', 'lb_periodicite_remboursement', 'rn']) }} as rejected_id,
        cd_periodicite_remboursement, lb_periodicite_remboursement,
        case
            when cd_periodicite_remboursement is null then 'code manquant'
            when lb_periodicite_remboursement is null then 'libellé manquant'
            when rn > 1       then 'doublon sur la clé'
        end as rejected_reason,
        convert_timezone('Europe/Paris', current_timestamp()) as rejected_at
    from {{ ref('_stg_periodicite_remboursement_deduplicated') }}
    where rn > 1 or cd_periodicite_remboursement is null or lb_periodicite_remboursement is null
)
select * from rejects
{% if is_incremental() %}
where rejected_id not in (select rejected_id from {{ this }})
{% endif %}
