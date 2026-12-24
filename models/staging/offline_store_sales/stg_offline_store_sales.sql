with offline_store_sales_source as(
select *
from {{ source('raw_offline_store_sales','raw_offline_store_sales') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

offline_store_sales_renamed as(
select 
cashier_employee_id as employee_id,
customer_email as email,
sale_time as order_time,
total_amount as total_order_amount,
payment_method,
receipt_id, store_name




from offline_store_sales_source
)

select * from offline_store_sales_renamed