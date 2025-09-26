{% macro is_job_search(search_term_column) %}
    -- Detects job search related terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(job|jobs|career|careers|hiring|recruit|recruitment|position|positions|opening|openings)\b'
    )
{% endmacro %}