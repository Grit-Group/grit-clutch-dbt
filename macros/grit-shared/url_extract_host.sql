{% macro url_extract_host(url) %}
    /*
    Extracts the host/domain component from a URL.
    
    For BigQuery, uses the native net.host function.
    For other adapters, uses the provided string manipulation logic.
    
    Arguments:
    - url: The URL string to extract the host from
    
    Examples:
    - https://www.example.com/blog/article -> www.example.com
    - http://example.com/products?cat=123 -> example.com
    - android-app://com.example.app/https/www.example.com/path -> www.example.com
    */
    {% if target.type != 'bigquery' %}
        -- Use native BigQuery function
        net.host({{ url }})
    {% else %}
        -- Fallback for other adapters using string manipulation
        dbt.split_part(
            dbt.split_part(
                dbt.replace(
                    dbt.replace(
                        dbt.replace({{ url }}, "'android-app://'", "''"),
                        "'http://'",
                        "''"
                    ),
                    "'https://'",
                    "''"
                ),
                "'/'",
                1
            ),
            "'?'",
            1
        )
    {% endif %}
{% endmacro %}
