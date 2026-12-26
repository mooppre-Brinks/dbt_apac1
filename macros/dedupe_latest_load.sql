{#
  Deduplicates rows to the latest load per natural key using
  QUALIFY + ROW_NUMBER(). Used in silver models when the bronze source
  can re-deliver the same natural key across multiple load batches.

  Usage:
    {{ dedupe_latest_load(
        relation=source('ktc_bronze', 'CLIENTS'),
        partition_by="CLIENT_ID",
        order_by="ADDEDTIME DESC NULLS LAST"
    ) }}
#}
{% macro dedupe_latest_load(relation, partition_by, order_by) %}
select *
from {{ relation }}
qualify row_number() over (
    partition by {{ partition_by }}
    order by {{ order_by }}
) = 1
{% endmacro %}
