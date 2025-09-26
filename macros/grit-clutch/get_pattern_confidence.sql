{% macro get_pattern_confidence(days_with_activity, impressions) %}
    -- Determines confidence level based on data volume
    case
        when {{ days_with_activity }} >= 14 and {{ impressions }} > 1000
        then 'High'
        when {{ days_with_activity }} >= 7 and {{ impressions }} > 500
        then 'Medium'
        when {{ days_with_activity }} >= 3 and {{ impressions }} > 100
        then 'Low'
        else 'Insufficient Data'
    end
{% endmacro %}