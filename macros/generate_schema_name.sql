{#
  Overrides dbt's default schema-name concatenation so models land in
  clean standalone schema names (e.g. PHL_KTCDB) rather than the dbt
  default of <target_schema>_<custom_schema> (e.g. PHL_KTCDB_PHL_KTCDB).
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
