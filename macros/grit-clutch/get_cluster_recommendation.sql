{% macro get_cluster_recommendation(cluster_risk_level, primary_cluster, submit_conversions, cpcv, pattern_confidence, high_cpcv_threshold=700) %}
    -- Generates recommendation based on cluster, performance, and confidence
    case
        when {{ cluster_risk_level }} = 'High Risk' 
            and {{ submit_conversions }} = 0 
            and {{ pattern_confidence }} in ('High', 'Medium')
        then 'Strong Negative - ' || {{ primary_cluster }} || ' pattern with no conversions (' || {{ pattern_confidence }} || ' confidence)'
        
        when {{ cluster_risk_level }} = 'High Risk' and {{ cpcv }} > {{ high_cpcv_threshold }}
        then 'Consider Negative - ' || {{ primary_cluster }} || ' pattern with high CPCv'
        
        when {{ cluster_risk_level }} = 'Medium Risk' 
            and {{ submit_conversions }} = 0 
            and {{ pattern_confidence }} != 'Insufficient Data'
        then 'Consider Negative - ' || {{ primary_cluster }} || ' pattern needs review'
        
        when {{ cluster_risk_level }} = 'Protected' and {{ cpcv }} > {{ high_cpcv_threshold }}
        then 'Review Protected Term - High CPCv despite good intent'
        
        when {{ cluster_risk_level }} = 'Protected'
        then 'Keep - Protected ' || {{ primary_cluster }} || ' pattern'
        
        when {{ pattern_confidence }} = 'Insufficient Data'
        then 'Needs More Data - ' || {{ primary_cluster }}
        
        else 'Monitor - ' || {{ primary_cluster }}
    end
{% endmacro %}