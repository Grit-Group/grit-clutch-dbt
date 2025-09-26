{% macro is_salary_research(search_term_column) %}
    -- Detects salary and compensation research terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(salary|salaries|pay|compensation|wage|wages|income|earning)\b'
    )
{% endmacro %}