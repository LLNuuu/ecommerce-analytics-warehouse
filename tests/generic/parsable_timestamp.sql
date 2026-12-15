{% test parsable_timestamp(model, column_name)%}

SELECT
{{ column_name }}
FROM {{ model }}
WHERE {{ column_name }} IS NOT NULL
AND {{safe_datetime(column_name)}} is NULL

{% endtest %}