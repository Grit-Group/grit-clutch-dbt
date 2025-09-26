{{ config(
  materialized='view',
  database='grit-clutch',
  schema='staging',
  alias='stg_business_goal_manual_classification'
) }}

-- Business Goal Manual Classification Staging Model
-- Purpose: Stage data from Google Sheets for Hightouch integration
-- This view reads manual classification data that can be synced to other systems

with source_data as (
    select
        -- Row identifiers
        cast(display_order as int64) as display_order,
        cast(lead_row_number as int64) as lead_row_number,
        trim(order_id) as order_id,
        
        -- Business goal text and classification
        trim(answer_business_goal) as answer_business_goal,
        trim(business_goal_category) as business_goal_category,
        trim(business_goal_subcategory) as business_goal_subcategory,
        trim(business_goal_keywords) as business_goal_keywords,
        trim(business_goal_intent) as business_goal_intent,
        trim(classification_notes) as classification_notes,
        
        -- Review flags
        case 
            when lower(trim(needs_review)) in ('true', 't', 'yes', 'y', '1') then true
            when lower(trim(needs_review)) in ('false', 'f', 'no', 'n', '0', '') then false
            else null
        end as needs_review,
        
        -- Classification metadata
        safe.parse_timestamp('%Y-%m-%d %H:%M:%S', classified_at) as classified_at,
        trim(classified_by) as classified_by,
        
        -- Lead status fields
        trim(triage_status) as triage_status,
        trim(lead_qualification) as lead_qualification,
        case 
            when lower(trim(is_qualified)) in ('true', 't', 'yes', 'y', '1') then true
            when lower(trim(is_qualified)) in ('false', 'f', 'no', 'n', '0', '') then false
            else null
        end as is_qualified,
        trim(status) as status,
        
        -- Temporal fields
        safe.parse_timestamp('%Y-%m-%d %H:%M:%S', conversion_event_time_ny) as conversion_event_time_ny,
        safe.parse_date('%Y-%m-%d', conversion_event_date_ny) as conversion_event_date_ny,
        cast(conversion_year_month as int64) as conversion_year_month,
        safe.parse_timestamp('%Y-%m-%d %H:%M:%S', updated_time_ny) as updated_time_ny,
        
        -- Lead context
        trim(answer_budget) as answer_budget,
        trim(answer_company_size) as answer_company_size,
        trim(answer_location_preference) as answer_location_preference,
        trim(main_service_line) as main_service_line,
        
        -- Attribution flags
        case 
            when lower(trim(has_gclid)) in ('true', 't', 'yes', 'y', '1') then true
            when lower(trim(has_gclid)) in ('false', 'f', 'no', 'n', '0', '') then false
            else null
        end as has_gclid,
        case 
            when lower(trim(has_email)) in ('true', 't', 'yes', 'y', '1') then true
            when lower(trim(has_email)) in ('false', 'f', 'no', 'n', '0', '') then false
            else null
        end as has_email,
        case 
            when lower(trim(has_phone)) in ('true', 't', 'yes', 'y', '1') then true
            when lower(trim(has_phone)) in ('false', 'f', 'no', 'n', '0', '') then false
            else null
        end as has_phone,
        
        -- DBT metadata
        safe.parse_timestamp('%Y-%m-%d %H:%M:%S', _dbt_loaded_at) as _dbt_loaded_at,
        
        -- Manual classification flags
        case 
            when lower(trim(_is_manually_unqualified)) in ('true', 't', 'yes', 'y', '1') then true
            when lower(trim(_is_manually_unqualified)) in ('false', 'f', 'no', 'n', '0', '') then false
            else null
        end as _is_manually_unqualified,
        
        -- AI classification boolean flags
        case 
            when lower(trim(_ai_prompt__biz_goal_boolean)) in ('true', 't', 'yes', 'y', '1') then true
            when lower(trim(_ai_prompt__biz_goal_boolean)) in ('false', 'f', 'no', 'n', '0', '') then false
            else null
        end as _ai_prompt__biz_goal_boolean,
        case 
            when lower(trim(_ai_prompt__not_offering_services_boolean)) in ('true', 't', 'yes', 'y', '1') then true
            when lower(trim(_ai_prompt__not_offering_services_boolean)) in ('false', 'f', 'no', 'n', '0', '') then false
            else null
        end as _ai_prompt__not_offering_services_boolean,
        case 
            when lower(trim(_ai_prompt__combo_boolean)) in ('true', 't', 'yes', 'y', '1') then true
            when lower(trim(_ai_prompt__combo_boolean)) in ('false', 'f', 'no', 'n', '0', '') then false
            else null
        end as _ai_prompt__combo_boolean,
        
        -- AI classification text responses
        trim(_ai_prompt__biz_goal_20250819) as _ai_prompt__biz_goal_20250819,
        trim(_ai_prompt__not_offering_services_20250819) as _ai_prompt__not_offering_services_20250819,
        trim(_ai_prompt__combo_20250819) as _ai_prompt__combo_20250819,
        
        -- Metadata for tracking
        current_timestamp() as _staged_at
        
    from {{ source('clutch_source__google_sheets', 'business_goal_manual_classification') }}
    where order_id is not null
      and trim(order_id) != ''
)

select * from source_data