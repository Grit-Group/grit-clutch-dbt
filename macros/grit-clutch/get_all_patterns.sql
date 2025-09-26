{% macro get_all_patterns(search_term_column) %}
    -- Returns all pattern categories for a search term
    {{ get_diy_pattern(search_term_column) }} as diy_pattern,
    {{ get_job_pattern(search_term_column) }} as job_pattern,
    {{ get_education_pattern(search_term_column) }} as education_pattern,
    {{ get_geo_pattern(search_term_column) }} as geo_pattern,
    {{ get_service_pattern(search_term_column) }} as service_pattern,
    {{ get_tech_pattern(search_term_column) }} as tech_pattern
{% endmacro %}