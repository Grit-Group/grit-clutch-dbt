{% macro get_tech_pattern(search_term_column) %}
    -- Categorizes technology patterns into specific types
    case
        when {{ is_software_tool(search_term_column) }}
        then 'Software/Tool'
        when {{ is_technical_api(search_term_column) }}
        then 'Technical/API'
        when {{ is_download_install(search_term_column) }}
        then 'Download/Install'
        else null
    end
{% endmacro %}