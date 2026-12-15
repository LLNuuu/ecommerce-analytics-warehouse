{% test parsable_decimal(model, column_name) %}
SELECT
{{ column_name }},
{{ safe_decimal(column_name)}}
FROM {{ model }}
WHERE {{ column_name }} IS NOT NULL
AND {{ safe_decimal(column_name)}} is NULL
{% endtest %}