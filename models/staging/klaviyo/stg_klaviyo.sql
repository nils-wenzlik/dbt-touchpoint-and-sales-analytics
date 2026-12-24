with klaviyo_events_source as(
select *
from {{ source('raw_klaviyo_events','raw_klaviyo_events') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

 klaviyo_events_renamed as(
select 
event_id as email_event_id, 
campaign_name as email_campaign,
email, 
event_name as email_engagement_status, 
timestamp


from  klaviyo_events_source
)

select * from  klaviyo_events_renamed