{% macro url_extract_path(url) %}
    /*
    Extracts just the path component from a URL.
    
    Handles:
    - Full URLs with protocol (https://example.com/path)
    - URLs without protocol (example.com/path)
    - Already extracted paths (/path)
    - NULL/empty values (returns NULL)
    
    Examples:
    - https://example.com/blog/article -> /blog/article
    - example.com/products -> /products
    - /about -> /about
    - NULL -> NULL
    - '' -> NULL
    */
    case
        -- Return NULL for NULL input
        when {{ url }} is null
        then null

        -- Return NULL for empty string
        when trim({{ url }}) = ''
        then null

        -- Extract path from full URL with protocol
        when regexp_contains({{ url }}, r'^https?://[^/]+(/.*)?$')
        then regexp_extract({{ url }}, r'^https?://[^/]+(/.*)?$', 1)

        -- Extract path from URL without protocol (starts with domain)
        when regexp_contains({{ url }}, r'^[^/]+\.[^/]+(/.*)?$')
        then regexp_extract({{ url }}, r'^[^/]+\.[^/]+(/.*)?$', 1)

        -- Already just a path (starts with /) or unknown format
        else {{ url }}
    end
{% endmacro %}
