{{
    config(
        materialized='incremental',
        schema='clutch_staging',
        unique_key='order_id',
        on_schema_change='append_new_columns',
        partition_by={
            "field": "conversion_event_date_ny",
            "data_type": "date",
            "granularity": "day"
        },
        cluster_by=['status', 'order_id'],
    )
}}

with
    source as (
        select *
        from {{ source('clutch_to_grit', 'project_builder_leads') }}
        {% if is_incremental() %}
            where date(updated_time) >= date_sub(current_date(), interval 30 day)
            and gclid <> '123abc456jkl' -- This is a test gclid that we use to filter out test leads
        {% endif %}
    ),

    renamed as (
        select
            -- Primary identifier
            order_id,

            -- Lead information
            status,
            lead_qualification,
            case
                when lead_qualification in ('Low', 'Medium', 'High')
                    then true
                when triage_status = 'rejected'
                    then false
                when lead_qualification = 'Not qualified'
                    and triage_status = 'approved'
                    then false
                else null  -- NULL when not evaluated yet
            end as is_qualified,
            case
                when trim(triage_status) = '' then null else trim(triage_status)
            end as triage_status,
            case
                when trim(triage_status) != '' then true else false
            end as has_triage_status,

            -- Timestamps (UTC - original)
            conversion_event_time,
            date(conversion_event_time) as conversion_event_date,
            extract(hour from conversion_event_time) as conversion_event_hour,
            concat(
                cast(date(conversion_event_time) as string),
                '_',
                lpad(cast(extract(hour from conversion_event_time) as string), 2, '0')
            ) as conversion_event_date_hour,
            
            -- Timestamps (America/New_York)
            datetime(conversion_event_time, 'America/New_York') as conversion_event_time_ny,
            date(datetime(conversion_event_time, 'America/New_York')) as conversion_event_date_ny,
            extract(hour from datetime(conversion_event_time, 'America/New_York')) as conversion_event_hour_ny,
            concat(
                cast(date(datetime(conversion_event_time, 'America/New_York')) as string),
                '_',
                lpad(cast(extract(hour from datetime(conversion_event_time, 'America/New_York')) as string), 2, '0')
            ) as conversion_event_date_hour_ny,
            
            -- Updated timestamps (UTC)
            updated_time,
            date(updated_time) as updated_date,
            
            -- Updated timestamps (America/New_York)
            datetime(updated_time, 'America/New_York') as updated_time_ny,
            date(datetime(updated_time, 'America/New_York')) as updated_date_ny,

            -- Attribution fields
            case when trim(gclid) = '' then null else trim(gclid) end as gclid,
            case when trim(gclid) != '' then true else false end as has_gclid,
            case when trim(gbraid) = '' then null else trim(gbraid) end as gbraid,
            case when trim(gbraid) != '' then true else false end as has_gbraid,
            case when trim(wbraid) = '' then null else trim(wbraid) end as wbraid,
            case when trim(wbraid) != '' then true else false end as has_wbraid,

            -- Conversion value
            conversion_value,

            -- Service line
            case when trim(main_service_line) = '' then null else trim(main_service_line) end as main_service_line,
            case when trim(main_service_line) != '' then true else false end as has_service_line,

            -- Answer fields
            case when trim(answer_business_goal) = '' then null else trim(answer_business_goal) end as answer_business_goal,
            case when trim(answer_business_goal) != '' then true else false end as has_business_goal,
            case when trim(answer_budget) = '' then null else trim(answer_budget) end as answer_budget,
            case when trim(answer_budget) != '' then true else false end as has_budget,
            case when trim(answer_company_size) = '' then null else trim(answer_company_size) end as answer_company_size,
            case when trim(answer_company_size) != '' then true else false end as has_company_size,
            case when trim(answer_location_preference) = '' then null else trim(answer_location_preference) end as answer_location_preference,
            case when trim(answer_location_preference) != '' then true else false end as has_location_preference,

            -- Hashed PII
            case
                when trim(hashed_email) = '' then null else hashed_email
            end as hashed_email,
            case when trim(hashed_email) != '' then true else false end as has_email,
            case
                when trim(hashed_phone) = '' then null else hashed_phone
            end as hashed_phone,
            case when trim(hashed_phone) != '' then true else false end as has_phone,

            -- Derived metrics
            timestamp_diff(
                updated_time, conversion_event_time, minute
            ) as minutes_to_latest_update,

            -- Metadata
            current_timestamp() as _dbt_loaded_at

        from source
    ),

    with_prev_lead_time as (
        select
            *,
            -- Calculate minutes since previous lead
            -- Uses lag() to get the previous conversion_event_time when ordered by
            -- conversion_event_time
            -- The most recent lead (latest conversion_event_time) will have NULL
            timestamp_diff(
                conversion_event_time,
                lag(conversion_event_time) over (order by conversion_event_time),
                minute
            ) as prev_lead_minutes
        from renamed
    ),
    
    final as (
        select
            *,
            
            -- Additional date dimensions from dim_calendar pattern
            -- Based on conversion_event_date for consistency
            extract(year from conversion_event_date) as conversion_year,
            extract(month from conversion_event_date) as conversion_month,
            extract(quarter from conversion_event_date) as conversion_quarter,
            extract(day from conversion_event_date) as conversion_day_of_month,
            extract(dayofweek from conversion_event_date) as conversion_day_of_week,
            
            -- Formatted date strings
            format_date('%Y%m', conversion_event_date) as conversion_year_month,
            format_date('%G%V', conversion_event_date) as conversion_year_week,
            concat(extract(year from conversion_event_date), 'Q', extract(quarter from conversion_event_date)) as conversion_year_quarter,
            
            -- Week dates
            date_trunc(conversion_event_date, week(monday)) as conversion_week_start_mon,
            date_trunc(conversion_event_date, week(sunday)) as conversion_week_start_sun,
            
            -- Month dates
            date_trunc(conversion_event_date, month) as conversion_month_start_date,
            last_day(conversion_event_date) as conversion_month_end_date,
            
            -- Month flags
            case when extract(day from conversion_event_date) = 1 then true else false end as is_conversion_month_start,
            case when conversion_event_date = last_day(conversion_event_date) then true else false end as is_conversion_month_end,
            
            -- Days in month
            extract(day from last_day(conversion_event_date)) as conversion_days_in_month,
            
            -- Remaining days in month (including current day)
            extract(day from last_day(conversion_event_date)) - extract(day from conversion_event_date) + 1 as conversion_remaining_days_in_month
            
        from with_prev_lead_time
    )

select *
from final