SELECT 
    order_id,
    customer_id, 
    TRIM(order_status) AS order_status,
    {{ safe_datetime('order_purchase_timestamp') }} AS order_purchase_timestamp,
    {{ safe_datetime('order_approved_at') }} AS order_approved_at,
    {{ safe_datetime('order_delivered_carrier_date') }} AS order_delivered_carrier_date,
    {{ safe_datetime('order_delivered_customer_date') }} AS order_delivered_customer_date,
    {{ safe_datetime('order_estimated_delivery_date') }} AS order_estimated_delivery_date
FROM {{ source('olist','orders')}}