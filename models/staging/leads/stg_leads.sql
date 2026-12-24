with leads_source as(
select *
from {{ source('raw_leads','raw_leads') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

leads_renamed as(
select 
lead_id,
company_name,
contact_email as email,
lead_source, 
lead_score,
created_date



from leads_source
)

select * from leads_renamed