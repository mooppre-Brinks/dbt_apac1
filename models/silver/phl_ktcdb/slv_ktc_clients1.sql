-- Silver: CLIENTS — full reload. ~1.8K ATM/KTC device records.
-- Adds IS_ACTIVE and IS_DELETED derived flags.
SELECT
    CLIENT_ID,
    KTCGUID,
    CONNECTABLE,
    NETWORKADDRESS,
    CLIENTNAME,
    DETAILSUNKNOWN,
    LATITUDE,
    LONGITUDE,
    TIMEZONE,
    COMMENTS,
    CLIENTTYPE,
    GRIDPOSITION,
    BUSINESS_ID,
    BRANCH_ID,
    HARDWARETYPE_ID,
    OWNER_ID,
    DELETELATER,
    ACTIVE,
    SUBNET,
    LEVEL1_REGION_ID,
    LEVEL2_REGION_ID,
    LEVEL3_REGION_ID,
    LEVEL4_REGION_ID,
    LEVEL5_REGION_ID,
    DELETED_TIMESTAMP,
    -- SALT and AUTHHASH (device authentication material) are deliberately NOT carried into Silver.
    HYPERVISOR_ACTIVE,
    MERGETO_CLIENT_ID,
    FEATURE_FLAGS,
    -- Derived flags
    CASE WHEN ACTIVE = TRUE THEN 'Y' ELSE 'N' END      AS IS_ACTIVE,
    CASE WHEN DELETED_TIMESTAMP IS NOT NULL THEN 'Y'
         WHEN DELETELATER = TRUE THEN 'Y'
         ELSE 'N' END                                   AS IS_DELETED,
    {{ silver_metadata("CLIENT_ID::VARCHAR",
    ['CLIENT_ID', 'CLIENTNAME']
) }}
FROM {{ source('ktc_bronze', 'CLIENTS') }}
