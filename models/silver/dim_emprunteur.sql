-- Dimension emprunteur historisée (SCD2) : 1 ligne par version d'un emprunteur.
-- Source : le snapshot snap_emprunteur. On ne garde que les lignes dont les clés
-- étrangères existent (type + statut) ; les autres vont dans dim_emprunteur_rejected.
select
    row_number() over (order by s.id_emprunteur, s.dbt_valid_from) as id_dim_emprunteur,
    s.dbt_scd_id,
    s.id_emprunteur,
    s.lb_civilite_emprunteur,
    g.lb_genre,
    s.lb_nom_emprunteur,
    s.lb_prenom_emprunteur,
    s.dt_naissance_emprunteur,
    s.lb_email_emprunteur,
    s.cd_postal_emprunteur,
    t.id_dim_type_emprunteur,
    st.id_dim_statut_emprunteur,
    s.dbt_valid_from                             as valid_from,
    s.dbt_valid_to                               as valid_to,
    (s.dbt_valid_to is null)                     as is_current_version
from {{ ref('snap_emprunteur') }} s
left join {{ ref('ref_civilite') }} g          on s.lb_civilite_emprunteur = g.lb_civilite
left join {{ ref('dim_type_emprunteur') }} t   on s.cd_type_emprunteur = t.cd_type_emprunteur
left join {{ ref('dim_statut_emprunteur') }} st on s.cd_statut_emprunteur = st.cd_statut_emprunteur
where t.id_dim_type_emprunteur is not null
  and st.id_dim_statut_emprunteur is not null
