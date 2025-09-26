{% macro get_education_pattern(search_term_column) %}
    -- Categorizes educational patterns into specific types
    case
        when {{ is_course_tutorial(search_term_column) }}
        then 'Course/Tutorial'
        when {{ is_learning_intent(search_term_column) }}
        then 'Learning Intent'
        when {{ is_certification_degree(search_term_column) }}
        then 'Certification/Degree'
        when {{ is_how_to_guide(search_term_column) }}
        then 'How-To/Guide'
        else null
    end
{% endmacro %}