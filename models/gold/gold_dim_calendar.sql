{{ config(alias='dim_calendar') }}

-- On ne garde que la période réellement couverte par les faits (du 1er prêt au dernier remboursement).
with bornes as (
    select
        least(
            (select min(id_dim_calendar) from {{ ref('fact_pret') }}),
            (select min(id_dim_calendar) from {{ ref('fact_remboursement') }})
        ) as min_id,
        greatest(
            (select max(id_dim_calendar) from {{ ref('fact_pret') }}),
            (select max(id_dim_calendar) from {{ ref('fact_remboursement') }})
        ) as max_id
)
select c.*
from {{ ref('dim_calendar') }} c
inner join bornes b
    on c.id_dim_calendar between b.min_id and b.max_id
