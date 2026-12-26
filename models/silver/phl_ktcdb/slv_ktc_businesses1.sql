-- Silver: BUSINESSES — full reload. 10 rows.
SELECT
    BUSINESS_ID,
    DISPLAYID,
    BUSINESSNAME,
    ADDITIONALINFO,
    {{ silver_metadata("BUSINESS_ID::VARCHAR",
    ['BUSINESS_ID', 'BUSINESSNAME']
) }}
FROM {{ source('ktc_bronze', 'BUSINESSES') }}
