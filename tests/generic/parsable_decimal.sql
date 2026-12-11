{% test parsable_decimal(model, column_name) %}
SELECT
{{ column_name }},
TRY_CAST({{ column_name }} AS DECIMAL(18,2))
FROM {{ model }}
WHERE {{ column_name }} IS NOT NULL
AND TRY_CAST({{ column_name }} AS DECIMAL(18,2)) is NULL
{% endtest %}