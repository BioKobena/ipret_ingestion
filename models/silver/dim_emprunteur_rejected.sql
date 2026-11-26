-- Emprunteurs dont le type ou le statut n'existe pas dans les référentiels.
select
    s.id_emprunteur,
    s.cd_type_emprunteur,
    s.cd_statut_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when t.id_dim_type_emprunteur is null   then 'type emprunteur inconnu dans le référentiel'
        when st.id_dim_statut_emprunteur is null then 'statut emprunteur inconnu dans le référentiel'
    end as rejected_reason
from {{ ref('snap_emprunteur') }} s
left join {{ ref('dim_type_emprunteur') }} t    on s.cd_type_emprunteur = t.cd_type_emprunteur
left join {{ ref('dim_statut_emprunteur') }} st on s.cd_statut_emprunteur = st.cd_statut_emprunteur
where t.id_dim_type_emprunteur is null
   or st.id_dim_statut_emprunteur is null
