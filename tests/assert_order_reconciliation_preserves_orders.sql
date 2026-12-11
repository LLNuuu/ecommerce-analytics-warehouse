SELECT
a.order_id
from {{ ref('stg_orders')}} as a
LEFT JOIN {{ref('order_reconciliation')}} as r
on a.order_id = r.order_id
where r.order_id is null