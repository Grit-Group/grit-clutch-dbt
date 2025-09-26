{% macro is_certification_degree(search_term_column) %}
    -- Detects certification and degree related terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(bootcamp|bootcamps|certification|certificate|certified|degree|diploma)\b'
    )
{% endmacro %}