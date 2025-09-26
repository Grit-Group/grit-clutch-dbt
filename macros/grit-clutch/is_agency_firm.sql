{% macro is_agency_firm(search_term_column) %}
    -- Detects agency and firm related terms (PROTECTED - high value)
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(agency|agencies|firm|firms|company|companies|studio|studios)\b'
    )
{% endmacro %}