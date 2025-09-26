{% macro is_diy_platform(search_term_column) %}
    -- Detects DIY platform specific terms (Wix, Squarespace, etc.)
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(wix|squarespace|weebly|wordpress\.com|shopify|bubble|webflow|elementor|canva|figma|godaddy|hostgator|bluehost)\b'
    )
{% endmacro %}