{% macro get_urgency_score(cluster_risk_level, total_submit_api, total_cost, job_pattern, diy_pattern, total_cpcv_submit_api, performance_category, total_submit_legacy='null') %}
    -- Calculate urgency score (0-100) based on risk patterns and performance
    case
        -- Maximum urgency: High risk pattern with no conversions and high spend
        when {{ cluster_risk_level }} = 'High Risk' 
            and {{ total_submit_api }} = 0 
            and coalesce({{ total_submit_legacy }}, 0) = 0
            and {{ total_cost }} > 1000
        then 100
        
        -- Very high urgency: High risk with no conversions
        when {{ cluster_risk_level }} = 'High Risk' 
            and {{ total_submit_api }} = 0
            and coalesce({{ total_submit_legacy }}, 0) = 0
        then 90
        
        -- High urgency: Job seeker pattern (always problematic)
        when {{ job_pattern }} is not null
        then 85
        
        -- High urgency: DIY platforms
        when {{ diy_pattern }} = 'Platform Specific'
        then 80
        
        -- Medium-high urgency: High risk with poor performance
        when {{ cluster_risk_level }} = 'High Risk' 
            and {{ total_cpcv_submit_api }} > 700
        then 70
        
        -- Medium urgency: Medium risk with no conversions
        when {{ cluster_risk_level }} = 'Medium Risk' 
            and {{ total_submit_api }} = 0
            and coalesce({{ total_submit_legacy }}, 0) = 0
        then 60
        
        -- Lower urgency: Poor performance but some conversions
        when {{ performance_category }} = 'High CPCv'
        then 40
        
        -- Low urgency: Monitor patterns
        when {{ cluster_risk_level }} = 'Monitor'
        then 20
        
        -- Protected patterns - no urgency
        when {{ cluster_risk_level }} = 'Protected'
        then 0
        
        else 30
    end
{% endmacro %}