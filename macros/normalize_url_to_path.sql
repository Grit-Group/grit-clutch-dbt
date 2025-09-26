{% macro normalize_url_to_path(column_name) %}
{#
    Normalizes a URL or path to a consistent path format for joining.
    
    This macro handles various URL formats that may appear in the data:
    - Full URLs (https://www.example.com/path)
    - Protocol-relative URLs (//www.example.com/path)
    - Absolute paths (/path)
    - Relative paths (path)
    - URLs with query parameters and fragments
    
    Returns: Lowercase path without trailing slashes or query parameters
    Examples:
    - "https://www.example.com/promo/summer/?utm=abc" → "/promo/summer"
    - "/promo/summer/" → "/promo/summer"
    - "promo/summer" → "/promo/summer"
    - null/empty → null
#}
    lower(
        case
            when {{ column_name }} is null or trim(cast({{ column_name }} as string)) = '' then null
            -- Handle full URLs - extract just the path
            when {{ column_name }} like 'http%' or {{ column_name }} like '//%' then
                coalesce(
                    nullif(
                        regexp_replace(
                            regexp_extract({{ column_name }}, r'^(?:https?:)?//[^/?#]+(/[^?#]*)', 1),
                            r'/+$', ''  -- Remove trailing slashes
                        ),
                        ''  -- If empty string after removing trailing slash
                    ),
                    '/'  -- Default to root path
                )
            -- Already a path starting with /
            when {{ column_name }} like '/%' then
                coalesce(
                    nullif(
                        regexp_replace(
                            regexp_extract({{ column_name }}, r'^(/[^?#]*)', 1),
                            r'/+$', ''
                        ),
                        ''
                    ),
                    '/'
                )
            -- Relative path without leading /
            when {{ column_name }} not like '/%' and {{ column_name }} != '' then
                concat('/', regexp_replace(regexp_extract({{ column_name }}, r'^([^?#]*)', 1), r'/+$', ''))
            else {{ column_name }}
        end
    )
{% endmacro %}