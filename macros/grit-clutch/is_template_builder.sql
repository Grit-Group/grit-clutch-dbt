{% macro is_template_builder(search_term_column) %}
    -- Detects template and builder related terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(template|templates|theme|themes|builder|builders|creator|makers?|generator)\b'
    )
{% endmacro %}