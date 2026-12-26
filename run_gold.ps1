# ============================================================
# dbt run script -- APAC KTC Gold layer (Reporting)
# dbt:      C:\dbtenv\Scripts\dbt.exe
# Project:  C:\Users\NallPra.BRINKSGBL\dbt_apac
# Source:   DEV_BRINKS_SL_APAC.PHL_KTCDB  (silver, read by this run)
# Target:   DEV_BRINKS_REPORTING.SEMANTIC  (gold/reporting)
# ============================================================
# Run from PowerShell:
#   cd "C:\Users\NallPra.BRINKSGBL\dbt_apac"
#   .\run_gold.ps1
# ============================================================

# -- Snowflake connection (reporting_dev target) --
$env:RPT_SNOWFLAKE_ACCOUNT    = "aia19692.us-east-1"
$env:RPT_SNOWFLAKE_USER       = "SVC_IICS_BRINKS_REPORTING_DEV"
$env:RPT_SNOWFLAKE_ROLE       = "F_DEV_ETL_BRINKS_REPORTING_ROLE"
$env:RPT_SNOWFLAKE_DATABASE   = "DEV_BRINKS_REPORTING"
$env:RPT_SNOWFLAKE_WAREHOUSE  = "DEV_WH_ALL"
$env:RPT_SNOWFLAKE_SCHEMA     = "SEMANTIC"
$env:RPT_PRIVATE_KEY          = "C:\dbt_profiles\SVC_IICS_BRINKS_REPORTING_DEV.p8"
$env:RPT_PRIVATE_PHRASE       = "tinkyb-4tetfi-kyccoH"

# -- Silver source connection (needed so dbt can resolve ref() to silver) --
$env:APAC_SNOWFLAKE_ACCOUNT    = "aia19692.us-east-1"
$env:APAC_SL_SNOWFLAKE_USER    = "SVC_IICS_BRINKS_SL_APAC_ETL_DEV"
$env:APAC_SNOWFLAKE_ROLE       = "F_DEV_ETL_BRINKS_DL_APAC_ROLE"
$env:APAC_SL_SNOWFLAKE_DATABASE= "DEV_BRINKS_SL_APAC"
$env:APAC_SNOWFLAKE_WAREHOUSE  = "IICS_DEV_BRINKS_APAC_WH"
$env:APAC_SNOWFLAKE_SCHEMA     = "PHL_KTCDB"
$env:APAC_SL_PRIVATE_KEY       = "C:\dbt_profiles\SVC_IICS_BRINKS_SL_APAC_ETL_DEV.p8"
$env:APAC_SL_PRIVATE_PHRASE    = 'T^$SK5D#X!uHV*'   # single quotes required

$env:DBT_PROFILES_DIR = "C:\dbt_profiles"
$dbt                  = "dbt.exe"
$project              = "C:\Users\NallPra.BRINKSGBL\dbt_apac"

Write-Host "=== dbt run -- APAC KTC Gold (Reporting) ===" -ForegroundColor Cyan

& $dbt run `
    --project-dir $project `
    --profiles-dir $env:DBT_PROFILES_DIR `
    --target reporting_dev `
    --select "gold.*"

Write-Host ""
Write-Host "=== Done ===" -ForegroundColor Green
