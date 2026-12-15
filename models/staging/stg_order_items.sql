SELECT
    order_id,
    {{ safe_bigint('order_item_id')}} AS order_item_id,
    seller_id,
    product_id,
    {{ safe_datetime('shipping_limit_date')}} AS shipping_limit_date,
    {{ safe_decimal('price')}} AS price,
    {{ safe_decimal('freight_value')}} AS freight_value
FROM
    {{ source('olist','order_items')}}
