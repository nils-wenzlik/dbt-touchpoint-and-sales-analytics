with stape_touchpoints_source as(
select *
from {{ source('raw_stape_touchpoints','raw_stape_touchpoints') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

stape_touchpoints_renamed as(
select 

user_id as store_user_id,
email, 
event_timestamp, 
source

from stape_touchpoints_source
)

select * from stape_touchpoints_renamed