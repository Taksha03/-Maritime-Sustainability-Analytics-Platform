# Maritime Sustainability Analytics Platform

## Business Problem

The maritime industry contributes significantly to global carbon emissions and faces increasing regulatory pressure through ESG reporting requirements and emissions trading schemes. Organizations need data-driven tools to monitor emissions, evaluate sustainability performance, forecast future exposure, and identify operational and financial optimization opportunities.

## Solution

This project delivers an end-to-end sustainability intelligence platform using Python, SQL, dimensional data modeling, forecasting, ESG analytics, and business intelligence principles.

The platform enables organizations to:

* Monitor vessel emissions
* Evaluate sustainability performance
* Analyze carbon risk exposure
* Forecast future emissions
* Support ESG reporting initiatives
* Identify efficiency improvement opportunities

## Key Outcomes

• Built a maritime sustainability analytics platform using real-world emissions data.

• Designed a dimensional data model for business intelligence reporting.

• Developed forecasting models to estimate future emissions exposure through 2030.

• Created ESG reporting and carbon risk analysis workflows.

• Designed Power BI KPI frameworks and reporting architecture.

---

## 📋 Table of Contents
1. [Business Problem](#business-problem)
2. [Solution](#solution)
3. [Key Outcomes](#key-outcomes)
4. [Dataset Overview](#-dataset-overview)
5. [Solution Architecture](#-solution-architecture)
6. [Data Modeling (Star Schema)](#-data-modeling-star-schema)
7. [SQL Analytics](#-sql-analytics)
8. [Feature Engineering](#-feature-engineering)
9. [Predictive Forecasting](#-predictive-forecasting)
10. [ESG Reporting & Insights](#-esg-reporting--insights)
11. [Power BI Architecture](#-power-bi-architecture)
12. [Strategic Business Recommendations](#-strategic-business-recommendations)
13. [Technology Stack](#-technology-stack)
14. [Repository Structure](#-repository-structure)
15. [Resume Value](#-resume-value)
16. [Future Enhancements](#-future-enhancements)

---

---

## 📊 Dataset Overview

The platform is built upon historical records aligned with the official **EU Maritime MRV (Monitoring, Reporting, and Verification)** database published by the European Maritime Safety Agency (EMSA).
* **Scope:** 22,463 records, ~3,200 unique merchant vessels.
* **Temporal Range:** 7 years of operational reporting.
* **Key Attributes:** Ship type, flag state, gross tonnage, fuel consumption (HFO, LFO, MDO, MGO, LNG), distance traveled, hours at sea, and at-berth emissions.
* **Sample Preview:** A representative sample of the transformed dataset is provided at [data/sample/sample_emissions.csv](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/data/sample/sample_emissions.csv).

---

## 🏗️ Solution Architecture

The platform implements an **ELT (Extract, Load, Transform) Pipeline** designed for data cleanliness, logical transformations, and relational serving:

* **Ingestion & Quality:** Standardizes raw columns, removes duplicates, caps outliers using IQR methods, and imputes missing specifications using ship-type median benchmarks.
* **Analytical Database:** Persists processed data in SQLite, indexing key foreign relations for fast analytical joins.
* **BI Semantic Layer:** Serves structured schemas and DAX calculations to support business reporting workflows.

---

## 🗄️ Data Modeling (Star Schema)

The data model is structured as a relational **Star Schema** to minimize data redundancy, establish clear business entities, and optimize dashboard slicing speeds:

* **Central Fact Table:**
  * `fact_emissions`: Contains measured facts (CO₂ emissions, fuel consumption, distance, time, calculated ETS costs, sustainability score, and CII ratings).
* **Dimension Tables:**
  * `dim_vessel`: Hull parameters (IMO, vessel name, ship type, gross tonnage, deadweight class).
  * `dim_operator`: Shipping company management, HQ locations, and operator types.
  * `dim_route`: Voyage metrics (total distance, sea hours, avg speed, speed category).
  * `dim_port`: Registration registries, certifying authorities, and monitoring formats.
  * `dim_fuel`: Fuel mix compositions and LNG share metrics.
  * `dim_time`: Calendar attributes.
  * `dim_flag_state`: Flag state registrations (e.g., Panama, Liberia, Malta).

The visual relations and foreign key coordinates are fully documented in the [architecture/star_schema.md](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/architecture/star_schema.md) file.

---

## 🔍 SQL Analytics

The repository includes a rich library of business intelligence queries partitioned into core queries and advanced analytics:

* **Core Business Queries ([sql/business_queries.sql](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/sql/business_queries.sql)):**
  * Total fleet emissions and fuel consumption trends by year.
  * Emissions contribution and intensity averages by vessel type.
  * Top 20 highest-emitting vessels and top 20 most efficient hulls.
  * Fleet concentration analysis (Pareto Principle check: top 24.4% of vessels produce 50% of emissions).
* **Advanced Analytics ([sql/advanced_analytics.sql](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/sql/advanced_analytics.sql)):**
  * EU ETS phase-in cost liabilities (40% vs. 70% vs. 100% cost projections).
  * Fuel transition trends (historical HFO use vs. modern LNG adoption).
  * Speed vs. efficiency analysis (Slow Steaming operational impacts).
  * Operational utilization rates and at-berth port emissions.

---

## ⚙️ Feature Engineering

To support business analysis and scorecard creation, custom features were engineered programmatically:
1. **Sustainability Score (0-100):** A weighted composite score evaluating a ship's operational efficiency (40%), fuel productivity (30%), CII rating (20%), and alternative fuel blend share (10%).
2. **CII Rating Estimate:** Classifies vessels into IMO Carbon Intensity Indicator grades (A to E) using fuel consumption per transport work relative to vessel type thresholds.
3. **Carbon Risk Score:** Identifies high-risk assets by weighting absolute ETS liability against operational CII compliance grades.
4. **YoY Fleet Performance Trends:** Calculates year-over-year percentage improvements in emissions intensity and fuel productivity.

*The feature engineering implementation is located at [src/feature_engineering.py](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/src/feature_engineering.py).*

---

## 📈 Predictive Forecasting

The predictive model forecasts total fleet emissions and compliance gaps through 2030:
* **Models Evaluated:** ARIMA(1, 1, 0) and Gradient Boosted Decision Trees (GBDT).
* **Results:** ARIMA was selected as the best-fit model for long-term linear trends, avoiding GBDT overfitting on sparse annual indices.
* **Key Finding:** Under Business-As-Usual (BAU) trends, the fleet will reach **637.38 Mt CO₂** by 2030, leaving a **157.18 Mt gap** to meet the IMO's target (-30% emissions reduction).
* **Visualization:** The forecast comparison plot is located at [visuals/forecasting/emissions_forecast_2030.png](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/visuals/forecasting/emissions_forecast_2030.png).

---

## 🌿 ESG Reporting & Insights

Our reporting module compiles key operational insights across the fleet:
1. **Emissions Concentration:** The top 24.4% of vessels produce 50% of fleet emissions, and the top 53.2% produce 80%, indicating that carbon mitigation efforts should target the largest container and Ro-Pax vessels.
2. **Stranded Asset Risk:** **23.94% of the fleet (766 vessels)** falls into the *High Stranded Asset Risk* band (classified as CII D or E with projected annual ETS costs exceeding €2.0 Million per vessel).
3. **Speed & Scale Dynamics:** Design speed optimization yields significant efficiency improvements. A fleet-wide 10% speed reduction (slow steaming) reduces carbon emissions and ETS tax exposure by **12.30%** (saving **€1.48 Billion** annually).

*Consolidated business summaries are available at [reports/executive_summary.md](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/reports/executive_summary.md) and [reports/esg_summary.md](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/reports/esg_summary.md).*

---

## 📊 Power BI Architecture

Power BI dashboard design, KPI framework, DAX measures, reporting architecture, and dashboard specifications were developed as part of the project.

Interactive dashboard pages and screenshots will be published in a future repository update.

### Core Serving Resources:
* **DAX Measures Library ([powerbi/measures.dax](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/powerbi/measures.dax)):** 14 production-ready DAX formulas including `Total CO₂ Emissions`, `CII D/E Rated Vessels Share (%)`, `Fleet EEOI`, `YoY Emissions Change`, and `Alternative Fuel Share (%)` mapped to raw database fields.
* **Visual Specifications & Layout Guide ([powerbi/dashboard_guide.md](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/powerbi/dashboard_guide.md)):** Detailed blueprint outlining canvas parameters (16:9), color palette coordinates, visual grids for 6 dashboards, tooltip hover card setups, and drill-through targets.

---

## 💡 Strategic Business Recommendations

Based on SQL and Python data analytics, the platform outlines three key recommendations for maritime logistics executives:
1. **Implement Operational Slow Steaming:** Capping container ships at 18 knots and bulk carriers at 12 knots immediately cuts absolute opex costs and reduces emissions by **12.3%**.
2. **Target Retrofits on Stranded Hulls:** Direct efficiency retrofits (e.g., air lubrication, propulsion ducts) specifically to the 766 high-risk vessels to transition them to a compliant CII rating.
3. **Establish Alternative Fuel Contracts:** Secure long-term off-take agreements for LNG and biofuel blends to meet upcoming FuelEU Maritime GHG intensity mandates, mitigating future carbon taxes.

*Read the full recommendations in [reports/recommendations.md](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/reports/recommendations.md).*

---

## 🛠️ Technology Stack

* **Data Engineering & ETL:** Python (pandas, NumPy, Pathlib)
* **Analytical Database:** SQL (SQLite, ANSI SQL)
* **Time-Series Forecasting:** ARIMA, OLS Modeling
* **Data Visualization:** Matplotlib, Seaborn
* **Business Intelligence:** Power BI (DAX, Star Schema Modeling, Tabular Model Specifications)

---

## 📁 Repository Structure

```
project_root/
├── README.md                           # Recruiter-focused overview and project roadmap
├── requirements.txt                    # Python environment packages
├── .gitignore                          # Excludes local databases, caches, and raw CSV files
│
├── architecture/                       # System design & database documentation
│   ├── solution_architecture.md        # ETL pipelines and cloud scaling blueprints
│   ├── data_lineage.md                 # Column-level data lineages
│   └── star_schema.md                  # Dimensional star schema keys and mappings
│
├── data/                               # Serving data directory
│   ├── sample/
│   │   └── sample_emissions.csv        # Small representative dataset preview
│   └── data_dictionary.md              # Column-level definitions and data types
│
├── notebooks/                          # Interactive analysis notebooks
│   ├── data_analysis.ipynb             # Ingest, cleaning, quality checks, and EDA
│   └── business_insights.ipynb         # Features, SQL joins, and forecasts
│
├── src/                                # Active Python script pipelines
│   ├── data_cleaning.py                # Handles missingness, dupes, and outliers
│   ├── feature_engineering.py          # Computes ESG scorecards, CII ratings, and ETS opex
│   └── predictive_analytics.py         # Trains models and projects emissions to 2030
│
├── sql/                                # Database query assets
│   ├── schema.sql                      # Star Schema table definitions (DDL)
│   ├── business_queries.sql            # Queries 1-25 (basic aggregates & rankings)
│   └── advanced_analytics.sql          # Queries 26-45 (CTEs, window functions, and logic)
│
├── powerbi/                            # Business Intelligence semantic layer assets
│   ├── measures.dax                    # Tabular DAX measure library (raw names)
│   └── dashboard_guide.md              # Color codes, visual blueprints, page configurations
│
├── visuals/                            # Generated visual deliverables
│   ├── forecasting/
│   │   └── emissions_forecast_2030.png # Projections line chart to 2030
│   ├── maps/                           # Geospatial carbon overlays
│   └── analysis/                       # Cohort trends and regression charts
│
├── reports/                            # Stakeholder playbooks and reports
│   ├── executive_summary.md            # Board executive summary scorecard
│   ├── esg_summary.md                  # CII compliance and flag-state ratings
│   └── recommendations.md              # Carbon mitigation opex recommendations
│
└── career_portfolio/                   # Portfolio showcase assets
    ├── recruiter_pack.md               # STAR interview answers and resume highlights
    └── project_elevator_pitch.md       # Elevator pitches (30-second and 2-minute drafts)
```

---

## 👔 Resume Value

Developing this platform demonstrates key competencies highly sought by data and BI hiring managers:
* **Dimensional Modeling:** Practical experience designing Star Schemas, managing surrogate keys, and structuring active relationships (1:many, 1:1) in databases.
* **Advanced SQL:** Writing production-grade analytical queries using Common Table Expressions (CTEs), window ranking functions, conditional aggregates, and performance indexes.
* **Operational Business Impact:** Translating raw regulatory indicators (IMO CII, EU ETS) into financial carbon cost risk values and strategic opex saving scenarios.
* **End-to-End Execution:** Developing the complete pipeline from raw CSV ingestion to feature engineering, time-series projections, and structured BI reporting layers.

---

## 🔮 Future Enhancements

* **Database Scalability:** Migrate the SQLite backend to Snowflake using a Medallion Architecture (Bronze $\rightarrow$ Silver $\rightarrow$ Gold data tables) populated via Azure Data Factory.
* **Dynamic Scenarios in serving layer:** Build dynamic What-If parameters in the reporting layer to allow interactive, direct adjustments to biofuel ratios and speed constraints.
* **Machine Learning Forecaster:** Integrate Prophet or LSTM forecasting models once daily-resolution fuel telemetry datasets become available.
