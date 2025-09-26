{{
    config(
        materialized='table'
    )
}}

with days as (
    {{ dbt_date.get_base_dates(start_date="2020-01-01", end_date="2030-12-31") }}
),

final as (
    select
        cast(date_day as date) as date_day,
        extract(day from date_day) as month_day
    from days
)

select * from final