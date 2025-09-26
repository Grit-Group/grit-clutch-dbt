{% macro is_technical_api(search_term_column) %}
    -- Detects technical and API related terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(api|apis|integration|integrations|plugin|plugins|extension|extensions)\b'
    )
{% endmacro %}