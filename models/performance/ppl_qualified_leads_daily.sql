{{
    config(
        materialized='view',
        schema='clutch_mart'
    )
}}

with calendar as (
    select date 
    from {{ ref('dim_calendar') }}
    -- Limit to 2025-01-01 onwards for consistency with PPL performance models
    where date >= '2025-01-01'
),

-- Form starts (using earliest status for each lead as proxy for form start)
-- This captures when a lead first enters the system regardless of status
form_starts as (
    select
        conversion_event_date as date,
        count(distinct order_id) as form_starts_actual
    from {{ ref('clutch_stg_pbl__project_builder_leads') }}
    where conversion_event_date is not null
    group by 1
),

-- Form starts by service line
form_starts_by_service as (
    select
        conversion_event_date as date,
        main_service_line,
        count(distinct order_id) as form_starts_count
    from {{ ref('clutch_stg_pbl__project_builder_leads') }}
    where conversion_event_date is not null
      and main_service_line is not null
    group by 1, 2
),

-- Pivot form starts by service line
form_starts_service_pivot as (
    select
        date,
        sum(case when main_service_line = 'Web Development' then form_starts_count else 0 end) as form_starts_web_dev,
        sum(case when main_service_line = 'Search Engine Optimization' then form_starts_count else 0 end) as form_starts_seo
    from form_starts_by_service
    group by 1
),

-- Overall qualified leads
qualified_leads as (
    select
        conversion_event_date as date,
        count(distinct order_id) as qualified_leads_actual
    from {{ ref('clutch_mart_pbl__submitted') }}
    where is_qualified != false
      and conversion_event_date is not null
    group by 1
),

-- Qualified leads by service line
qualified_leads_by_service as (
    select
        conversion_event_date as date,
        main_service_line,
        count(distinct order_id) as leads_count
    from {{ ref('clutch_mart_pbl__submitted') }}
    where is_qualified != false
      and conversion_event_date is not null
      and main_service_line is not null
    group by 1, 2
),

-- Pivot service line leads
service_line_pivot as (
    select
        date,
        sum(case when main_service_line = 'Web Development' then leads_count else 0 end) as qualified_leads_web_dev,
        sum(case when main_service_line = 'Search Engine Optimization' then leads_count else 0 end) as qualified_leads_seo
    from qualified_leads_by_service
    group by 1
)

select
    c.date,
    -- Form starts
    coalesce(fs.form_starts_actual, 0) as form_starts_actual,
    coalesce(fsp.form_starts_web_dev, 0) as form_starts_web_dev,
    coalesce(fsp.form_starts_seo, 0) as form_starts_seo,
    -- Qualified leads
    coalesce(ql.qualified_leads_actual, 0) as qualified_leads_actual,
    coalesce(slp.qualified_leads_web_dev, 0) as qualified_leads_web_dev,
    coalesce(slp.qualified_leads_seo, 0) as qualified_leads_seo
from calendar c
left join form_starts fs
    on c.date = fs.date
left join form_starts_service_pivot fsp
    on c.date = fsp.date
left join qualified_leads ql 
    on c.date = ql.date
left join service_line_pivot slp
    on c.date = slp.date
order by c.date