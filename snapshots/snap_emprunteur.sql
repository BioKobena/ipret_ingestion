{% snapshot snap_emprunteur %}

{{
    config(
        target_schema='silver',
        unique_key='id_emprunteur',
        strategy='check',
        check_cols=[
            'lb_civilite_emprunteur', 'lb_nom_emprunteur', 'lb_prenom_emprunteur',
            'lb_email_emprunteur', 'cd_postal_emprunteur',
            'cd_type_emprunteur', 'cd_statut_emprunteur'
        ]
    )
}}

-- SCD Type 2 : si une de ces colonnes change pour un même id_emprunteur, dbt ferme
-- l'ancienne ligne (dbt_valid_to renseigné) et en crée une nouvelle (dbt_valid_to = NULL).
select
    id_emprunteur,
    lb_civilite_emprunteur,
    lb_nom_emprunteur,
    lb_prenom_emprunteur,
    dt_naissance_emprunteur,
    lb_email_emprunteur,
    cd_postal_emprunteur,
    cd_type_emprunteur,
    cd_statut_emprunteur
from {{ ref('_stg_emprunteur') }}

{% endsnapshot %}
