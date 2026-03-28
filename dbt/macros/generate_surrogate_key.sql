{% macro generate_surrogate_key(field_list) %}

  {# Generates a deterministic MD5 surrogate key from a list of column names #}
  {# Null-safe: replaces nulls with a placeholder before hashing             #}

  {% if varargs.length > 0 %}
    {%- set field_list = varargs -%}
  {% endif %}

  md5(
    concat_ws(
      '||',
      {% for field in field_list %}
        coalesce(cast({{ field }} as varchar), '___NULL___')
        {%- if not loop.last -%},{%- endif %}
      {% endfor %}
    )
  )

{% endmacro %}
