with shopify_orders_source as(
select *
from {{ source('raw_shopify_orders','raw_shopify_orders') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

shopify_orders_renamed as(
select 
user_id as store_user_id,
order_id,
email,
order_date,
total_amount as total_order_amount,
currency
from shopify_orders_source
where financial_status = 'paid'
)

select * from shopify_orders_renamed