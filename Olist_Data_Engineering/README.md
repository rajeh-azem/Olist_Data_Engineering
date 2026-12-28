# Olist E-Commerce Data Engineering Project

A university data engineering project that turns the Olist Brazilian E-Commerce Dataset into a validated Star Schema, SQL analyses, and an interactive Power BI dashboard.

## Project Overview

Raw CSV and JSON files are cleaned and transformed in KNIME, stored as Apache Parquet, and loaded into a DuckDB data warehouse. Invalid records are separated into a rejected data layer. DBeaver is used for SQL analysis and validation, and Power BI reports on the curated Parquet files.

## Project Objectives

* Ingest, clean, and standardize CSV and JSON data.
* Apply data quality rules and separate invalid records.
* Build a curated layer with one fact table and four dimension tables.
* Load the curated data into a DuckDB warehouse and validate it.
* Answer business questions with SQL and Power BI.
* Compare CSV and Parquet performance.
* Orchestrate the main pipeline with a KNIME master workflow.

## Technology Stack

|Technology|Role|
|-|-|
|KNIME Analytics Platform|Ingestion, cleaning, transformation, orchestration, and benchmarking|
|CSV and JSON|Raw source formats|
|Apache Parquet|Clean and curated storage|
|DuckDB|Data warehouse (JDBC version 2.0.1.0)|
|DBeaver|SQL analysis, validation, and ER diagram export|
|SQL|Setup, validation, business analysis, and benchmarking|
|Microsoft Power BI|Dashboard, saved as a Power BI Project (PBIP)|
|GitHub|Version control and publication|

## Pipeline Architecture

```mermaid
flowchart LR
    RAW\["Raw CSV and JSON"] --> KNIME\["KNIME Data Cleaning<br/>and Transformation"]
    KNIME --> CLEAN\["Clean Parquet"]
    KNIME -->|Invalid records| REJ\["Rejected Layer (CSV)"]
    CLEAN --> CUR\["Curated Parquet"]
    CUR --> DW\[("DuckDB Data Warehouse")]
    CUR -->|Direct connection| PBI\["Power BI Dashboard"]
    DBV\["DBeaver"] <-->|SQL analysis and validation| DW
```

## Repository Structure

```text
Olist\_Data\_Engineering/
├── README.md
├── benchmark/
├── dashboard/
│   ├── Olist\_dashboard.pbip
│   ├── Olist\_dashboard.Report/
│   └── Olist\_dashboard.SemanticModel/
├── Data/
│   ├── raw/
│   ├── clean.parquet/
│   ├── rejected/
│   └── curated/
├── documentation/
│   ├── PROJECT\_DOCUMENTATION.pdf
│   └── ER Diagram (PNG)
├── sql/
│   ├── 01\_warehouse\_setup\_and\_validation.sql
│   ├── 02\_business\_analysis\_queries.sql
│   └── 03\_performance\_benchmark.sql
├── warehouse/
│   └── olist\_warehouse\_v2.duckdb
└── workflows/
    ├── Olist\_Data\_Engineering.knwf
    ├── 02\_Clean\_to\_Curated.knwf
    ├── 03\_Performance\_Testing.knwf
    ├── 04\_Master\_Pipeline.knwf
    └── 05\_Curated\_to\_Warehouse.knwf
```

> \*\*Note:\*\* The `Data/` and `warehouse/` folders are local only and are excluded from GitHub. The generated benchmark CSV and local Power BI caches are also excluded.

## KNIME Workflows

|Workflow|Purpose|
|-|-|
|`Olist\_Data\_Engineering`|Reads, cleans, deduplicates, validates, and transforms the raw data. Writes clean Parquet and rejected CSV files.|
|`02\_Clean\_to\_Curated`|Builds the fact and dimension tables, checks relationships with four Joiner nodes, and exports curated Parquet.|
|`03\_Performance\_Testing`|Compares CSV and Parquet read performance. Runs separately from the master pipeline.|
|`04\_Master\_Pipeline`|Calls the cleaning, curation, and warehouse workflows in sequence.|
|`05\_Curated\_to\_Warehouse`|Loads the curated Parquet files into DuckDB.|

Execution order of the master pipeline:

`Olist\_Data\_Engineering` → `02\_Clean\_to\_Curated` → `05\_Curated\_to\_Warehouse`

The complete master pipeline was successfully executed from the Reset state.

## Data Warehouse

The active database is `warehouse/olist\_warehouse\_v2.duckdb`. It follows a Star Schema.

|Table|Type|Row Count|
|-|-|-:|
|`fact\_sales`|Fact|112,642|
|`dim\_customers`|Dimension|99,441|
|`dim\_products`|Dimension|32,951|
|`dim\_sellers`|Dimension|3,095|
|`dim\_date`|Dimension|616|

* **Grain:** one record per order item.
* **Composite key:** `order\_id` + `order\_item\_id`.
* **Relationships:** `fact\_sales` joins many-to-one to each dimension through `customer\_id`, `product\_id`, `seller\_id`, and `date\_key`.

## Data Quality Results

|Check|Result|
|-|-|
|Orders marked as delivered but missing a delivery date|8 excluded|
|Relevant record count|99,441 → 99,433|
|Final fact table rows|112,642|
|Unmatched rows across the four dimension relationships|0|

## Performance Benchmark

KNIME read-time results:

|File Format|Number of Runs|Average Read Time|
|-|-:|-:|
|CSV|3|483 ms|
|Parquet|3|599 ms|

CSV was faster by 116 ms in this experiment. The result depends on the local environment, dataset size, and tested workload, so it does not show that CSV is always faster than Parquet.

A separate DuckDB benchmark in `sql/03\_performance\_benchmark.sql` compares equivalent aggregations using `read\_csv\_auto()`, `read\_parquet()`, and `EXPLAIN ANALYZE`.

## Power BI Dashboard

The dashboard reads the curated Parquet files and includes:

* Monthly Sales Revenue
* Revenue by Region
* Top 10 Product Categories by Revenue
* Top 10 Sellers by Revenue
* Delivery Performance
* KPI Cards
* Interactive Slicers

## Running the Project

1. Obtain the original Olist dataset and the `estados.json` reference file, and place them in `Data/raw/`.
2. Install KNIME Analytics Platform and the required extensions.
3. Import the five exported workflows from `workflows/`.
4. Update all local absolute file paths.
5. Configure the DuckDB JDBC driver.
6. Configure the child workflow calls, then save each child workflow in the **Reset** state so that it re-executes.
7. Execute `04\_Master\_Pipeline`.
8. Verify the warehouse tables and validation results in DBeaver.
9. Open `dashboard/Olist\_dashboard.pbip` in Power BI.
10. Update the Parquet data source paths and refresh the dashboard.

> \*\*Warning:\*\* Review the historical SQL setup scripts before running them in full, and update any local absolute paths they contain.

## Team Contributions

|Team Member|Student ID|Responsibilities|
|-|-|-|
|ابراهيم عبد الكريم ابراهيم العموش|2300908181|Raw file ingestion, reading CSV and JSON files, data cleaning, and duplicate detection and removal.|
|راجح احمد راجح عازم|2300908196|All remaining project requirements, including data transformation, data quality validation, curated data layer, star schema design, DuckDB warehouse, SQL queries, performance testing, pipeline orchestration, Power BI dashboard, and project documentation.|

## Documentation

See the full [Project Documentation](documentation/PROJECT_DOCUMENTATION.pdf).
## Conclusion

The project implements a layered pipeline from raw CSV and JSON files to a validated DuckDB Star Schema and a Power BI dashboard, with KNIME handling transformation and orchestration.

