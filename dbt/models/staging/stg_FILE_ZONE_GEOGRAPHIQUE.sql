
SELECT
    code_commune_postal,
    postal_commune_name,
    code_postal,
    full_commune_name,
    code_department,
    department_name,
    code_region,
    region_name

FROM {{ ref('_stg_FILE_ZONE_GEOGRAPHIQUE_deduplicated') }}

WHERE
    code_commune_postal IS NOT NULL
    AND postal_commune_name IS NOT NULL
    AND code_postal IS NOT NULL
    AND full_commune_name IS NOT NULL
    AND code_department IS NOT NULL
    AND department_name IS NOT NULL
    AND code_region IS NOT NULL
    AND region_name IS NOT NULL
    AND rn = 1
