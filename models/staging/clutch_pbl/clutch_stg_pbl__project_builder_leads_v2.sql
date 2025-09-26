{{
    config(
        materialized='incremental',
        schema='clutch_staging',
        unique_key='order_id',
        on_schema_change='append_new_columns',
        partition_by={
            "field": "conversion_event_date",
            "data_type": "date",
            "granularity": "day"
        },
        cluster_by=['status', 'order_id']
    )
}}

with
    source as (
        select *
        from {{ source('clutch_to_grit', 'project_builder_leads') }}
        {% if is_incremental() %}
            where date(updated_time) >= date_sub(current_date(), interval 2 day)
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
                when lead_qualification = 'Not qualified'
                then false
                else null  -- NULL when not evaluated yet
            end as is_qualified,

            -- Timestamps
            conversion_event_time,
            date(conversion_event_time) as conversion_event_date,
            updated_time,
            date(updated_time) as updated_date,

            -- Attribution fields
            case when trim(gclid) = '' then null else trim(gclid) end as gclid,
            case when trim(gclid) != '' then true else false end as has_gclid,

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
    )

select *
from with_prev_lead_time