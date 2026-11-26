{#- Macros de nettoyage réutilisées par tous les modèles staging. -#}

{#- Texte : trim, espaces multiples réduits à un seul, valeurs "vides" -> NULL.
    Valeurs considérées comme manquantes : '', 'NULL', 'N/A', '-'. -#}
{% macro nettoyer_texte(col) -%}
    case
        when upper(trim({{ col }})) in ('', 'NULL', 'N/A', '-') then null
        else regexp_replace(trim({{ col }}), '\\s+', ' ')
    end
{%- endmacro %}

{#- Code : trim + majuscules (ex. 'TP003 ' -> 'TP003'). -#}
{% macro nettoyer_code(col) -%}
    upper({{ nettoyer_texte(col) }})
{%- endmacro %}

{#- Libellé : texte nettoyé + première lettre en majuscule (le reste est conservé,
    ce qui évite initcap qui abîme "Chef d'entreprise" en "Chef D'Entreprise"). -#}
{% macro nettoyer_libelle(col) -%}
    upper(left({{ nettoyer_texte(col) }}, 1)) || substr({{ nettoyer_texte(col) }}, 2)
{%- endmacro %}

{#- Nombre au format français ou anglais : '1 668,59 €', '3,68 %', '1966.22'.
    On retire tout sauf chiffres , . - puis la virgule devient un point. -#}
{% macro nettoyer_nombre(col, precision=18, scale=2) -%}
    try_to_decimal(
        replace(regexp_replace(trim({{ col }}), '[^0-9,.-]', ''), ',', '.'),
        {{ precision }}, {{ scale }}
    )
{%- endmacro %}

{#- Date en 5 formats : yyyy-MM-dd, dd/MM/yyyy, dd-MM-yyyy, dd.MM.yyyy, dd/MM/yy.
    On teste le motif AVANT de convertir, sinon '01/01/18' serait lu comme l'an 18. -#}
{% macro nettoyer_date(col) -%}
    case
        when regexp_like(trim({{ col }}), '\\d{4}-\\d{2}-\\d{2}')   then try_to_date(trim({{ col }}), 'YYYY-MM-DD')
        when regexp_like(trim({{ col }}), '\\d{2}/\\d{2}/\\d{4}')   then try_to_date(trim({{ col }}), 'DD/MM/YYYY')
        when regexp_like(trim({{ col }}), '\\d{2}-\\d{2}-\\d{4}')   then try_to_date(trim({{ col }}), 'DD-MM-YYYY')
        when regexp_like(trim({{ col }}), '\\d{2}\\.\\d{2}\\.\\d{4}') then try_to_date(trim({{ col }}), 'DD.MM.YYYY')
        when regexp_like(trim({{ col }}), '\\d{2}/\\d{2}/\\d{2}')   then try_to_date(trim({{ col }}), 'DD/MM/YY')
    end
{%- endmacro %}
