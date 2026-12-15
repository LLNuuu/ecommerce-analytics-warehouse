SELECT
    a.order_id
FROM {{ ref('stg_orders')}} AS a
LEFT JOIN {{ref('order_reconciliation')}} AS r
    ON a.order_id = r.order_id
WHERE r.order_id IS null