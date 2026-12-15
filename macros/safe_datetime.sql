{% macro safe_datetime(column_name)%}
    {% if target.type == 'bigquery'%}
        SAFE_CAST({{column_name}} AS DATETIME)
    {% else %}
        TRY_CAST({{column_name}} AS TIMESTAMP)
    {% endif %}
{% endmacro %}