{% macro is_us_major_city(search_term_column) %}
    -- Detects US major city names
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(new york|ny|nyc|california|ca|texas|tx|florida|fl|chicago|il|los angeles|la|san francisco|sf|seattle|wa|boston|ma)\b'
    )
{% endmacro %}