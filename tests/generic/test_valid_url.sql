{% test valid_url(model, column_name) %}
{#-
  Test that a column contains valid URLs.
  
  A valid URL must:
  - Start with http:// or https://
  - Not contain any spaces
  - Not be NULL
  
  Returns failing rows that don't match the pattern.
-#}

select
    {{ column_name }} as invalid_url,
    case
        when {{ column_name }} is null then 'NULL value'
        when not regexp_contains({{ column_name }}, r'^https?://') then 'Missing http/https protocol'
        when regexp_contains({{ column_name }}, r' ') then 'Contains spaces'
        when {{ column_name }} = '' then 'Empty string'
        else 'Other invalid format'
    end as issue_type
from {{ model }}
where {{ column_name }} is null
   or not regexp_contains({{ column_name }}, r'^https?://[^ ]+$')

{% endtest %}