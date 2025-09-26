{% macro is_job_application(search_term_column) %}
    -- Detects job application related terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(resume|resumes|cv|portfolio|interview|application)\b'
    )
{% endmacro %}