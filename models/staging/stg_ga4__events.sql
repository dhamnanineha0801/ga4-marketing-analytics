with source as (

    select *
    from {{ source('ga4', 'events') }}
    where _table_suffix between '{{ var("start_date") }}' and '{{ var("end_date") }}'

),

flattened as (

    select
        parse_date('%Y%m%d', event_date) as event_date,
        timestamp_micros(event_timestamp) as event_at,
        event_name,
        user_pseudo_id,
        {{ event_param('ga_session_id', 'int_value') }} as ga_session_id,
        {{ event_param('source') }} as event_source,
        {{ event_param('medium') }} as event_medium,
        coalesce(
            {{ event_param('session_engaged') }},
            cast({{ event_param('session_engaged', 'int_value') }} as string)
        ) as session_engaged,
        traffic_source.source as first_user_source,
        traffic_source.medium as first_user_medium,
        device.category as device_category,
        geo.country as country,
        nullif(ecommerce.transaction_id, '(not set)') as transaction_id,
        ecommerce.purchase_revenue_in_usd as revenue_usd
    from source

)

select
    -- null when either part is missing; those rows are excluded from the marts
    concat(user_pseudo_id, '-', cast(ga_session_id as string)) as session_key,
    *
from flattened
