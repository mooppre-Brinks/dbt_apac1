{#
  Converts a UTC timestamp expression to the site's local time.

  The offset comes from the project var `local_utc_offset_hours` (default 8 = Philippines,
  which has no daylight saving). Override it in dbt_project.yml or with --vars when the same
  models are pointed at a site in another timezone, instead of editing every model.

  Usage:
    {{ utc_to_local('T.CREATIONTIME') }}            -- local timestamp
    {{ utc_to_local('T.CREATIONTIME') }}::DATE      -- local calendar date
#}
{% macro utc_to_local(ts_expr) -%}
    DATEADD('hour', {{ var('local_utc_offset_hours', 8) }}, {{ ts_expr }})
{%- endmacro %}
