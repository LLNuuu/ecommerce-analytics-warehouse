SELECT
    a.order_id,
    b.payment_amount AS expected_payment_amount,
    a.payment_amount AS actual_payment_amount
FROM {{ ref("order_reconciliation") }} AS a
LEFT JOIN
    (
        SELECT
            order_id,
            CASE WHEN count(*) = count(payment_value) THEN sum(payment_value) ELSE null END AS payment_amount
        FROM {{ ref("stg_order_payments") }}
        GROUP BY order_id
    ) AS b
    ON a.order_id = b.order_id
WHERE a.payment_amount IS DISTINCT FROM b.payment_amount
