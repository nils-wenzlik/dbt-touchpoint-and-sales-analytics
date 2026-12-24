with dhl_shipments_source as(
select *
from {{ source('raw_dhl_shipments','raw_dhl_shipments') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

dhl_shipments_renamed as(
select 
tracking_number,
order_id,
handover_time as shipping_handover_time,
delivered_at,
delivery_status,
COALESCE(handover_time,delivered_at) AS delivered_at,
delivery_status,
shipping_cost


from dhl_shipments_source
)

select * from dhl_shipments_renamed