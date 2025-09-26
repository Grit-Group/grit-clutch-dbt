{% macro is_professional_b2b(search_term_column) %}
    -- Detects professional and B2B intent terms (PROTECTED - high value)
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(professional|professionals|enterprise|business|corporate|b2b)\b'
    )
{% endmacro %}