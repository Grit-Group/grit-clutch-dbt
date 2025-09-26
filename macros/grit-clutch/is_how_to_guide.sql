{% macro is_how_to_guide(search_term_column) %}
    -- Detects how-to and guide related terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(how to|guide|guides|tips|advice|best practices|examples?)\b'
    )
{% endmacro %}