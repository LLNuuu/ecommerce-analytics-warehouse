{% macro safe_bigint(column_name)%}
    {% if target.type == 'bigquery'%}
        SAFE_CAST({{column_name}} AS INT64)
    {% else %}
        TRY_CAST({{column_name}} AS BIGINT)
    {% endif %}
{% endmacro%}