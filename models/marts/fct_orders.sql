-- one row per transaction; the first purchase event wins when GA4 sends duplicates
select
    transaction_id,
    session_key,
    event_date as order_date,
    event_at as ordered_at,
    coalesce(revenue_usd, 0) as revenue_usd
from {{ ref('stg_ga4__events') }}
where event_name = 'purchase'
  and transaction_id is not null
  and session_key is not null
qualify row_number() over (
    partition by transaction_id
    order by event_at, revenue_usd desc
) = 1
