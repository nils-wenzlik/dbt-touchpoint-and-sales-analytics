with employees_source as(
select *
from {{ source('raw_employees','raw_employees') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
),

employees_renamed as(
select 
employee_id,
full_name,department,
role,hired_at


from employees_source
)

select * from employees_renamed