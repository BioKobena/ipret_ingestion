{{ config(materialized='incremental', unique_key='rejected_id') }}

with rejects as (
    select
        {{ dbt_utils.generate_surrogate_key(['id_remboursement', 'dt_remboursement', 'mt_rembourse', 'rn']) }} as rejected_id,
        id_remboursement, dt_remboursement, mt_rembourse, id_pret,
        case
            when id_remboursement is null                  then 'id_remboursement manquant ou invalide'
            when dt_remboursement is null                  then 'date de remboursement invalide'
            when mt_rembourse is null or mt_rembourse <= 0 then 'montant remboursé invalide'
            when mt_capital_paye is null                   then 'capital payé invalide'
            when mt_interet_paye is null                   then 'intérêt payé invalide'
            when cd_mode_remboursement is null             then 'mode de remboursement manquant'
            when id_pret is null                           then 'id_pret manquant'
            when rn > 1                                    then 'doublon sur la clé'
        end as rejected_reason,
        convert_timezone('Europe/Paris', current_timestamp()) as rejected_at
    from {{ ref('_stg_remboursement_deduplicated') }}
    where rn > 1 or id_remboursement is null or dt_remboursement is null
       or mt_rembourse is null or mt_rembourse <= 0
       or mt_capital_paye is null or mt_interet_paye is null
       or cd_mode_remboursement is null or id_pret is null
)
select * from rejects
{% if is_incremental() %}
where rejected_id not in (select rejected_id from {{ this }})
{% endif %}
