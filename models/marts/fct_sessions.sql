{{ config(
    partition_by={'field': 'session_date', 'data_type': 'date'} if var('partition_tables') else none,
    cluster_by=['session_channel', 'device_category']
) }}

with sessions as (

    select
        session_key,
        min(event_date) as session_date,
        any_value(user_pseudo_id) as user_pseudo_id,
        -- first known source in the session, with source and medium from the same event
        array_agg(
            if(event_source is null and event_medium is null, null,
               struct(event_source as source, event_medium as medium))
            ignore nulls order by event_at limit 1
        )[safe_offset(0)] as session_traffic,
        array_agg(struct(first_user_source as source, first_user_medium as medium)
            order by event_at limit 1)[safe_offset(0)] as first_user_traffic,
        array_agg(device_category ignore nulls order by event_at limit 1)[safe_offset(0)] as device_category,
        array_agg(country ignore nulls order by event_at limit 1)[safe_offset(0)] as country,
        max(if(session_engaged = '1', 1, 0)) as is_engaged,
        max(if(event_name = 'view_item', 1, 0)) as has_view_item,
        max(if(event_name = 'add_to_cart', 1, 0)) as has_add_to_cart,
        max(if(event_name = 'begin_checkout', 1, 0)) as has_begin_checkout,
        max(if(event_name = 'purchase', 1, 0)) as has_purchase
    from {{ ref('stg_ga4__events') }}
    where session_key is not null
    group by session_key

)

select
    session_key,
    session_date,
    user_pseudo_id,
    {{ channel_group('session_traffic.source', 'session_traffic.medium') }} as session_channel,
    {{ channel_group('first_user_traffic.source', 'first_user_traffic.medium') }} as first_user_channel,
    coalesce(device_category, 'unknown') as device_category,
    coalesce(country, 'unknown') as country,
    is_engaged,
    has_view_item,
    has_add_to_cart,
    has_begin_checkout,
    has_purchase
from sessions
