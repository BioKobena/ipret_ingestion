-- Dimension calendrier générée par SQL (aucun fichier source) : du 2016-01-01 au 2030-12-31.
with days as (
    select dateadd(day, seq4(), '2016-01-01'::date) as dt_calendar
    from table(generator(rowcount => 5479))
)
select
    to_number(to_char(dt_calendar, 'YYYYMMDD'))     as id_dim_calendar,
    dt_calendar,
    day(dt_calendar)                                as day_number,
    decode(dayofweekiso(dt_calendar),
        1, 'Lundi', 2, 'Mardi', 3, 'Mercredi', 4, 'Jeudi',
        5, 'Vendredi', 6, 'Samedi', 7, 'Dimanche')  as day_label,
    month(dt_calendar)                              as month_number,
    decode(month(dt_calendar),
        1, 'Janvier', 2, 'Février', 3, 'Mars', 4, 'Avril', 5, 'Mai', 6, 'Juin',
        7, 'Juillet', 8, 'Août', 9, 'Septembre', 10, 'Octobre', 11, 'Novembre', 12, 'Décembre') as month_label,
    decode(month(dt_calendar),
        1, 'Janv.', 2, 'Févr.', 3, 'Mars', 4, 'Avr.', 5, 'Mai', 6, 'Juin',
        7, 'Juil.', 8, 'Août', 9, 'Sept.', 10, 'Oct.', 11, 'Nov.', 12, 'Déc.') as short_month_label,
    quarter(dt_calendar)                            as quarter_number,
    'T' || quarter(dt_calendar)                     as quarter_label,
    iff(month(dt_calendar) <= 6, 1, 2)              as semester_number,
    'S' || iff(month(dt_calendar) <= 6, 1, 2)       as semester_label,
    year(dt_calendar)                               as year_number
from days
