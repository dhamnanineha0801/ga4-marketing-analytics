-- grain: one row per session_date, session_channel, first_user_channel, device_category
with orders as (

    -- aggregate to session level first, so the join cannot multiply sessions
    select
        session_key,
        count(*) as orders,
        sum(revenue_usd) as revenue_usd
    from {{ ref('fct_orders') }}
    group by session_key

)

select
    s.session_date,
    s.session_channel,
    s.first_user_channel,
    s.device_category,
    count(*) as sessions,
    sum(s.is_engaged) as engaged_sessions,
    sum(s.has_view_item) as sessions_view_item,
    sum(s.has_add_to_cart) as sessions_add_to_cart,
    sum(s.has_begin_checkout) as sessions_begin_checkout,
    sum(s.has_purchase) as sessions_purchase,
    coalesce(sum(o.orders), 0) as orders,
    coalesce(sum(o.revenue_usd), 0) as revenue_usd
from {{ ref('fct_sessions') }} as s
left join orders as o
    on s.session_key = o.session_key
-- keep all devices here; filter by device in Power BI
group by 1, 2, 3, 4
