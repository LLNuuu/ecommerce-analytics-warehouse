{% test parsable_bigint(model, column_name) %}
SELECT
{{ column_name }},
{{ safe_bigint(column_name)}}
FROM {{ model }}
WHERE {{ column_name }} IS NOT NULL 
AND {{ safe_bigint(column_name)}} is NULL
{% endtest %}







