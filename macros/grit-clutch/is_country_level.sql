{% macro is_country_level(search_term_column) %}
    -- Detects country-level geographic terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(usa|united states|america|us|canada|uk|united kingdom|australia|india)\b'
    )
{% endmacro %}