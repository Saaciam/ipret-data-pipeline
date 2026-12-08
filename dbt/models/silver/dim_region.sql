with distint_category as(

Select distinct code_region, region_name
from {{ref('stg_FILE_ZONE_GEOGRAPHIQUE')}}
),
deduplicated_region as (
    select  code_region, region_name,
     row_number()over(partition by code_region order by region_name) as rn,

from distint_category
)
select  
    row_number()over(order by code_region) as id_dim_region,

    code_region as cd_region,
    region_name,
    1 as id_dim_country

from deduplicated_region
where rn=1