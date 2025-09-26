{% macro is_hiring_intent(search_term_column) %}
    -- Detects hiring intent terms (PROTECTED - high value)
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(hire|hiring|looking for|need|needs|want|wants|seeking|find|finding)\b'
    )
{% endmacro %}