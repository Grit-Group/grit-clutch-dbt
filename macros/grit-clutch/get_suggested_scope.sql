{% macro get_suggested_scope(primary_cluster) %}
    -- Suggests scope for negative keyword implementation
    case
        when {{ primary_cluster }} in ('Job Seeker', 'DIY/Platform', 'Educational')
        then 'account'  -- Block across all campaigns
        when {{ primary_cluster }} in ('Template/Builder', 'Price Sensitive', 'How-To/Guide')
        then 'campaign'  -- Block at campaign level
        else 'ad_group'  -- More targeted blocking
    end
{% endmacro %}