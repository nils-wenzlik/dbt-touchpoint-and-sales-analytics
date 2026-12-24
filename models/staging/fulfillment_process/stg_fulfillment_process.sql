with fulfillment_process_source as(
select *
from {{ source('raw_fulfillment_process','raw_fulfillment_process') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

fulfillment_process_renamed as(
select 
fulfillment_id,
dispatched_at as shipping_handover_time,
order_id, warehouse_id, order_received_at, picked_at, packed_at




from fulfillment_process_source
)

select * from fulfillment_process_renamed