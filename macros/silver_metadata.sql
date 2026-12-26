{#
  Emits the 9 standard ETL / traceability metadata columns on every silver table.

  Parameters:
    pk_columns    - SQL expression used as input to MD5() for the MD5_KEY column.
                    e.g. "CLIENT_ID::VARCHAR || '|' || COMPONENT_ID::VARCHAR"

    dq_key_cols   - (optional) List of column names to check for NULLs.
                    Drives DATAQUALITY_SCORE, DATAQUALITY_ERROR_MESSAGE, IS_VALID.
                    Default: [] (empty = score 1, IS_VALID Y, no error message).

  Scoring rules:
    All dq_key_cols NOT NULL  →  DATAQUALITY_SCORE = 1,   IS_VALID = 'Y'
    Some dq_key_cols NULL     →  DATAQUALITY_SCORE = 0.5, IS_VALID = 'Y'
    All  dq_key_cols NULL     →  DATAQUALITY_SCORE = 0,   IS_VALID = 'N'
    No   dq_key_cols provided →  DATAQUALITY_SCORE = 1,   IS_VALID = 'Y'

  BATCH_ID:
    Set to TO_NUMBER(TO_VARCHAR(CURRENT_TIMESTAMP(),'YYYYMMDDHH24MISS'))
    giving a 14-digit integer that is unique per second and human-readable
    (e.g. 20260922185500). Consistent within a single SQL statement.

  Incremental merge note:
    CREATED_BY and CREATED_DATE must be excluded from merge_update_columns
    so their original first-insert values survive subsequent incremental runs.
    Only UPDATED_BY and UPDATED_DATE should be refreshed on match.
#}
{% macro silver_metadata(pk_columns, dq_key_cols=[]) %}

{#-- Build a null-count expression once so we don't repeat it --#}
{% if dq_key_cols | length > 0 %}
{% set null_count %}(
    {% for col in dq_key_cols %}
    CASE WHEN {{ col }} IS NULL THEN 1 ELSE 0 END{% if not loop.last %} + {% endif %}

    {% endfor %}
){% endset %}

{% set total = dq_key_cols | length %}

TO_NUMBER(TO_VARCHAR(CURRENT_TIMESTAMP(), 'YYYYMMDDHH24MISS'))  AS BATCH_ID,

CASE
    WHEN {{ null_count }} = 0          THEN 1
    WHEN {{ null_count }} < {{ total }} THEN 0.5
    ELSE 0
END::NUMBER(10,0)                                               AS DATAQUALITY_SCORE,

NULLIF(TRIM(
    {% for col in dq_key_cols %}
    CASE WHEN {{ col }} IS NULL THEN '{{ col }} is NULL; ' ELSE '' END
    {% if not loop.last %} || {% endif %}

    {% endfor %}
), '')::VARCHAR(500)                                            AS DATAQUALITY_ERROR_MESSAGE,

CASE
    WHEN {{ null_count }} < {{ total }} THEN 'Y'
    ELSE 'N'
END::VARCHAR(50)                                                AS IS_VALID,

{% else %}
{#-- No key columns provided: default to fully valid --#}
TO_NUMBER(TO_VARCHAR(CURRENT_TIMESTAMP(), 'YYYYMMDDHH24MISS'))  AS BATCH_ID,
1::NUMBER(10,0)                                                 AS DATAQUALITY_SCORE,
NULL::VARCHAR(500)                                              AS DATAQUALITY_ERROR_MESSAGE,
'Y'::VARCHAR(50)                                                AS IS_VALID,
{% endif %}

MD5({{ pk_columns }})::VARCHAR(50)                              AS MD5_KEY,
CURRENT_USER()::VARCHAR(50)                                     AS CREATED_BY,
CURRENT_TIMESTAMP()::TIMESTAMP_NTZ(9)                           AS CREATED_DATE,
CURRENT_USER()::VARCHAR(50)                                     AS UPDATED_BY,
CURRENT_TIMESTAMP()::TIMESTAMP_NTZ(9)                           AS UPDATED_DATE
{% endmacro %}
