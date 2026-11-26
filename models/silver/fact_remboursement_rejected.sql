select
    id_remboursement,
    dt_remboursement,
    id_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_dim_calendar is null            then 'date absente du calendrier'
        when id_dim_mode_remboursement is null  then 'mode de remboursement absent du référentiel'
        when id_pret_valide is null             then 'prêt absent de fact_pret'
    end as rejected_reason
from {{ ref('fact_remboursement_joined') }}
where id_dim_calendar is null
   or id_dim_mode_remboursement is null
   or id_pret_valide is null
