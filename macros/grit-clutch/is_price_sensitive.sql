{% macro is_price_sensitive(search_term_column) %}
    -- Detects price-sensitive search terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(free|cheap|affordable|budget|discount|coupon|deal)\b'
    )
{% endmacro %}