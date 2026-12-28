-- fails if the mart loses or multiplies sessions, orders or revenue
with mart as (
    select sum(sessions) as sessions, sum(orders) as orders, sum(revenue_usd) as revenue
    from {{ ref('mart_channel_daily') }}
),
facts as (
    select
        (select count(*) from {{ ref('fct_sessions') }}) as sessions,
        (select count(*) from {{ ref('fct_orders') }}) as orders,
        (select sum(revenue_usd) from {{ ref('fct_orders') }}) as revenue
)
select mart.*, facts.sessions as fact_sessions, facts.orders as fact_orders, facts.revenue as fact_revenue
from mart cross join facts
where mart.sessions != facts.sessions
   or mart.orders != facts.orders
   or abs(coalesce(mart.revenue, 0) - coalesce(facts.revenue, 0)) > 0.01
