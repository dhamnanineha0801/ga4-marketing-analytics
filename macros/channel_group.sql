{% macro channel_group(source, medium) -%}
case
  when {{ source }} is null and {{ medium }} is null then 'Unassigned'
  when {{ source }} = '(direct)' then 'Direct'
  when {{ medium }} in ('cpc', 'ppc', 'paid') then 'Paid Search'
  when {{ medium }} = 'organic' then 'Organic Search'
  when {{ medium }} = 'email' then 'Email'
  when {{ medium }} = 'affiliate' then 'Affiliates'
  when {{ medium }} = 'referral' then 'Referral'
  else 'Other'
end
{%- endmacro %}
