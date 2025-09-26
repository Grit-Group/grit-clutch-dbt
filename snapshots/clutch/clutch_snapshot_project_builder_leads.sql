{% snapshot clutch_snapshot_project_builder_leads %}

    {{
    config(
      target_database='grit-clutch',
      target_schema='snapshots',
      unique_key='order_id',
      strategy='timestamp',
      updated_at='updated_time',
      hard_deletes='invalidate'
    )
}}

    select
        * except (
            -- Exclude dbt metadata that changes on every run
            _dbt_loaded_at
        ),
        -- Add snapshot-specific metadata
        current_timestamp() as _snapshot_extracted_at

    from {{ ref('clutch_stg_pbl__project_builder_leads') }}

{% endsnapshot %}
