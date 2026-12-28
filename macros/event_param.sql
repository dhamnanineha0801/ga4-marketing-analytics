{% macro event_param(key, type='string_value') -%}
(select p.value.{{ type }} from unnest(event_params) as p where p.key = '{{ key }}' limit 1)
{%- endmacro %}
