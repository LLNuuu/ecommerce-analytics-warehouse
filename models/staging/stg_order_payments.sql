SELECT
order_id,
TRY_CAST(payment_sequential as BIGINT) as payment_sequential,
TRIM(payment_type) as payment_type,
TRY_CAST(payment_installments AS BIGINT) as payment_installments,
TRY_CAST(payment_value AS DECIMAL(18,2)) as payment_value
FROM
{{ source('olist','order_payments')}}
