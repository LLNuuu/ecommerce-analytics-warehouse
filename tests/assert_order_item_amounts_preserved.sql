SELECT
    a.order_id,
    a.item_amount,
    a.freight_amount,
    b.item_amount,
    b.freight_amount
FROM {{ ref("order_reconciliation") }} AS a
LEFT JOIN
    (
        SELECT
            order_id,
            CASE WHEN count(*) - count(price) = 0 THEN sum(price) ELSE null END AS item_amount,
            CASE WHEN count(*) - count(freight_value) = 0 THEN sum(freight_value) ELSE null END AS freight_amount
        FROM {{ ref("stg_order_items") }}
        GROUP BY order_id
    ) AS b
    ON a.order_id = b.order_id
WHERE
    a.item_amount IS DISTINCT FROM b.item_amount
    OR a.freight_amount IS DISTINCT FROM b.freight_amount
