{% macro get_primary_cluster(diy_pattern, job_pattern, education_pattern, geo_pattern, service_pattern, tech_pattern) %}
    -- Assigns primary cluster based on patterns and business rules
    -- Order matters - most problematic patterns first
    case
        -- Problematic patterns (likely negatives)
        when {{ job_pattern }} is not null
        then 'Job Seeker'
        when {{ diy_pattern }} in ('Platform Specific', 'DIY Intent')
        then 'DIY/Platform'
        when {{ diy_pattern }} in ('Template/Builder')
        then 'Template/Builder'
        when {{ diy_pattern }} = 'Price Sensitive' and {{ service_pattern }} is null
        then 'Price Sensitive'
        when {{ education_pattern }} in ('Course/Tutorial', 'Certification/Degree')
        then 'Educational'
        when {{ education_pattern }} = 'How-To/Guide' and {{ service_pattern }} is null
        then 'How-To/Guide'
        when {{ tech_pattern }} = 'Download/Install'
        then 'Software Download'
        
        -- Protected patterns (likely keep)
        when {{ service_pattern }} in ('Agency/Firm', 'Service Provider', 'Consultant/Expert')
        then 'Agency/Service Intent'
        when {{ service_pattern }} in ('Professional/B2B', 'Hiring Intent')
        then 'Business Intent'
        when {{ geo_pattern }} is not null and {{ service_pattern }} is not null
        then 'Geo + Service'
        when {{ geo_pattern }} = 'Local Intent'
        then 'Local Search'
        
        -- Neutral patterns
        when {{ tech_pattern }} = 'Software/Tool'
        then 'Software/Tool'
        when {{ geo_pattern }} is not null
        then 'Geographic'
        
        -- Default
        else 'Uncategorized'
    end
{% endmacro %}