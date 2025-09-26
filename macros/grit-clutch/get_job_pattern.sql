{% macro get_job_pattern(search_term_column) %}
    -- Categorizes job seeker patterns into specific types
    case
        when {{ is_job_search(search_term_column) }}
        then 'Job Search'
        when {{ is_salary_research(search_term_column) }}
        then 'Salary Research'
        when {{ is_job_application(search_term_column) }}
        then 'Job Application'
        when {{ is_freelance_gig(search_term_column) }}
        then 'Freelance/Gig'
        else null
    end
{% endmacro %}