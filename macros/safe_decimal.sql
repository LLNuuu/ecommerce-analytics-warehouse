{% macro safe_decimal(column_name) %}
    {% if target.type=='bigquery' %}
        SAFE_CAST({{column_name}} AS NUMERIC)
    {% else %}
        TRY_CAST({{column_name}} AS DECIMAL(18,2))
    {% endif %}
{% endmacro %}