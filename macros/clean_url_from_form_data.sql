{% macro clean_url_from_form_data(column_name) %}
{#
    Cleans URL/path values that may contain form submission data.
    
    This macro handles cases where the URL field contains:
    - Multiple lines with form data after the URL
    - "trusted form url:" prefixes
    - Other embedded data patterns
    
    Input: A column that may contain URL + form data
    Returns: The cleaned URL/path portion only
    
    Examples:
    - "/promo/summer\nname: John\nemail: john@example.com" → "/promo/summer"
    - "/promo/summer trusted form url: https://cert..." → "/promo/summer"
    - "/promo/summer" → "/promo/summer"
#}
    case
        when {{ column_name }} is null or trim(cast({{ column_name }} as string)) = '' then null
        -- Check if the value contains newlines (form data appended)
        when regexp_contains({{ column_name }}, r'\n') then
            trim(split({{ column_name }}, '\n')[safe_offset(0)])
        -- Check if the value contains 'trusted form url:' pattern
        when regexp_contains({{ column_name }}, r'trusted form url:') then
            trim(split({{ column_name }}, 'trusted form url:')[safe_offset(0)])
        -- Otherwise, return trimmed value
        else trim({{ column_name }})
    end
{% endmacro %}