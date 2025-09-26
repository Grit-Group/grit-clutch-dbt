{{
    config(
        materialized='view',
        schema='clutch_mart'
    )
}}

-- Business Goal Analysis Mart Model
-- Purpose: Extract business goal answers for manual classification
-- This model will be exported to Google Sheets for human review and categorization

with pbl_leads as (
    select
        -- Primary identifier
        order_id,
        
        -- Business goal - the main field to analyze
        answer_business_goal,
        
        -- Current classification status
        triage_status,
        lead_qualification,
        is_qualified,
        status,
        
        -- Temporal information
        conversion_event_time_ny,
        conversion_event_date_ny,
        conversion_year,
        conversion_month,
        conversion_year_month,
        updated_time_ny,
        
        -- Other answer context for better classification
        answer_budget,
        answer_company_size,
        answer_location_preference,
        main_service_line,
        
        -- Attribution for analysis
        has_gclid,
        
        -- Contact information flags
        has_email,
        has_phone,
        
        -- Metadata
        _dbt_loaded_at,
        updated_time
        
    from {{ ref('clutch_stg_pbl__project_builder_leads') }}
    where 
        -- Only include leads with business goals to analyze
        answer_business_goal is not null
),

categorized as (
    select
        *,
        
        -- Placeholder for manual categorization
        -- These will be populated via Google Sheets
        cast(null as string) as business_goal_category,
        cast(null as string) as business_goal_subcategory,
        cast(null as string) as business_goal_keywords,
        cast(null as string) as business_goal_intent,
        cast(null as string) as classification_notes,
        cast(null as boolean) as needs_review,
        cast(null as timestamp) as classified_at,
        cast(null as string) as classified_by
        
    from pbl_leads
)

select 
    -- Primary identifier
    order_id,
    
    -- Row numbering for tracking and display
    row_number() over (order by conversion_event_time_ny desc, order_id) as display_order,
    row_number() over (order by conversion_event_time_ny, order_id) as lead_row_number,
    
    -- Main field for analysis
    answer_business_goal,
    
    -- Add link to Project Builder Lead details
    concat("https://bastion.clutch.co/project-builder/lead/lead/", order_id, "/change/") as lead_link,
    
    -- Categorization fields (to be filled manually)
    business_goal_category,
    business_goal_subcategory,
    business_goal_keywords,
    business_goal_intent,
    classification_notes,
    needs_review,
    classified_at,
    classified_by,
    
    -- Current status
    triage_status,
    lead_qualification,
    is_qualified,
    status,
    
    -- Temporal context
    conversion_event_time_ny,
    conversion_event_date_ny,
    conversion_year_month,
    updated_time_ny,
    
    -- Additional context
    answer_budget,
    answer_company_size,
    answer_location_preference,
    main_service_line,
    
    -- Attribution
    has_gclid,
    
    -- Contact information flags
    has_email,
    has_phone,
    
    -- Metadata
    _dbt_loaded_at
    
from categorized
order by display_order