SELECT
    order_id,
    {{ safe_bigint('order_item_id')}} as order_item_id,
    seller_id,
    product_id,
    {{ safe_datetime('shipping_limit_date')}} as shipping_limit_date,
    {{ safe_decimal('price')}} as price,
    {{ safe_decimal('freight_value')}} as freight_value
FROM
    {{ source('olist','order_items')}}
