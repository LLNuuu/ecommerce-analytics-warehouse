SELECT
    order_id,
    count(*) AS payment_count,
    CASE WHEN count(*) = count(payment_value) THEN sum(payment_value) ELSE null END AS payment_amount
FROM
    {{ ref('stg_order_payments')}}
GROUP BY order_id