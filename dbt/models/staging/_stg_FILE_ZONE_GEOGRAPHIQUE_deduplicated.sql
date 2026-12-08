
WITH cleaned_file_zone_geographique AS
(
    SELECT

        -- Code commune postal
        LPAD(
            NULLIF(TRIM(TO_VARCHAR(code_commune_postal)), ''),
            5,
            '0'
        ) AS code_commune_postal,

        -- Nom commune postal
        NULLIF(
            TRIM(
                REGEXP_REPLACE(
                    INITCAP(nom_commune_postal),
                    '\\s+',
                    ' '
                )
            ),
            ''
        ) AS postal_commune_name,

        -- Code postal
        LPAD(
            NULLIF(TRIM(TO_VARCHAR(code_postal)), ''),
            5,
            '0'
        ) AS code_postal,

        -- Nom complet de la commune
        NULLIF(
            TRIM(
                REGEXP_REPLACE(
                    INITCAP(nom_commune_complet),
                    '\\s+',
                    ' '
                )
            ),
            ''
        ) AS full_commune_name,

        -- Code département
        CASE
            WHEN NULLIF(TRIM(TO_VARCHAR(code_departement)), '') IS NULL
                THEN NULL

            WHEN LENGTH(TRIM(TO_VARCHAR(code_departement))) = 1
                THEN LPAD(TRIM(TO_VARCHAR(code_departement)), 2, '0')

            ELSE TRIM(TO_VARCHAR(code_departement))
        END AS code_department,

        -- Nom département
        NULLIF(
            TRIM(
                REGEXP_REPLACE(
                    INITCAP(nom_departement),
                    '\\s+',
                    ' '
                )
            ),
            ''
        ) AS department_name,

        -- Code région
        CASE
            WHEN NULLIF(TRIM(TO_VARCHAR(code_region)), '') IS NULL
                THEN NULL

            WHEN LENGTH(TRIM(TO_VARCHAR(code_region))) = 1
                THEN LPAD(TRIM(TO_VARCHAR(code_region)), 2, '0')

            ELSE TRIM(TO_VARCHAR(code_region))
        END AS code_region,

        -- Nom région
        NULLIF(
            TRIM(
                REGEXP_REPLACE(
                    INITCAP(nom_region),
                    '\\s+',
                    ' '
                )
            ),
            ''
        ) AS region_name

    FROM {{ ref('FILE_ZONE_GEOGRAPHIQUE') }}
)

SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY code_commune_postal, code_postal
        ORDER BY
            postal_commune_name,
            full_commune_name
    ) AS rn

FROM cleaned_file_zone_geographique
