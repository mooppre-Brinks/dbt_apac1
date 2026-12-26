# ============================================================
# dbt run script -- APAC KTC Silver layer
# dbt:      C:\dbtenv\Scripts\dbt  (same install as dbt_global_bgs)
# Project:  C:\Users\NallPra.BRINKSGBL\dbt_apac
# Source:   DEV_BRINKS_DL_APAC.PHL_KTCDB  (bronze, loaded by IICS)
# Target:   DEV_BRINKS_SL_APAC.PHL_KTCDB  (silver, written by dbt)
# ============================================================
# Run this from PowerShell:
#   cd "C:\Users\NallPra.BRINKSGBL\dbt_apac"
#   .\run_dbt.ps1
# ============================================================

# -- Snowflake connection (silver_dev target) --
$env:APAC_SNOWFLAKE_ACCOUNT    = "aia19692.us-east-1"
$env:APAC_SL_SNOWFLAKE_USER    = "SVC_IICS_BRINKS_SL_APAC_ETL_DEV"
# NOTE: F_DEV_ETL_BRINKS_SL_APAC_ROLE doesn't exist yet -- using Bronze role until
# the Silver ETL functional role is provisioned by Snowflake admin.
# Bronze role has SELECT on DEV_BRINKS_DL_APAC (source) and CREATE on DEV_BRINKS_SL_APAC (target).
$env:APAC_SNOWFLAKE_ROLE       = "F_DEV_ETL_BRINKS_DL_APAC_ROLE"
$env:APAC_SL_SNOWFLAKE_DATABASE= "DEV_BRINKS_SL_APAC"
$env:APAC_SNOWFLAKE_WAREHOUSE  = "IICS_DEV_BRINKS_APAC_WH"
$env:APAC_SNOWFLAKE_SCHEMA     = "PHL_KTCDB"
$env:APAC_SL_PRIVATE_KEY       = "C:\dbt_profiles\SVC_IICS_BRINKS_SL_APAC_ETL_DEV.p8"
$env:APAC_SL_PRIVATE_PHRASE    = 'T^$SK5D#X!uHV*'

# -- dbt paths --
$env:DBT_PROFILES_DIR = "C:\dbt\dbt_profiles"
$dbt     = "dbt.exe"
$project = "C:\dbt\dbt_apac1"

Write-Host "=== dbt run -- APAC KTC Silver ===" -ForegroundColor Cyan

# Install / update packages (run once, or when packages.yml changes)
#& $dbt deps --project-dir $project --profiles-dir $env:DBT_PROFILES_DIR

# Run Silver models only (Gold layer targets DEV_BRINKS_REPORTING which needs a separate role)
# --select "silver" excludes gold models so dbt never tries to enumerate DEV_BRINKS_REPORTING
& $dbt test `
    --project-dir $project `
    --profiles-dir $env:DBT_PROFILES_DIR `
    --target silver_dev `
    --select "silver"

Write-Host ""
Write-Host "=== Done ===" -ForegroundColor Green
