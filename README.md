# Online Retail flow

## Project Overview

The Online Retail flow is a data engineering project designed to build an end-to-end pipeline for ingesting, transforming, and preparing retail data for business analysis. Data is extracted from a Supabase PostgreSQL source database using Airbyte Cloud, loaded into a separate Supabase warehouse, and transformed using dbt into a dimensional star schema for analytical reporting.

The project demonstrates how modern data engineering tools can work together to build a structured, reliable, and maintainable data platform.

## Team (Group 27)

| Name | Role / contribution |
|---|---|
| Rosemary Chinyere | e.g. Airbyte setup, dbt marts, README, SQL analysis |
| Adeboye Pharez Akinde | e.g. data exploration, cloning |

## Technology Stack

| Technology | Purpose |
|---|---|
| Supabase PostgreSQL | Source database and warehouse storage |
| Airbyte Cloud | Extracting and synchronising data from the source to the warehouse |
| dbt | Data cleaning, transformation, and dimensional modelling |
| SQL | Data querying, validation, and business analysis |
| Python | Supporting the data engineering environment and workflows |
| Git | Version control and tracking project changes |
| GitHub | Source code hosting and team collaboration |

## Architecture

The architecture below illustrates the flow of retail data from the source database through ingestion, storage, transformation, and analytical modelling.

```mermaid
flowchart LR
    A["Source: Supabase PostgreSQL<br/>Schema: shop"]
    B["Airbyte Cloud<br/>Full Refresh + Incremental Sync"]
    C["Warehouse: Supabase PostgreSQL<br/>Schema: group27_staging"]
    D["dbt Staging Views<br/>stg_* models"]
    E["Analytics Schema<br/>group27_analytics"]
    F["Dimensional Star Schema<br/>dim_* and fact_*"]
    G["SQL Analysis<br/>5 Business Questions"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
```

### Synchronisation Strategy

The project uses a combination of Full Refresh and Incremental Append sync modes, depending on the data requirements of each table.

| Source Table | Sync Mode | Cursor Field |
|---|---|---|
| addresses | Incremental Append | Primary Key |
| categories | Full Refresh | Not applicable |
| customers | Incremental Append | Primary Key |
| order_items | Incremental Append | Primary Key |
| orders | Incremental Append | Primary Key |
| payments | Incremental Append | Primary Key |
| products | Full Refresh | Not applicable |

Products and Categories are fully refreshed during each synchronisation, while the other tables use Incremental Append.

The destination is configured to append records during incremental synchronisation.


### Airbyte Metadata

Airbyte automatically adds metadata columns to ingested records to support data tracking and synchronisation.

The project retains the `_airbyte_extracted_at` metadata column in the dbt staging models and renames it to `loaded_at`.

The `loaded_at` column records the timestamp when Airbyte extracted the record from the source system. This helps track when data was ingested and supports data monitoring and troubleshooting.

Other Airbyte metadata columns are excluded from the staging models where they are not required for downstream transformations and analysis.



## Warehouse Design

### Data Modelling Approach

The project uses a dimensional modelling approach based on a Star Schema. The warehouse consists of fact and dimension tables designed to support efficient querying and business analysis.

Fact tables store measurable business events, while dimension tables provide descriptive information used to analyse those events.

### Entity Relationship Diagram (ERD)

The following diagram illustrates the relationships between the fact and dimension tables in the analytical warehouse.

### Data Grain

- **fact_order_items:** One row represents one product (line item) within a particular order.
- **fact_payments:** One row represents one payment attempt.

### Design Decisions

1. **Denormalised Product Dimension:** Category information is included in `dim_product` to reduce the need for additional joins during analysis.

2. **Customer Deduplication:** Duplicate customer registrations are consolidated using `canonical_customer_id`, allowing customer-level metrics such as lifetime value and new-versus-returning customer counts to treat each person consistently.

3. **Incremental Fact Loading:** The fact model considers the `updated_at` fields from both `order_items` and `orders` so that changes to order details and order status can be captured.


## Data Transformation

### Transformation Tool: dbt

The project uses dbt (Data Build Tool) to transform ingested data in the PostgreSQL warehouse into structured datasets suitable for analytical reporting.

The transformation process follows a layered approach, consisting of the staging layer, staging views and marts layer.

### 1. Staging Layer

The ingested source data is stored in the `group27_staging` schema in PostgreSQL. This layer serves as the initial storage location for data synchronised from the source database through Airbyte Cloud.

### 2. Staging Models (Views)

dbt creates staging views to prepare the ingested data for downstream transformations.

These views standardise and organise the source data before it moves into the analytical layer.

The project includes the following staging models:

- `stg_addresses`
- `stg_categories`
- `stg_customer`
- `stg_order`
- `stg_order_items`
- `stg_payments`
- `stg_products`

The staging models also retain the Airbyte extraction timestamp as `loaded_at`.

### 3. Marts Layer (Tables)

The marts layer contains the final analytical models, materialised as physical tables in the `group27_analytics` schema.

These tables follow a Star Schema design and consist of:

- **Dimension tables:** Store descriptive information about customers, products and dates.
- **Fact tables:** Store measurable business events, including order items and payments.

The marts layer provides structured datasets for business analysis, reporting and analytical queries.

## Repository Structure

The repository is organised into directories that separate data ingestion, transformation, documentation, configuration and analysis.

```text
Group27_retail-data-platform/
│
├── airbyte/
│   ├── airbyte_destination_settings.png
│   ├── airbyte_source_settings.png
│   ├── airbyte_sync_history.png
│   └── airbyte_sync_mode.png
│
├── dbt_project/
│   ├── analyses/
│   ├── macros/
│   ├── models/
│   │   ├── staging/
│   │   │   ├── sources.yml
│   │   │   ├── stg_addresses.sql
│   │   │   ├── stg_categories.sql
│   │   │   ├── stg_customers.sql
│   │   │   ├── stg_order_items.sql
│   │   │   ├── stg_orders.sql
│   │   │   ├── stg_payments.sql
│   │   │   └── stg_products.sql
│   │   │
│   │   └── marts/
│   │       ├── dim_customer.sql
│   │       ├── dim_date.sql
│   │       ├── dim_product.sql
│   │       ├── fact_order_items.sql
│   │       ├── fact_payments.sql
│   │       └── schema.yml
│   │
│   ├── seeds/
│   │   └── state_region.csv
│   ├── snapshots/
│   ├── tests/
│   ├── dbt_project.yml
│   └── package-lock.yml
│
├── docs/
│   ├── data_quality.md
│   ├── warehouse_erd.md
│   └── Lineage graph.png
│
├── sql/
│   └── analysis_queries.sql
│
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

### Data Quality Documentation

[Data Quality Documentation](docs/data_quality.md)

### Directory Descriptions

| Directory/File | Purpose |
|---|---|
| `airbyte/` | Contains screenshots documenting Airbyte source, destination, sync configuration and history. |
| `dbt_project/models/staging/` | Contains dbt staging models and source definitions. |
| `dbt_project/models/marts/` | Contains the fact and dimension models used in the analytical warehouse. |
| `dbt_project/seeds/` | Contains seed data, including `state_region.csv`. |
| `dbt_project/dbt_project.yml` | Contains dbt project configurations. |
| `docs/` | Contains data quality documentation, warehouse ERD and lineage diagram. |
| `sql/` | Contains SQL queries used to answer business questions. |
| `.env.example` | Provides an example of the environment variables required to configure the project. |
| `requirements.txt` | Lists Python dependencies required by the project. |
| `.gitignore` | Specifies files and directories Git should ignore. |

## Setup and Installation

Follow the steps below to set up the project locally.

### Prerequisites

Ensure the following tools are installed:

- Python
- PostgreSQL
- Git
- dbt Core with the PostgreSQL adapter

### 1. Clone the Repository

```bash
git clone https://github.com/rosyremy/Group27_retail-data-platform.git
```

Navigate into the project directory:

```bash
cd Group27_retail-data-platform
```

### 2. Create and Activate a Virtual Environment

Create a Python virtual environment:

```bash
python -m venv .venv
```

Activate it using Git Bash on Windows:

```bash
source .venv/Scripts/activate
```

### 3. Install Project Dependencies

Install the required Python packages, including dbt and its PostgreSQL adapter:

```bash
pip install -r requirements.txt
```

### 4. Configure Environment Variables

Create a local environment file from the example:

```bash
cp .env.example .env
```

Update the `.env` file with the required database connection details.

Do not commit your `.env` file or expose database credentials publicly.

### 5. Configure dbt

Configure the dbt profile in your local `profiles.yml` file using the connection details for the PostgreSQL warehouse.

The profile name should match the project configuration:

```yaml
retail_analytics:
  target: dev
  outputs:
    dev:
      type: postgres
      host: your_host
      user: your_username
      password: your_password
      port: 5432
      dbname: your_database
      schema: group27_analytics
      threads: 4
```

Replace the placeholder values with your actual database connection details. Keep passwords private.

### 6. Install dbt Packages

From the dbt project directory, run:

```bash
cd dbt_project
dbt deps
```

This installs the packages declared in the dbt project.



## How to Run the Pipeline

Follow these steps to execute the data pipeline and build the analytical warehouse.

### 1. Run Airbyte Synchronisation

Log in to Airbyte Cloud and execute the configured connection to synchronise data from the source PostgreSQL database into the destination warehouse.

### 2. Navigate to the dbt Project

```bash
cd dbt_project
```

### 3. Install dbt Dependencies

```bash
dbt deps
```

### 4. Load Seed Data

```bash
dbt seed
```

This loads the supplementary seed data, including the `state_region.csv` file, into the warehouse.

### 5. Run dbt Models

```bash
dbt run
```

This executes the staging and marts models to build the analytical warehouse.

### 6. Test the Models

```bash
dbt test
```

This executes the tests defined in the dbt project to check data quality and model integrity.

### 7. Generate dbt Documentation

```bash
dbt docs generate
```

This generates documentation containing model descriptions, project metadata and data lineage information.

To view the documentation locally:

```bash
dbt docs serve
```

## Data Quality and Testing

Data quality is essential to ensuring that the data stored in the analytical warehouse is accurate, consistent and reliable.

The project uses dbt built-in tests and SQL validation checks to assess the quality and integrity of the transformed data.

The following tests are implemented in the dbt project:

- **Unique:** Ensures that specified columns do not contain duplicate values.
- **Not Null:** Ensures that important columns do not contain missing values.
- **Relationships:** Validates referential integrity between fact and dimension tables by checking that foreign key values exist in the corresponding dimension tables.

These tests help identify data quality issues and maintain the reliability of the analytical warehouse.

To execute the tests, run:

```bash
dbt test
```

For more details about the data quality checks and validation results, see the [Data Quality Documentation](docs/data_quality.md).


## Failure Handling and Troubleshooting

The project uses Airbyte Cloud and dbt to manage and monitor the data pipeline.

### Airbyte Sync Failures

When an Airbyte synchronisation fails:

1. Check the connection's sync history in Airbyte Cloud.
2. Review the error message and logs to identify the cause of failure.
3. Verify that the source and destination database connections are available.
4. Retry the synchronisation after resolving the issue.

### Failure and Recovery

During pipeline execution, an Airbyte synchronisation failed because dbt staging views depended on destination tables that Airbyte overwrites during synchronisation.

**Where to Identify the Failure**

The failure can be investigated using the following Airbyte Cloud features:

- **Connection Status tab:** Check the red failure banner.
- **Timeline:** Review the failed job and its logs to identify the error.
- **Check destination:** Use this option to inspect the destination connection.

**Recovery Procedure**

The issue was resolved by following these steps:

1. Drop the dependent dbt staging views.
2. Re-run the Airbyte synchronisation.
3. Execute `dbt run` to recreate the staging views and rebuild the downstream analytical models.

**Key Lesson**

When an Airbyte full-refresh synchronisation overwrites destination tables, dependent dbt views may need to be dropped and recreated.

The correct execution order is:

**Airbyte synchronisation → dbt run → dbt test**

This ensures that the staging views and analytical models are rebuilt using the latest ingested data.

### dbt Execution Failures

When a dbt command fails:

1. Review the error message displayed in the terminal.
2. Check the dbt logs for additional details.
3. Verify database connection settings in `profiles.yml`.
4. Check the affected SQL model and its dependencies.
5. Run the affected model or test again after correcting the issue.

Airbyte synchronisation history and configuration screenshots are available in the [`airbyte/`](airbyte/) directory.

## Business Analysis

The analytical warehouse supports business decision-making by providing structured retail data for querying and analysis.

Using SQL, the project explores revenue trends, product performance, customer value, payment efficiency and customer retention.

The project answers the following five business questions:

1. **Monthly Revenue Growth:** How does monthly revenue compare with the previous month, and what is the percentage change?

2. **Product Performance:** Which five products generate the highest revenue within each product category?

3. **Customer Lifetime Value:** What is the lifetime value of each customer, and how can customers be classified into Gold, Silver and Bronze tiers?

4. **Payment Success Rate:** What is the payment success rate across different payment methods?

5. **Customer Retention:** How many new and returning customers does the business have each month?

The SQL queries used to answer these questions are available in [`sql/analysis_queries.sql`](sql/analysis_queries.sql).

The analysis uses the fact and dimension tables in the `group27_analytics` schema. Cancelled and refunded orders are excluded from revenue and customer lifetime value calculations.

## Data Lineage

Data lineage illustrates how data moves through the platform, from the source database to the final analytical models.

The project uses dbt documentation to generate a lineage graph showing the relationships and dependencies between source tables, staging models and analytical models.

The generated lineage diagram is available below:

![dbt Data Lineage](docs/Lineage%20graph.png)

Additional Airbyte configuration and synchronisation screenshots are available in the [`airbyte/`](airbyte/) directory.

The warehouse structure is documented in [`docs/warehouse_erd.md`](docs/warehouse_erd.md).



## Contributors

This project was developed collaboratively by **Group 27** as part of a data engineering project.

Each team member contributed to building and documenting the data platform, from data ingestion and warehouse design to transformation and analysis.

## Acknowledgements

We acknowledge the support, learning resources and guidance provided throughout the project, which helped us apply practical data engineering concepts and tools.