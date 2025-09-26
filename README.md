# Grit Clutch dbt Project

A dbt (data build tool) project for Clutch data analytics, providing staging and mart models for Project Builder Leads (PBL) data processing, along with performance tracking and business goal classification.

## 📋 Table of Contents

- [Project Overview](#-project-overview)
- [Prerequisites](#-prerequisites)
- [Installation & Setup](#-installation--setup)
- [Project Structure](#-project-structure)
- [Data Models](#-data-models)
- [Custom Macros](#-custom-macros)
- [Running the Project](#-running-the-project)
- [Testing](#-testing)
- [Contributing](#-contributing)

## 🎯 Project Overview

This dbt project processes and transforms Clutch business data with a focus on:

- **Project Builder Leads (PBL)**: Multiple versions of lead data processing and analysis
- **Performance Tracking**: Pay-per-lead (PPL) qualified leads daily tracking
- **Business Goal Classification**: Manual classification of business goals
- **Data Mart Models**: Business-ready models for budget, location, company size, contact info, and brand appearance analysis

The project is configured for BigQuery and follows dbt best practices with staging models for data cleaning and mart models for business logic.

## 🔧 Prerequisites

- **dbt Core**: Version 1.0+ configured for BigQuery
- **Google Cloud Platform**: Access to BigQuery with appropriate permissions
- **Python**: 3.8+ for dbt installation
- **Git**: For version control

### Required Packages

The project uses the following dbt packages (defined in `packages.yml`):

- `dbt-labs/dbt_utils` (v1.3.0): Utility macros for common transformations
- `dbt-labs/dbt_external_tables` (v0.11.1): External table management
- `godatadriven/dbt_date` (v0.15.0): Date utility functions

## 🚀 Installation & Setup

### 1. Clone the Repository

```bash
git clone [repository-url]
cd grit-clutch-dbt
```

### 2. Install dbt Dependencies

```bash
dbt deps
```

### 3. Configure dbt Profile

Update your `~/.dbt/profiles.yml` to include the `grit_clutch_dbt` profile pointing to your BigQuery project.

## 📁 Project Structure

```
grit-clutch-dbt/
├── models/
│   ├── staging/                    # Raw data cleaning and standardization
│   │   ├── clutch_pbl/             # Project Builder Leads staging
│   │   │   ├── clutch_stg_pbl__project_builder_leads.sql
│   │   │   ├── clutch_stg_pbl__project_builder_leads_v1-4.sql
│   │   │   └── _source__clutch_pbl.yml
│   │   ├── manual_classification/  # Business goal classification
│   │   └── _source__google_sheets/ # Google Sheets data sources
│   ├── mart/                       # Business logic and final models
│   │   └── pbl/                   # PBL mart models
│   │       ├── clutch_mart_pbl__budget.sql
│   │       ├── clutch_mart_pbl__location.sql
│   │       ├── clutch_mart_pbl__company_size.sql
│   │       ├── clutch_mart_pbl__contact_info.sql
│   │       └── clutch_mart_pbl__brand_appearance.sql
│   ├── performance/                # Performance tracking models
│   │   └── ppl_qualified_leads_daily.sql
│   └── shared/
│       └── utilities/              # Utility models
│           ├── dim_calendar.sql
│           ├── metricflow_time_spine.sql
│           └── metricflow_time_spine_hourly.sql
├── macros/
│   ├── grit-clutch/               # Clutch-specific macros
│   ├── grit-shared/               # Shared utility macros
│   ├── operations/                # Operational macros
│   ├── check_rows_affected.sql
│   ├── clean_url_from_form_data.sql
│   ├── get_custom_schema.sql
│   ├── grant_clutch_permissions.sql
│   └── normalize_url_to_path.sql
├── seeds/                          # Static data files (disabled by default)
├── snapshots/                      # SCD Type 2 tracking
│   └── clutch/                    # Clutch-specific snapshots
├── tests/                          # Custom data tests
│   └── generic/                   # Generic test definitions
├── dbt_project.yml                 # Project configuration
├── packages.yml                    # Package dependencies
└── package-lock.yml               # Locked package versions
```

## 📊 Data Models

### Data Sources

#### Clutch to Grit Source
- **Database**: `grit-clutch`
- **Schema**: `clutch_to_grit`
- **View**: `project_builder_leads` (BigQuery view)
- **Source Query**: `SELECT * FROM clutch-api-1526325622575.grit.project_builder_leads`
- **Access**: Requires impersonating service account `clutch-data-viewer@grit-clutch.iam.gserviceaccount.com`
- **Description**: A manually created BigQuery view that provides access to Clutch's project builder leads data. Clutch grants Grit access to specific data in their project, and this view serves as the interface to that shared data.
- **Key Fields**:
  - `order_id`: Unique identifier for orders
  - `status`: Lead status
  - `conversion_event_time`, `updated_time`: Timestamp fields
  - `gclid`, `gbraid`, `wbraid`: Google advertising identifiers
  - `hashed_email`, `hashed_phone`: Privacy-protected contact information
  - `lead_qualification`, `triage_status`: Lead quality indicators
  - `conversion_value`: Monetary value of conversions
  - `main_service_line`: Primary service category
  - `answer_*` fields: Business goals, budget, company size, location preferences

### Staging Models

#### Project Builder Leads (PBL)
- **`clutch_stg_pbl__project_builder_leads`**: Current version of PBL data processing
- **`clutch_stg_pbl__project_builder_leads_v1-4`**: Historical versions maintained for compatibility
- **Purpose**: Clean and standardize raw PBL data from the `clutch_to_grit` source for downstream processing

#### Manual Classification
- **`clutch_stg_business_goal_manual_classification`**: Business goal categorization
- **Purpose**: Apply manual business classifications to improve data quality

### Mart Models

#### PBL Analytics
Located in `models/mart/pbl/`:
- **`clutch_mart_pbl__budget`**: Budget analysis and aggregations
- **`clutch_mart_pbl__location`**: Geographic data analysis
- **`clutch_mart_pbl__company_size`**: Company size segmentation
- **`clutch_mart_pbl__contact_info`**: Contact information processing
- **`clutch_mart_pbl__brand_appearance`**: Brand visibility analytics

### Performance Models

- **`ppl_qualified_leads_daily`**: Daily tracking of pay-per-lead qualified leads
- **Purpose**: Monitor lead generation campaign performance against goals

### Shared Utilities

- **`dim_calendar`**: Date dimension table for time-based analysis
- **`metricflow_time_spine`**: Daily time spine for MetricFlow
- **`metricflow_time_spine_hourly`**: Hourly time spine for detailed analytics

## 🛠️ Custom Macros

### URL Processing
- **`clean_url_from_form_data`**: Cleans and standardizes URLs from form submissions
- **`normalize_url_to_path`**: Normalizes URL paths for consistent analysis

### Schema Management
- **`get_custom_schema`**: Implements custom schema naming strategy
  - Staging models: `clutch_staging` schema
  - Mart models: `clutch_mart` schema

### Permissions
- **`grant_clutch_permissions`**: Grants appropriate BigQuery permissions after model creation
  - Automatically runs after dbt operations via `on-run-end` hook

### Testing
- **`check_rows_affected`**: Validates that DML operations affect expected number of rows

## 🏃‍♂️ Running the Project

### Basic Commands

```bash
# Install dependencies
dbt deps

# Run all models
dbt run

# Run specific model
dbt run --select clutch_stg_pbl__project_builder_leads

# Run all staging models
dbt run --select staging

# Run all mart models
dbt run --select mart

# Full refresh (rebuild all models)
dbt run --full-refresh

# Build (run + test)
dbt build
```

### Model Selection Examples

```bash
# Run all PBL models
dbt run --select +clutch_mart_pbl__budget

# Run performance models
dbt run --select performance

# Run models with dependencies
dbt run --select +ppl_qualified_leads_daily
```

## 🧪 Testing

### Run Tests

```bash
# Test all models
dbt test

# Test specific model
dbt test --select clutch_stg_pbl__project_builder_leads

# Test with specific severity
dbt test --severity error
```

### Generate Documentation

```bash
# Generate and serve documentation
dbt docs generate
dbt docs serve
```

## 📋 Configuration Details

### Project Variables (`dbt_project.yml`)

```yaml
vars:
  "dbt_date:time_zone": "America/New_York"
  calendar_start_date: '2024-05-01'
  lead_gen_campaigns:
    - 'SEM Web Development - Lead Gen'
    - 'SEM Digital Marketing - Lead Gen'
  cpql_goal: 270
  monthly_budget_target: 115000
```

### Schema Configuration

- **Project**: `grit-clutch` (BigQuery project)
- **Staging Schema**: `clutch_staging`
- **Mart Schema**: `clutch_mart`

### Hooks

- **Post-run**: Automatically grants permissions using `grant_clutch_permissions()` macro

## 🤝 Contributing

### Development Workflow

1. Create a feature branch: `git checkout -b feature/your-feature-name`
2. Make changes following dbt best practices
3. Test your changes: `dbt test --select your_model`
4. Build and verify: `dbt build --select your_model`
5. Commit with descriptive messages
6. Create a pull request with test results

### Code Standards

- **Naming Conventions**:
  - Staging models: `clutch_stg_*`
  - Mart models: `clutch_mart_*`
  - Use snake_case for all model names
- **Documentation**: All models should include descriptions in YAML files
- **Testing**: Add appropriate generic and singular tests
- **SQL Style**: Follow consistent formatting and indentation

## 📝 TO-DO

### High Priority
- **Create dbt Exposures for Hightouch**: Document all Hightouch models and syncs as exposures to track downstream dependencies
  - This will help understand which dbt models are being used by Hightouch
  - Provides visibility into the data lineage from transformation to activation
  - Enables impact analysis when making changes to upstream models
  - See [dbt Exposures documentation](https://docs.getdbt.com/docs/build/exposures) for implementation details

### Future Enhancements
- Add more comprehensive data quality tests
- Implement incremental models where applicable
- Document SLAs and freshness requirements

## 📚 Additional Resources

- [dbt Documentation](https://docs.getdbt.com/)
- [dbt Best Practices](https://docs.getdbt.com/best-practices)
- [BigQuery Documentation](https://cloud.google.com/bigquery/docs)
- [dbt Exposures Guide](https://docs.getdbt.com/docs/build/exposures)

---

**Note**: Seeds are disabled by default (`+enabled: false`). Enable specific seeds as needed for your use case.

For questions or support, please contact the data team or create an issue in the repository.