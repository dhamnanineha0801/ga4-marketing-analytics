{{ config(severity='warn') }}
-- purchase events left out of fct_orders because an ID is missing
select event_at, session_key, transaction_id, revenue_usd
from {{ ref('stg_ga4__events') }}
where event_name = 'purchase'
  and (transaction_id is null or session_key is null)
