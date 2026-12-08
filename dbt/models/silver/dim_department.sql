with distint_department as(

Select distinct code_department, department_name, code_region
from {{ref('stg_FILE_ZONE_GEOGRAPHIQUE')}}
),
deduplicated_department as (
    select code_department, department_name, code_region,
     row_number()over(partition by code_department order by department_name) as rn,

from distint_department
)
select  
    row_number()over(order by code_region) as id_dim_department,

    code_department as cd_department,
    department_name,
    id_dim_region

from deduplicated_department d
    inner join {{ref('dim_region')}} r on d.code_region = r.cd_region
where rn=1