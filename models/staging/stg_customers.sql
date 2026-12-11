SELECT 
customer_id,
TRIM(customer_unique_id) as customer_unique_id,
TRIM(customer_zip_code_prefix) as customer_zip_code_prefix,
TRIM(customer_city) as customer_city,
TRIM(customer_state) as customer_state
FROM
{{ source('olist','customers')}}