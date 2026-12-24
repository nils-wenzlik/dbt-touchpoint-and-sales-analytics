
select *
from {{ source('raw_appointments','raw_appointments') }}
--also die sql datei bezieht sich auf die sources datei das erste ist unter sources der name ist feld 1, das 2. ist unter tables der name
