{% macro generate_schema_name(custom_schema_name, node) -%}

    {%- set default_schema = target.schema -%}
    
    {#- For schemas that start with 'zzz_', use them exactly as specified without any prefix -#}
    {%- if custom_schema_name and custom_schema_name.startswith('zzz_') -%}
        {{ custom_schema_name | trim }}
    
    {#- For production environment, use custom schema without prefix if provided -#}
    {%- elif target.name == 'prod' and custom_schema_name is not none -%}
        {{ custom_schema_name | trim }}
    
    {#- For non-production environments, add target schema as prefix -#}
    {%- elif custom_schema_name is not none -%}
        {{ default_schema }}_{{ custom_schema_name | trim }}
    
    {#- If no custom schema provided, use the target schema -#}
    {%- else -%}
        {{ default_schema }}
    
    {%- endif -%}

{%- endmacro %}