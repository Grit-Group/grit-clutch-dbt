-- Test to ensure USA data exists for all dates in GSC tables
-- This test will fail if there are any dates missing USA data

{% test usa_data_completeness(model, column_name, date_column='date') %}

with date_coverage as (
    select
        count(distinct {{ date_column }}) as total_dates,
        count(distinct case when {{ column_name }} = 'usa' then {{ date_column }} end) as dates_with_usa
    from {{ model }}
)

select *
from date_coverage
where dates_with_usa < total_dates

{% endtest %}