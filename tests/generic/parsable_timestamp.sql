{% test parsable_timestamp(model, column_name)%}

SELECT
{{ column_name }}
FROM {{ model }}
WHERE {{ column_name }} IS NOT NULL
AND TRY_CAST({{ column_name }} AS TIMESTAMP) is NULL

{% endtest %}