SELECT
    order_id,
    count(*) as item_count,
    sum(price) as item_amount,
    sum(freight_value) as freight_amount
FROM
{{ ref('stg_order_items')}}
GROUP BY order_id