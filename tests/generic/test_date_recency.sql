-- Test to check data recency for DATE fields
-- This test properly handles DATE to DATE comparisons without TIMESTAMP conversions

{% test date_recency(model, column_name, datepart, interval) %}

with recency as (
    select 
        max({{ column_name }}) as most_recent
    from {{ model }}
)

select
    most_recent,
    current_date() - {{ interval }} as threshold
from recency
where most_recent < current_date() - {{ interval }}

{% endtest %}