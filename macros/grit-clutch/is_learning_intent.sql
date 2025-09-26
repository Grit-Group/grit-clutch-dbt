{% macro is_learning_intent(search_term_column) %}
    -- Detects learning and education intent terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(learn|learning|teach|teaching|education|educational|training|trained)\b'
    )
{% endmacro %}