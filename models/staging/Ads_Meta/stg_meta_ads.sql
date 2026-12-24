with meta_source as(
select *
from {{ source('raw_meta_ads','raw_meta_ads') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

meta_renamed as(
select 
campaign_id,
campaign_name,
date as campaign_date,
spend as ad_spend
from meta_source
)

select * from meta_renamed