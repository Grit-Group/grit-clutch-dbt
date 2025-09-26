{% macro is_location_qualified(search_term_column) %}
    -- Detects search terms with location qualifiers like "in [city]", "near [location]", "around [area]"
    -- These indicate high-intent local searches for services in specific locations
    -- Examples: "seo agency in london", "web developer near chicago", "marketing firm around boston"
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(in|near|around|close to|by|at)\s+[a-z]+'  -- Location prepositions followed by any word
    )
{% endmacro %}