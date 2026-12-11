SELECT
order_id,
count(*) as payment_count,
sum(payment_value) as payment_amount
FROM
{{ ref('stg_order_payments')}}
GROUP BY order_id