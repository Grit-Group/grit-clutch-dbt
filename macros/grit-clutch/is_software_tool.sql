{% macro is_software_tool(search_term_column) %}
    -- Detects software and tool related terms
    regexp_contains(
        lower({{ search_term_column }}),
        r'\b(software|app|apps|application|applications|tool|tools|platform|platforms)\b'
    )
{% endmacro %}