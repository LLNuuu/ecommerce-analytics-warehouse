SELECT
    customer_id,
    customer_state
FROM
    {{ref('stg_customers')}}