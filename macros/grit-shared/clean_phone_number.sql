{% macro clean_phone_number(column_name, phone_alias='', method_alias='phone_normalization_method', include_method=false) %}
    -- Normalize and validate phone numbers with nullification for bad data patterns
    -- Parameters:
    --   column_name: The column containing phone numbers to clean
    --   phone_alias: Optional alias for the cleaned phone column (default: 'phone')
    --   method_alias: Optional alias for the normalization method column (default: 'phone_normalization_method')
    --   include_method: Whether to include the normalization method column (default: true)

    {% set raw_digits = "regexp_replace(regexp_replace(cast(" ~ column_name ~ " as string), '[^0-9]', ''), r'^0+', '')" %}

    {% set cleaned_input = "cast(" ~ column_name ~ " as string)" %}
    {% set digits_stripped = "regexp_replace(" ~ cleaned_input ~ ", '[^0-9]', '')" %}

    -- Known placeholders
    {% set placeholder_numbers = [
        '1234567890', '5555555555', '9999999999', '0000000000', '1111111111', '2222222222'
    ] %}

    {% set placeholder_check = placeholder_numbers | join("','") %}

    (
        case
            -- Nullify very short numbers
            when length({{ raw_digits }}) <= 6 then null

            -- Nullify if digits are all the same
            when regexp_contains({{ raw_digits }}, r'^(\d)\\1{6,}$') then null

            -- Nullify if digits match known placeholder patterns
            when {{ raw_digits }} in ('{{ placeholder_check }}') then null

            -- Handle double country code with 00 prefix (e.g., 003939...) by keeping only the second instance
            WHEN
                -- Extract first and second 1–3 digit prefixes
                REGEXP_EXTRACT({{ raw_digits }}, r'^(\d{1,3})') = REGEXP_EXTRACT({{ raw_digits }}, r'^\d{1,3}00(\d{1,3})')
            THEN
                -- Remove first + 00 and rebuild
                CONCAT('+',
                    REGEXP_EXTRACT({{ raw_digits }}, r'^\d{1,3}00(\d{1,3})'),
                    REGEXP_EXTRACT({{ raw_digits }}, r'^\d{1,3}00\d{1,3}(.*)')
                )

            -- Nullify if digits are longer than E.164 max (15 digits)
            when length({{ raw_digits }}) > 15 then null

            -- Already normalized
            when regexp_contains({{ cleaned_input }}, r'^\+\d+$')
                then regexp_replace({{ cleaned_input }}, r'^\+0+', '+')

            -- 11-digit US number
            when regexp_contains({{ raw_digits }}, r'^1\d{10}$')
                then concat('+', {{ raw_digits }})

            -- 10-digit US/Canada number
            when regexp_contains({{ raw_digits }}, r'^[2-9]\d{9}$')
                then concat('+1', {{ raw_digits }})

            -- Fallback: add plus, strip leading zeroes
            else regexp_replace(concat('+', {{ raw_digits }}), r'^\+0+', '+')
        end
    ){%- if phone_alias %} as {{ phone_alias }}{% endif %}
    {%- if include_method -%}
    ,
    (
        case
            when length({{ raw_digits }}) <= 6 then 'invalid_too_short'
            when regexp_contains({{ raw_digits }}, r'^(\d)\\1{6,}$') then 'invalid_repeating_digits'
            when {{ raw_digits }} in ('{{ placeholder_check }}') then 'invalid_placeholder_number'
            when length({{ raw_digits }}) > 15 then 'invalid_too_long'
            when regexp_contains({{ raw_digits }}, r'^00(\d{1,3})\\1') then 'removed_duplicate_country_code'
            when regexp_contains({{ cleaned_input }}, r'^\+\d+$') then 'already_normalized'
            when regexp_contains({{ raw_digits }}, r'^1\d{10}$') then 'added_plus_to_11_digit_1_prefix'
            when regexp_contains({{ raw_digits }}, r'^[2-9]\d{9}$') then 'assumed_us_and_added_plus1'
            else 'fallback_added_plus'
        end
    ) as {{ method_alias }}
    {%- endif -%}
{% endmacro %}