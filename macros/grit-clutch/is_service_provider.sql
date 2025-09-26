{% macro is_service_provider(search_term_column) %}
    -- Detects service provider terms (PROTECTED - high value)
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(service|services|provider|providers|vendor|vendors|supplier|suppliers)\b'
    )
{% endmacro %}