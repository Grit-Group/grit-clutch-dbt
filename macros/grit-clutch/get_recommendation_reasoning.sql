{% macro get_recommendation_reasoning(job_pattern, diy_pattern, education_pattern, geo_pattern, service_pattern, search_term, total_submit_api, total_cost, waste_ratio, performance_category, cpcv, days_with_activity, primary_cluster, total_submit_legacy='null') %}
    -- Generate detailed reasoning for the recommendation
    case
        when {{ job_pattern }} is not null
        then 'Job seeker intent - ' || {{ job_pattern }} || ' pattern detected. These rarely convert to customers.'
        
        when {{ diy_pattern }} = 'Platform Specific'
        then 'DIY platform search - User looking for ' || {{ search_term }} || ' instead of professional services.'
        
        when {{ diy_pattern }} is not null
        then 'DIY intent - ' || {{ diy_pattern }} || ' pattern suggests user wants to do it themselves.'
        
        when {{ education_pattern }} is not null and {{ service_pattern }} is null
        then 'Educational intent - ' || {{ education_pattern }} || ' pattern without service intent.'
        
        when {{ geo_pattern }} = 'Location Qualified' and {{ service_pattern }} is not null
        then 'High-value local search - Location-qualified service intent should be protected.'
        
        when {{ service_pattern }} is not null and {{ cpcv }} < 350
        then 'Service intent with good performance - ' || {{ service_pattern }} || ' pattern converting well.'
        
        when {{ total_submit_api }} = 0 
            and coalesce({{ total_submit_legacy }}, 0) = 0 
            and {{ total_cost }} > 500
        then 'No conversions (API or GA4) despite $' || round({{ total_cost }}, 0) || ' spend over ' || {{ days_with_activity }} || ' days.'
        
        when {{ waste_ratio }} > 0.8
        then 'High waste ratio (' || round({{ waste_ratio }} * 100, 0) || '%) - term is not cost-effective.'
        
        when {{ performance_category }} = 'High CPCv'
        then 'High cost per conversion ($' || round({{ cpcv }}, 0) || ') - exceeds target by ' || round(({{ cpcv }} - 350) / 350 * 100, 0) || '%.'
        
        else 'Pattern: ' || coalesce({{ primary_cluster }}, 'Unknown') || ' - Continue monitoring performance.'
    end
{% endmacro %}