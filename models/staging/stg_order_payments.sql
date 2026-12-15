SELECT
    order_id,
    {{safe_bigint('payment_sequential')}} as payment_sequential,
    TRIM(payment_type) AS payment_type,
    {{safe_bigint('payment_installments')}} as payment_installments,
    {{safe_decimal('payment_value')}} AS payment_value
FROM
    {{ source('olist','order_payments')}}
