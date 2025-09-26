{% macro get_waste_score(total_submit_api, total_cost, waste_ratio, total_submit_legacy='null') %}
    -- Calculate waste score (0-100) based on spend efficiency
    case
        when {{ total_submit_api }} = 0 
            and coalesce({{ total_submit_legacy }}, 0) = 0 
            and {{ total_cost }} > 1000
        then 100
        when {{ total_submit_api }} = 0 
            and coalesce({{ total_submit_legacy }}, 0) = 0 
            and {{ total_cost }} > 500
        then 90
        when {{ total_submit_api }} = 0 
            and coalesce({{ total_submit_legacy }}, 0) = 0 
            and {{ total_cost }} > 100
        then 80
        when {{ waste_ratio }} > 0.9
        then 75
        when {{ waste_ratio }} > 0.8
        then 60
        when {{ waste_ratio }} > 0.7
        then 45
        when {{ waste_ratio }} > 0.5
        then 30
        else greatest(0, {{ waste_ratio }} * 100)
    end
{% endmacro %}