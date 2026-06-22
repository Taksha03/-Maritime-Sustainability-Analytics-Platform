# Solution & Reporting Architecture

This document outlines the end-to-end technical architecture and reporting flow for the Global Maritime Carbon Emissions Intelligence Platform.

---

## 1. Solution Architecture

The platform's solution architecture defines the components responsible for data ingestion, cleaning, transformation, serving, and consumption.

```mermaid
flowchart TD
    subgraph Data Ingestion
        A1["THETIS-MRV Portal (EMSA)"] -->|Manual CSV Export / Fallback Script| B1["data/raw/thetis_mrv_combined_raw.csv"]
    end

    subgraph Processing Engine (ETL Pipelines)
        B1 -->|data_cleaning.py| B2["data/cleaned/maritime_emissions_cleaned.csv"]
        B2 -->|feature_engineering.py| B3["data/transformed/maritime_analytics_transformed.csv"]
        B3 -->|build_star_schema.py| B4["data/transformed/star_schema/ (CSVs)"]
    end

    subgraph Storage & Serving Layer
        B4 -->|SQL Load| C1["SQLite Database (maritime_star_schema.db)"]
    end

    subgraph Semantic Layer
        C1 -->|PBI Connector| D1["Power BI Project (.pbip)"]
        D1 -->|dax_measures/| D2["model.bim (Tabular Model Schema)"]
    end

    subgraph Presentation & Consumption
        D2 --> E1["Power BI Desktop / Service (Dashboards)"]
        B3 --> E2["Streamlit Interactive Web App (dashboard.py)"]
        C1 -->|SQL Queries| E3["Consulting Playbooks & Reports"]
    end

    style B1 fill:#f5f6fa,stroke:#7f8c8d,stroke-width:2px,color:#000
    style B2 fill:#dcdde1,stroke:#7f8c8d,stroke-width:2px,color:#000
    style B3 fill:#ffeaa7,stroke:#e1b12c,stroke-width:2px,color:#000
    style C1 fill:#dff9fb,stroke:#0984e3,stroke-width:2px,color:#000
    style D2 fill:#ffeaa7,stroke:#f1c40f,stroke-width:2px,color:#000
```

---

## 2. Reporting Architecture

The reporting architecture establishes how analytical insights flow from raw facts to executive decision support:

```mermaid
flowchart LR
    A["fact_emissions (SQLite)"] -->|Import Mode| B["Power BI Semantic Model"]
    C["DAX Measures Library"] -->|On-The-Fly Metrics| B
    B --> D1["Page 1: Executive Overview"]
    B --> D2["Page 2: Fuel Analytics"]
    B --> D3["Page 3: Fleet Performance"]
    B --> D4["Page 5: Sustainability Scorecard"]
    B --> D5["Page 6: What-If Carbon Tax Simulator"]
    
    D1 & D5 --> E1["CSO / C-Suite Board Reports"]
    D2 & D3 --> E2["VP Operations / Fleet Managers"]
    D4 --> E3["ESG Rating Agencies / Supply Chain Managers"]

    style B fill:#ffeaa7,stroke:#f1c40f,stroke-width:2px,color:#000
    style E1 fill:#dff9fb,stroke:#0984e3,stroke-width:2px,color:#000
    style E2 fill:#dff9fb,stroke:#0984e3,stroke-width:2px,color:#000
    style E3 fill:#dff9fb,stroke:#0984e3,stroke-width:2px,color:#000
```

* **Data Refresh Sync:** Reporting utilizes a local SQLite connection for local development, which directly mimics the production Snowflake connector using DirectQuery and import composite models.
* **DAX Calculations:** Employs standard time-intelligence and context filters to calculate aggregated metrics like Year-over-Year (YoY) CO₂ reductions and emissions intensity index ratios.
