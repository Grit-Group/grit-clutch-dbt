{% macro get_confidence_score(pattern_confidence, days_with_activity) %}
    -- Calculate confidence score (0-100) based on data volume and quality
    case
        when {{ pattern_confidence }} = 'High' and {{ days_with_activity }} >= 30
        then 100
        when {{ pattern_confidence }} = 'High'
        then 90
        when {{ pattern_confidence }} = 'Medium' and {{ days_with_activity }} >= 14
        then 75
        when {{ pattern_confidence }} = 'Medium'
        then 60
        when {{ pattern_confidence }} = 'Low'
        then 40
        else 20
    end
{% endmacro %}