{% macro get_geo_pattern(search_term_column) %}
    -- Categorizes geographic patterns into specific types
    case
        when {{ is_local_intent(search_term_column) }}
        then 'Local Intent'
        when {{ is_location_qualified(search_term_column) }}
        then 'Location Qualified'  -- Terms with "in/near/around [location]"
        when {{ is_us_major_city(search_term_column) }}
        then 'US Major City'
        when {{ is_country_level(search_term_column) }}
        then 'Country Level'
        when {{ is_remote_online(search_term_column) }}
        then 'Remote/Online'
        else null
    end
{% endmacro %}