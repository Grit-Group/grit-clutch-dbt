{% macro check_rows_affected(node_id) %}
  {% if execute %}
    {% set result = results.get(node_id) %}
    {% if result %}
      {% set rows_affected = result.adapter_response.rows_affected | default(0) %}
      {{ log("Model " ~ node_id ~ " affected " ~ rows_affected ~ " rows", info=true) }}
      {{ return(rows_affected > 0) }}
    {% else %}
      {{ log("No results found for model " ~ node_id, info=true) }}
      {{ return(false) }}
    {% endif %}
  {% endif %}
  {{ return(false) }}
{% endmacro %}