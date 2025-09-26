{% macro get_recommendation_action(urgency_score, confidence_score, waste_score, cluster_risk_level, cpcv) %}
    -- Determine recommended action based on scores
    case
        -- IMMEDIATE ACTION REQUIRED
        when {{ urgency_score }} >= 85 and {{ confidence_score }} >= 60
        then 'IMMEDIATE NEGATIVE REQUIRED'
        
        -- HIGH PRIORITY NEGATIVES
        when {{ urgency_score }} >= 70 and {{ confidence_score }} >= 50
        then 'HIGH PRIORITY NEGATIVE'
        
        -- RECOMMENDED NEGATIVES
        when {{ urgency_score }} >= 60 and {{ confidence_score }} >= 40
        then 'NEGATIVE RECOMMENDED'
        
        -- CONSIDER NEGATIVES
        when {{ urgency_score }} >= 40 and {{ waste_score }} >= 60
        then 'CONSIDER NEGATIVE'
        
        -- PROTECTED BUT REVIEW
        when {{ cluster_risk_level }} = 'Protected' and {{ cpcv }} > 700
        then 'PROTECTED - REVIEW HIGH COST'
        
        -- PROTECTED
        when {{ cluster_risk_level }} = 'Protected'
        then 'KEEP - PROTECTED TERM'
        
        -- NEEDS MORE DATA
        when {{ confidence_score }} < 40
        then 'NEEDS MORE DATA'
        
        -- MONITOR
        else 'MONITOR'
    end
{% endmacro %}