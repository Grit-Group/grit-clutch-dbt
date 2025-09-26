{% macro abbreviate_country_name(country_name) %}
    case lower(trim({{ normalize_country_name(country_name) }}))
        when 'australia' then 'AU'
        when 'united states of america' then 'US'
        when 'usa' then 'US'
        when 'us' then 'US'
        when 'united states' then 'US'
        when 'united kingdom' then 'UK'
        when 'mexico' then 'MX'
        when 'mx' then 'MX'
        when 'canada' then 'CA'
        when 'can' then 'CA'
        when 'ca' then 'CA'
        when 'new zealand' then 'NZ'
        when 'france' then 'FR'
        when 'italy' then 'IT'
        when 'spain' then 'ES'
        when 'germany' then 'DE'
        when 'netherlands' then 'NL'
        when 'belgium' then 'BE'
        when 'sweden' then 'SE'
        when 'denmark' then 'DK'
        when 'norway' then 'NO'
        when '' then null
        else {{ normalize_country_name(country_name) }}
    end
{% endmacro %}