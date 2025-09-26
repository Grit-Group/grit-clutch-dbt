{% macro clean_email_address(column_name) %}
    case
        when lower(trim({{ column_name }})) like '%@%'
        then lower(trim({{ column_name }}))
        else null
    end
{% endmacro %}