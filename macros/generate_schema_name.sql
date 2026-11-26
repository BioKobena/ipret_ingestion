{#- Par défaut dbt crée "<schéma_cible>_<schéma_custom>" (ex. bronze_silver).
    Ici on veut exactement "silver" / "gold". -#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
