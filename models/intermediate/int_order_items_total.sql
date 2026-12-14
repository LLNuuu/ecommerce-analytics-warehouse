SELECT
    order_id,
    count(*) AS item_count,
    CASE count(*) - count(price)
        WHEN 0 THEN sum(price) ELSE NULL
    END AS item_amount,
    CASE count(*) - count(freight_value)
        WHEN 0 THEN sum(freight_value) ELSE NULL
    END AS freight_amount
FROM
    {{ ref('stg_order_items')}}
GROUP BY order_id