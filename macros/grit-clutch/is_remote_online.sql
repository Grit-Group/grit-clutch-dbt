{% macro is_remote_online(search_term_column) %}
    -- Detects remote and online intent terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(online|remote|virtual|worldwide|global|international)\b'
    )
{% endmacro %}