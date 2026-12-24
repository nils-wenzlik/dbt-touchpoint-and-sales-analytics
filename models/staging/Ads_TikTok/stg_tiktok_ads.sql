with tiktok_source as(
select *
from {{ source('raw_tiktok_ads','raw_tiktok_ads') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

tiktok_renamed as(
select 
campaign_id,
campaign_name,
date as campaign_date,
spend as ad_spend
from tiktok_source
)

select * from tiktok_renamed