{% macro get_cluster_risk_level(diy_pattern, job_pattern, education_pattern, geo_pattern, service_pattern, cost, submit_conversions, cpcv_threshold=350) %}
    -- Determines risk level based on patterns and performance
    case
        when {{ job_pattern }} is not null
        then 'High Risk'
        when {{ diy_pattern }} in ('Platform Specific', 'DIY Intent', 'Template/Builder')
        then 'High Risk'
        when {{ education_pattern }} in ('Course/Tutorial', 'Certification/Degree')
        then 'High Risk'
        when {{ diy_pattern }} = 'Price Sensitive' and {{ service_pattern }} is null
        then 'Medium Risk'
        when {{ education_pattern }} = 'How-To/Guide' and {{ service_pattern }} is null
        then 'Medium Risk'
        when {{ service_pattern }} is not null
        then 'Protected'
        when {{ geo_pattern }} is not null and {{ cost }} / nullif({{ submit_conversions }}, 0) < {{ cpcv_threshold }}
        then 'Protected'
        else 'Monitor'
    end
{% endmacro %}