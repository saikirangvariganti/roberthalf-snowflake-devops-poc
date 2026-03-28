{% macro set_query_tag(tag) %}
  {# Sets Snowflake QUERY_TAG for observability and cost attribution #}
  {% if execute %}
    {% set query_tag = tag ~ '_' ~ invocation_id[:8] %}
    {{ log("Setting QUERY_TAG to: " ~ query_tag, info=true) }}
    {% do run_query("ALTER SESSION SET QUERY_TAG = '" ~ query_tag ~ "'") %}
  {% endif %}
{% endmacro %}


{% macro get_column_names(relation) %}
  {# Returns a list of column names for a given relation #}
  {% set cols = adapter.get_columns_in_relation(relation) %}
  {% set col_names = [] %}
  {% for col in cols %}
    {% do col_names.append(col.name) %}
  {% endfor %}
  {{ return(col_names) }}
{% endmacro %}


{% macro create_udfs() %}
  {#
    Creates project-wide Snowflake UDFs.
    Called via on-run-start hook or manually.
  #}

  -- UDF: clean_phone_number
  CREATE OR REPLACE FUNCTION {{ target.database }}.{{ target.schema }}.clean_phone_number(raw_phone VARCHAR)
  RETURNS VARCHAR
  LANGUAGE SQL
  AS $$
    REGEXP_REPLACE(raw_phone, '[^0-9+]', '')
  $$;

  -- UDF: fiscal_quarter
  CREATE OR REPLACE FUNCTION {{ target.database }}.{{ target.schema }}.fiscal_quarter(dt DATE, fiscal_year_start_month INT DEFAULT 4)
  RETURNS VARCHAR
  LANGUAGE SQL
  AS $$
    'FY' || YEAR(DATEADD('month', -(fiscal_year_start_month - 1), dt))
    || '-Q' || CEIL(MONTH(DATEADD('month', -(fiscal_year_start_month - 1), dt)) / 3.0)::INT
  $$;

{% endmacro %}


{% macro log_dbt_run_metadata() %}
  {# Inserts run metadata into an audit log table #}
  {% if execute %}
    INSERT INTO {{ target.database }}.{{ target.schema }}.dbt_run_log
      (run_id, run_started_at, target_name, dbt_version, models_count)
    VALUES (
      '{{ invocation_id }}',
      '{{ run_started_at }}',
      '{{ target.name }}',
      '{{ dbt_version }}',
      {{ results | length }}
    );
  {% endif %}
{% endmacro %}
