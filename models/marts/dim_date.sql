select
    date_day,
    extract(year from date_day) as year_number,
    extract(month from date_day) as month_number,
    format_date('%Y-%m', date_day) as year_month,
    date_trunc(date_day, week(monday)) as week_start,
    format_date('%A', date_day) as day_name
from unnest(generate_date_array(
    parse_date('%Y%m%d', '{{ var("start_date") }}'),
    parse_date('%Y%m%d', '{{ var("end_date") }}')
)) as date_day
