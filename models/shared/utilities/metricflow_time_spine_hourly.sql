{{ config(
    materialized='view',
    schema='utilities'
) }}

with spine as (
    {{ dbt_utils.date_spine(
        datepart="hour",
        start_date="cast('2024-01-01' as datetime)",
        end_date="cast('2030-12-31' as datetime)"
    )
    }}
)

select 
    date_hour as date_hour,
    cast(date_hour as date) as date_day
from spine