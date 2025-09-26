{% macro get_diy_pattern(search_term_column) %}
    -- Categorizes DIY patterns into specific types
    case
        when {{ is_diy_platform(search_term_column) }}
        then 'Platform Specific'
        when {{ is_template_builder(search_term_column) }}
        then 'Template/Builder'
        when {{ is_diy_intent(search_term_column) }}
        then 'DIY Intent'
        when {{ is_price_sensitive(search_term_column) }}
        then 'Price Sensitive'
        else null
    end
{% endmacro %}