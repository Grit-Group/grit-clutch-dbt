{% macro position_bucket(position_column) %}
    -- Categorize search positions into meaningful buckets for analysis
    -- Based on common SEO analysis patterns where position 1-3 is top tier,
    -- 4-10 is first page, and beyond that are grouped by page
    
    case
        when {{ position_column }} is null then 'Unknown'
        when {{ position_column }} <= 0 then 'Invalid'
        when {{ position_column }} <= 3 then '1-3 (Top 3)'
        when {{ position_column }} <= 10 then '4-10 (First Page)'
        when {{ position_column }} <= 20 then '11-20 (Second Page)'
        when {{ position_column }} <= 30 then '21-30 (Third Page)'
        when {{ position_column }} <= 50 then '31-50'
        when {{ position_column }} <= 100 then '51-100'
        else '100+'
    end
{% endmacro %}