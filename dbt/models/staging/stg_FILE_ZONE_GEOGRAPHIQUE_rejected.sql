
{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

SELECT
    {{ dbt_utils.generate_surrogate_key([
        'code_commune_postal',
        'postal_commune_name',
        'code_postal',
        'full_commune_name',
        'code_department',
        'department_name',
        'code_region',
        'region_name',
        'rn'
    ]) }} AS rejection_id,

    code_commune_postal,
    postal_commune_name,
    code_postal,
    full_commune_name,
    code_department,
    department_name,
    code_region,
    region_name,

    CONVERT_TIMEZONE(
        'Europe/Paris',
        CURRENT_TIMESTAMP()
    ) AS rejected_at,

    CASE
        WHEN code_commune_postal IS NULL
            THEN 'missing_commune_postal_code'

        WHEN postal_commune_name IS NULL
            THEN 'missing_commune_postal_name'

        WHEN code_postal IS NULL
            THEN 'missing_postal_code'

        WHEN full_commune_name IS NULL
            THEN 'missing_commune_full_name'

        WHEN code_department IS NULL
            THEN 'missing_department_code'

        WHEN department_name IS NULL
            THEN 'missing_department_name'

        WHEN code_region IS NULL
            THEN 'missing_region_code'

        WHEN region_name IS NULL
            THEN 'missing_region_name'

        WHEN rn > 1
            THEN 'duplicate_commune_postal_pair'

    END AS rejected_reason

FROM {{ ref('_stg_FILE_ZONE_GEOGRAPHIQUE_deduplicated') }}

WHERE
    code_commune_postal IS NULL
    OR postal_commune_name IS NULL
    OR code_postal IS NULL
    OR full_commune_name IS NULL
    OR code_department IS NULL
    OR department_name IS NULL
    OR code_region IS NULL
    OR region_name IS NULL
    OR rn > 1
