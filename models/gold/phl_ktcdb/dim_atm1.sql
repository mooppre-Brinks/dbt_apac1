-- Gold: dim_atm — ATM/device dimension for PHL KTC.
-- Joins clients, businesses, 5-level regions, and pre-configuration.
-- Extracts TerminalType, BranchName, SiteType, and threshold values from the
-- CONFIGINFO XML column using LATERAL FLATTEN + conditional MAX aggregation.
-- (Snowflake does not support correlated subqueries inside TABLE(FLATTEN())).
-- Filter: active, non-deleted, business_id = 3 (Security Bank Corporation).

WITH config_extracted AS (
    -- Flatten all <PreConfigInfo Name="..."> elements in one pass per node.
    -- Each row in FLATTEN is one XML element; we pivot with MAX(CASE WHEN ...) .
    SELECT
        PC.NODENAME,
        MAX(CASE WHEN f.value:"@Name"::VARCHAR = 'TerminalType'        THEN f.value:"$"::VARCHAR END) AS TERMINAL_TYPE,
        MAX(CASE WHEN f.value:"@Name"::VARCHAR = 'BRANCHNAME'          THEN f.value:"$"::VARCHAR END) AS BRANCH_NAME,
        MAX(CASE WHEN f.value:"@Name"::VARCHAR = 'SiteType'            THEN f.value:"$"::VARCHAR END) AS SITE_TYPE,
        MAX(CASE WHEN f.value:"@Name"::VARCHAR = 'WithdrawalThreshold'  THEN f.value:"$"::VARCHAR END) AS WITHDRAWAL_THRESHOLD,
        MAX(CASE WHEN f.value:"@Name"::VARCHAR = 'DepositThreshold'    THEN f.value:"$"::VARCHAR END) AS DEPOSIT_THRESHOLD
    FROM {{ ref('slv_ktc_preconfiguration1') }} PC,
         LATERAL FLATTEN(PARSE_XML(PC.CONFIGINFO):"$") f
    WHERE PC.CONFIGINFO IS NOT NULL
      AND PC.CONFIGINFO <> ''
    GROUP BY PC.NODENAME
)

SELECT
    C.CLIENT_ID,
    C.CLIENTNAME                            AS CLIENT_NAME,
    C.BUSINESS_ID,
    B.BUSINESSNAME                          AS BUSINESS_NAME,
    B.DISPLAYID                             AS BUSINESS_DISPLAY_ID,
    R1.REGIONNAME                           AS REGION_L1,
    R2.REGIONNAME                           AS REGION_L2,
    R3.REGIONNAME                           AS REGION_L3,
    R4.REGIONNAME                           AS REGION_L4,
    R5.REGIONNAME                           AS REGION_L5,
    PC.TERMINAL_TYPE,
    PC.BRANCH_NAME,
    PC.SITE_TYPE,
    PC.WITHDRAWAL_THRESHOLD,
    PC.DEPOSIT_THRESHOLD,
    C.IS_ACTIVE,
    C.IS_DELETED,
    C.LEVEL1_REGION_ID,
    C.LEVEL2_REGION_ID,
    C.LEVEL3_REGION_ID,
    C.LEVEL4_REGION_ID,
    C.LEVEL5_REGION_ID
FROM {{ ref('slv_ktc_clients1') }} C
INNER JOIN {{ ref('slv_ktc_businesses1') }} B
       ON C.BUSINESS_ID = B.BUSINESS_ID AND C.BUSINESS_ID = {{ var('ktc_business_id', 3) }}
LEFT  JOIN {{ ref('slv_ktc_regions1') }} R1 ON C.LEVEL1_REGION_ID = R1.REGION_ID
LEFT  JOIN {{ ref('slv_ktc_regions1') }} R2 ON C.LEVEL2_REGION_ID = R2.REGION_ID
LEFT  JOIN {{ ref('slv_ktc_regions1') }} R3 ON C.LEVEL3_REGION_ID = R3.REGION_ID
LEFT  JOIN {{ ref('slv_ktc_regions1') }} R4 ON C.LEVEL4_REGION_ID = R4.REGION_ID
LEFT  JOIN {{ ref('slv_ktc_regions1') }} R5 ON C.LEVEL5_REGION_ID = R5.REGION_ID
LEFT  JOIN config_extracted PC ON C.CLIENTNAME = PC.NODENAME
WHERE C.CLIENT_ID  > 0
  AND C.IS_ACTIVE  = 'Y'
  AND C.IS_DELETED = 'N'
