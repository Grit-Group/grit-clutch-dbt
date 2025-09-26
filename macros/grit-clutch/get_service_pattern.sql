{% macro get_service_pattern(search_term_column) %}
    -- Categorizes service/agency patterns into specific types (PROTECTED - high value)
    case
        when {{ is_agency_firm(search_term_column) }}
        then 'Agency/Firm'
        when {{ is_service_provider(search_term_column) }}
        then 'Service Provider'
        when {{ is_consultant_expert(search_term_column) }}
        then 'Consultant/Expert'
        when {{ is_professional_b2b(search_term_column) }}
        then 'Professional/B2B'
        when {{ is_hiring_intent(search_term_column) }}
        then 'Hiring Intent'
        else null
    end
{% endmacro %}