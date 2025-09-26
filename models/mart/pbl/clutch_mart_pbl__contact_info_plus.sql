{{ config(
    materialized='view',
    schema='clutch_mart',
    enabled=true
) }}

select
    -- Primary identifiers
    order_id,

    -- Lead information
    status,
    lead_qualification,
    is_qualified,
    triage_status,
    has_triage_status,

    -- Timestamps
    conversion_event_time,
    conversion_event_date,
    updated_time,
    updated_date,

    -- Attribution fields
    gclid,
    has_gclid,
    gbraid,
    has_gbraid,
    wbraid,
    has_wbraid,

    -- Hashed PII
    hashed_email,
    has_email,
    hashed_phone,
    has_phone,

    -- Conversion value and service line
    conversion_value,
    main_service_line,
    has_service_line,

    -- Answer fields
    answer_business_goal,
    has_business_goal,
    answer_budget,
    has_budget,
    answer_company_size,
    has_company_size,
    answer_location_preference,
    has_location_preference,

    -- Derived metrics
    minutes_to_latest_update,
    prev_lead_minutes,

    -- Additional date dimensions
    conversion_year,
    conversion_month,
    conversion_quarter,
    conversion_day_of_month,
    conversion_day_of_week,
    conversion_year_month,
    conversion_year_week,
    conversion_year_quarter,
    conversion_week_start_mon,
    conversion_week_start_sun,
    conversion_month_start_date,
    conversion_month_end_date,
    is_conversion_month_start,
    is_conversion_month_end,
    conversion_days_in_month,
    conversion_remaining_days_in_month,

    -- Metadata
    _dbt_loaded_at

from {{ ref('clutch_stg_pbl__project_builder_leads') }}
where status in ('contact_info', 'submitted')
