with spine as (
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('2026-01-28 08:02:32' as date)",
        end_date="cast('2026-12-16 04:26:23' as date)"
    ) }}
)

select
    to_char(date_day, 'YYYYMMDD')::int          as date_key,
    date_day::date                              as date_day,
    extract(year from date_day)::int            as year,
    extract(quarter from date_day)::int         as quarter,
    extract(month from date_day)::int           as month,
    to_char(date_day, 'FMMonth')                as month_name,
    date_trunc('month', date_day)::date         as month_start,
    extract(isodow from date_day)::int          as day_of_week,
    to_char(date_day, 'FMDay')                  as day_name,
    extract(isodow from date_day) in (6, 7)     as is_weekend
from spine