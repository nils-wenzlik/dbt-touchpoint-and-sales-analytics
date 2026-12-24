with b2b_orders_source as(
select *
from {{ source('raw_b2b_orders','raw_b2b_orders') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

b2b_orders_renamed as(
select 
b2b_order_id,
lead_id,
company_name,
account_manager_id as employee_id,
contract_date,
contract_value_eur as total_order_amount,
fulfillment_status




from b2b_orders_source
)

select * from b2b_orders_renamed