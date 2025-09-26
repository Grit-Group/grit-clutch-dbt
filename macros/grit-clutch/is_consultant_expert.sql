{% macro is_consultant_expert(search_term_column) %}
    -- Detects consultant and expert terms (PROTECTED - high value)
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(consultant|consultants|consulting|consultancy|expert|experts|specialist|specialists)\b'
    )
{% endmacro %}