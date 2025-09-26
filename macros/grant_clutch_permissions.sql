{#
    Macro to grant BigQuery Data Viewer permissions to Clutch users
    This runs as an on-run-end hook in production to ensure proper access
#}

{% macro grant_clutch_permissions() %}
  {% if target.name == 'prod' %}
    
    {# Log the start of permission granting #}
    {{ log("Starting Clutch dataset permission grants...", info=True) }}
    
    {# Grant permissions for staging dataset #}
    {% set staging_sql %}
      GRANT `roles/bigquery.dataViewer` 
      ON SCHEMA `grit-clutch`.`clutch_staging` 
      TO "user:annac@clutch.co", "user:clayton@clutch.co"
    {% endset %}
    
    {% do run_query(staging_sql) %}
    {{ log("✓ Granted permissions on clutch_staging dataset", info=True) }}
    
    {# Grant permissions for mart dataset #}
    {% set mart_sql %}
      GRANT `roles/bigquery.dataViewer` 
      ON SCHEMA `grit-clutch`.`clutch_mart` 
      TO "user:annac@clutch.co", "user:clayton@clutch.co"
    {% endset %}
    
    {% do run_query(mart_sql) %}
    {{ log("✓ Granted permissions on clutch_mart dataset", info=True) }}
    
    {{ log("Clutch dataset permissions successfully granted!", info=True) }}
    
  {% else %}
    {{ log("Skipping permission grants (not in production)", info=False) }}
  {% endif %}
{% endmacro %}