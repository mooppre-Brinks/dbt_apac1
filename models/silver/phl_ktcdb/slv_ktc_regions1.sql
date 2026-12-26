-- Silver: REGIONS — full reload. 16 geographic region hierarchy rows.
SELECT
    REGION_ID,
    DISPLAYID,
    REGIONNAME,
    BUSINESS_ID,
    REGION_LEVEL,
    PARENT_REGION_ID,
    {{ silver_metadata("REGION_ID::VARCHAR",
    ['REGION_ID', 'REGIONNAME']
) }}
FROM {{ source('ktc_bronze', 'REGIONS') }}
