-- Test singulier : capital + intérêts doit égaler le montant remboursé (tolérance 1 centime).
-- Le test ÉCHOUE s'il renvoie au moins une ligne.
select id_remboursement, mt_rembourse, mt_capital_paye, mt_interet_paye
from {{ ref('gold_fact_remboursement') }}
where abs(mt_rembourse - (mt_capital_paye + mt_interet_paye)) > 0.01
