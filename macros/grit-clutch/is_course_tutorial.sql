{% macro is_course_tutorial(search_term_column) %}
    -- Detects course and tutorial related terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(course|courses|class|classes|lesson|lessons|tutorial|tutorials)\b'
    )
{% endmacro %}