# Run once to install dbt packages (dbt-utils).
# cd "C:\Users\NallPra.BRINKSGBL\dbt_apac"
# .\deps.ps1
# pip install dbt-core==1.12.8
# pip install dbt-snowflake==1.12.6


$dbt     = "dbt.exe"
$project = "C:\dbt\dbt_apac1"
$profile_dir = "C:\dbt\dbt_profiles"

& $dbt deps --project-dir $project --profiles-dir "C:\dbt\dbt_profiles"

