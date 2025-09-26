{% test is_hashed(model, column_name) %}
    -- This test ensures that values in the column appear to be hashed
    -- It checks that values:
    -- 1. Are not null or empty (when they exist)
    -- 2. Do not contain @ symbol (for emails)
    -- 3. Do not match phone number patterns
    -- 4. Have a minimum length suggesting they are hashed (SHA-256 is 64 chars)
    with
        validation as (
            select
                {{ column_name }} as value,
                case
                    -- Allow null values
                    when {{ column_name }} is null
                    then true
                    -- Allow empty strings
                    when {{ column_name }} = ''
                    then true
                    -- Check for email patterns (should not contain @)
                    when {{ column_name }} like '%@%'
                    then false
                    -- Check for phone patterns (should not be just digits and common
                    -- separators)
                    when regexp_contains({{ column_name }}, r'^[\d\s\-\.\(\)\+]+$')
                    then false
                    -- Check minimum length for hash (at least 40 chars for SHA-1, 64
                    -- for SHA-256)
                    when length({{ column_name }}) < 40
                    then false
                    -- Check if it looks like a hash (only hex characters for common
                    -- hash formats)
                    when
                        regexp_contains({{ column_name }}, r'^[a-fA-F0-9]+$')
                        and length({{ column_name }}) >= 40
                    then true
                    -- Default to true for other hash formats (like base64)
                    else true
                end as is_properly_hashed
            from {{ model }}
            where {{ column_name }} is not null and {{ column_name }} != ''
        )

    select value as failing_value, 'Value appears to be unhashed PII' as failure_reason
    from validation
    where not is_properly_hashed

{% endtest %}
