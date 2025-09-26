{% macro is_diy_intent(search_term_column) %}
    -- Detects explicit DIY intent terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(diy|do[ -]?it[ -]?yourself|self[ -]?service|no[ -]?code|low[ -]?code|drag[ -]?and[ -]?drop)\b'
    )
{% endmacro %}