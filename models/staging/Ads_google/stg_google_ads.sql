with google_source as(
select *
from {{ source('raw_google_ads','raw_google_ads') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

google_renamed as(
select 
campaign_id,
campaign_name,
date as campaign_date,
spend as ad_spend
from google_source
)

select * from google_renamed