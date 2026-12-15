WITH ttl AS
(
    SELECT
        o.order_id,
        o.order_status,
        o.order_purchase_timestamp,
        o.customer_id,
        i.item_count,
        i.item_amount,
        i.freight_amount,
        p.payment_count,
        p.payment_amount,
        p.payment_amount - i.item_amount - i.freight_amount AS reconciliation_difference
    FROM {{ ref('stg_orders') }} AS o
    LEFT JOIN {{ ref('int_order_items_total') }} AS i
        ON o.order_id = i.order_id
    LEFT JOIN {{ ref('int_order_payments_total') }} AS p
        ON o.order_id = p.order_id
)
SELECT
    *,
    CASE
        WHEN reconciliation_difference = 0 THEN 'matched'
        WHEN reconciliation_difference <> 0 THEN 'difference'
        WHEN reconciliation_difference IS NULL THEN 'missing_amount'
    END AS reconciliation_status
FROM ttl