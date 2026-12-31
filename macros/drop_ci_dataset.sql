{% macro drop_ci_dataset() %}
  {% if target.name != 'ci' %}
    {{ exceptions.raise_compiler_error('drop_ci_dataset only runs against the ci target') }}
  {% endif %}
  {% do adapter.drop_schema(api.Relation.create(database=target.database, schema=target.schema)) %}
{% endmacro %}
