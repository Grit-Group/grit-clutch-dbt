{% macro is_local_intent(search_term_column) %}
    -- Detects local search intent terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(near me|nearby|local|locally|around me)\b'
    )
{% endmacro %}