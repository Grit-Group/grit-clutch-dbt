{% macro get_recommended_match_type(urgency_score, diy_pattern) %}
    -- Determine recommended match type for negative keywords
    case
        when {{ urgency_score }} >= 85
        then 'broad'  -- Block all variations
        when {{ diy_pattern }} = 'Platform Specific'
        then 'exact'  -- Block specific platform names
        when {{ urgency_score }} >= 60
        then 'phrase'  -- Block phrase variations
        else 'exact'  -- Conservative blocking
    end
{% endmacro %}