{{
    config(
        materialized='table',
        schema='clutch_mart'
    )
}}

with date_spine as (
    {{ dbt_date.get_base_dates(
        start_date="2024-05-01",
        end_date="2025-09-30"
    ) }}
),

calendar_base as (
    select
        cast(date_day as date) as date,
        
        -- Basic date parts
        extract(year from cast(date_day as date)) as year,
        extract(month from cast(date_day as date)) as month,
        extract(quarter from cast(date_day as date)) as quarter,
        extract(day from cast(date_day as date)) as day_of_month,
        extract(dayofweek from cast(date_day as date)) as day_of_week,
        
        -- Formatted date strings
        format_date('%Y%m', cast(date_day as date)) as year_month,
        format_date('%G%V', cast(date_day as date)) as year_week,
        concat(extract(year from cast(date_day as date)), 'Q', extract(quarter from cast(date_day as date))) as year_quarter,
        
        -- Week dates
        cast({{ dbt_date.iso_week_start('date_day') }} as date) as week_start_mon,
        cast({{ dbt_date.week_start('date_day') }} as date) as week_start_sun,
        
        -- Month dates
        date_trunc(cast(date_day as date), month) as month_start_date,
        last_day(cast(date_day as date)) as month_end_date,
        
        -- Month flags
        case when extract(day from cast(date_day as date)) = 1 then true else false end as is_month_start,
        case when cast(date_day as date) = last_day(cast(date_day as date)) then true else false end as is_month_end,
        
        -- Days in month
        extract(day from last_day(cast(date_day as date))) as days_in_month,
        
        -- Remaining days in month (including current day)
        extract(day from last_day(cast(date_day as date))) - extract(day from cast(date_day as date)) + 1 as remaining_days_in_month
        
    from date_spine
    where cast(date_day as date) >= date('2024-05-01')
      and cast(date_day as date) <= least(current_date(), date('2025-09-30'))
)

select * from calendar_base
order by date
