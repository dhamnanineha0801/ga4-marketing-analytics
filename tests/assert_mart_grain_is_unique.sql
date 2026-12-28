select session_date, session_channel, first_user_channel, device_category, count(*) as n
from {{ ref('mart_channel_daily') }}
group by 1, 2, 3, 4
having count(*) > 1
