select
    id_pret,
    dt_pret,
    id_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_dim_calendar is null                      then 'date absente du calendrier'
        when id_dim_emprunteur is null                    then 'emprunteur absent de dim_emprunteur'
        when id_dim_type_pret is null                     then 'type de prêt absent du référentiel'
        when id_dim_statut_pret is null                   then 'statut de prêt absent du référentiel'
        when id_dim_periodicite_remboursement is null     then 'périodicité absente du référentiel'
    end as rejected_reason
from {{ ref('fact_pret_joined') }}
where id_dim_calendar is null
   or id_dim_emprunteur is null
   or id_dim_type_pret is null
   or id_dim_statut_pret is null
   or id_dim_periodicite_remboursement is null
