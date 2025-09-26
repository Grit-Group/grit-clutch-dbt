{% macro is_download_install(search_term_column) %}
    -- Detects download and installation related terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(download|downloads|install|installation|setup|update|upgrade)\b'
    )
{% endmacro %}