{% test parsable_bigint(model, column_name) %}
SELECT
{{ column_name }},
TRY_CAST({{ column_name }} AS BIGINT)
FROM {{ model }}
WHERE {{ column_name }} IS NOT NULL 
AND TRY_CAST({{ column_name }} AS BIGINT) is NULL
{% endtest %}







