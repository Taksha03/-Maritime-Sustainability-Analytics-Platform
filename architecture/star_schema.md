# Dimensional Architecture: Relational Star Schema

This document details the architecture, schemas, primary keys (PK), foreign keys (FK), and cardinalities of the **Enterprise Star Schema** model designed for the Global Maritime Carbon Emissions Intelligence Platform.

---

## 1. Relational Model Schema Design

The dimensional model is organized as a star schema consisting of **7 dimension tables** and **1 central facts table**, optimized to eliminate data redundancy and reduce analytical query scan times.

```mermaid
erDiagram
    fact_emissions }|--|| dim_vessel : "links vessel_key"
    fact_emissions }|--|| dim_operator : "links operator_key"
    fact_emissions }|--|| dim_route : "links route_key"
    fact_emissions }|--|| dim_port : "links port_key"
    fact_emissions }|--|| dim_fuel : "links fuel_key"
    fact_emissions }|--|| dim_time : "links time_key"
    fact_emissions }|--|| dim_flag_state : "links flag_state_key"

    fact_emissions {
        int vessel_key FK
        int operator_key FK
        int route_key FK
        int port_key FK
        int fuel_key FK
        int time_key FK
        int flag_state_key FK
        float total_co2_tonnes
        float total_fuel_tonnes
        float ets_cost_100pct
        float cii_score_numeric
        float sustainability_score
    }
    dim_vessel {
        int vessel_key PK
        int imo_number
        string ship_name
        string ship_type
        int gross_tonnage
        float deadweight
    }
    dim_operator {
        int operator_key PK
        string operator_name
        string operator_headquarters
        string operator_type
    }
    dim_route {
        int route_key PK
        float total_distance_nm
        float time_at_sea_hours
        float avg_speed_knots
        string speed_category
    }
    dim_port {
        int port_key PK
        string port_of_registry
        string doc_authority
        string monitoring_method
    }
    dim_fuel {
        int fuel_key PK
        float lng_share_pct
        float fuel_mix_score
    }
    dim_time {
        int time_key PK
        int reporting_year
    }
    dim_flag_state {
        int flag_state_key PK
        string flag_state
    }
```

---

## 2. Table Specifications & Cardinalities

### Central Fact Table: `fact_emissions`
- **Granularity:** One record per vessel, per voyage profile, per reporting period.
- **Primary Key:** Composite key `(vessel_key, operator_key, route_key, port_key, fuel_key, time_key, flag_state_key)`

| Column Name | Key Type | Data Type | Referencing Table | Cardinality |
|---|---|---|---|---|
| **vessel_key** | FK | `INTEGER` | `dim_vessel.vessel_key` | $\infty : 1$ |
| **operator_key** | FK | `INTEGER` | `dim_operator.operator_key` | $\infty : 1$ |
| **route_key** | FK | `INTEGER` | `dim_route.route_key` | $\infty : 1$ |
| **port_key** | FK | `INTEGER` | `dim_port.port_key` | $\infty : 1$ |
| **fuel_key** | FK | `INTEGER` | `dim_fuel.fuel_key` | $\infty : 1$ |
| **time_key** | FK | `INTEGER` | `dim_time.time_key` | $\infty : 1$ |
| **flag_state_key** | FK | `INTEGER` | `dim_flag_state.flag_state_key` | $\infty : 1$ |
| **total_co2_tonnes** | Fact | `REAL` | — | — |
| **total_fuel_tonnes** | Fact | `REAL` | — | — |
| **co2_intra_eu_tonnes**| Fact | `REAL` | — | — |
| **co2_from_eu_tonnes** | Fact | `REAL` | — | — |
| **co2_to_eu_tonnes** | Fact | `REAL` | — | — |
| **co2_at_berth_tonnes**| Fact | `REAL` | — | — |
| **co2_per_distance_kg_nm**| Fact | `REAL`| — | — |
| **co2_per_work_g_tnm** | Fact | `REAL` | — | — |
| **ets_cost_40pct** | Fact | `REAL` | — | — |
| **ets_cost_70pct** | Fact | `REAL` | — | — |
| **ets_cost_100pct** | Fact | `REAL` | — | — |
| **cii_rating** | Fact | `VARCHAR(1)` | — | — |
| **cii_score_numeric** | Fact | `INTEGER` | — | — |
| **sustainability_score**| Fact | `REAL` | — | — |
| **sustainability_grade**| Fact | `VARCHAR(1)` | — | — |

---

### Dimension Tables

#### 1. `dim_vessel`
* **Objective:** House immutable parameters regarding merchant hulls.
* **Primary Key:** `vessel_key` (Auto-incremented surrogate key)
* **Columns:** `vessel_key` (PK), `imo_number` (UK), `ship_name`, `ship_type`, `gross_tonnage`, `deadweight`, `technical_efficiency`, `vessel_size_category`.

#### 2. `dim_operator`
* **Objective:** Document ship management lines for logistics and supply chain allocations.
* **Primary Key:** `operator_key` (PK)
* **Columns:** `operator_key` (PK), `operator_name` (UK), `operator_headquarters`, `operator_type`.

#### 3. `dim_route`
* **Objective:** Profile route properties such as speeds and distances.
* **Primary Key:** `route_key` (PK)
* **Columns:** `route_key` (PK), `total_distance_nm`, `time_at_sea_hours`, `avg_speed_knots`, `speed_category`.

#### 4. `dim_port`
* **Objective:** Profile port registry details, verifiers, and monitoring formats.
* **Primary Key:** `port_key` (PK)
* **Columns:** `port_key` (PK), `port_of_registry`, `doc_authority`, `monitoring_method`.

#### 5. `dim_fuel`
* **Objective:** Standardize fuel profile matrices.
* **Primary Key:** `fuel_key` (PK)
* **Columns:** `fuel_key` (PK), `Fuel_consumption_HFO_tonnes`, `Fuel_consumption_LFO_tonnes`, `Fuel_consumption_MDO_tonnes`, `Fuel_consumption_MGO_tonnes`, `Fuel_consumption_LNG_tonnes`, `lng_share_pct`, `fuel_mix_score`.

#### 6. `dim_time`
* **Objective:** Define temporal constraints for calendar trend analysis.
* **Primary Key:** `time_key` (PK)
* **Columns:** `time_key` (PK), `reporting_year` (UK).

#### 7. `dim_flag_state`
* **Objective:** Record country-of-registration metrics for regulatory benchmarks.
* **Primary Key:** `flag_state_key` (PK)
* **Columns:** `flag_state_key` (PK), `flag_state` (UK).

---

## 3. Relationship Joins & Cardinality Logic

All relationships from `fact_emissions` to dimensions are modeled as **Many-to-One ($\infty:1$)**, meaning that one dimension row can map to multiple emission facts (representing different reporting years or voyage profiles), but each fact row points to a single unique dimension key.

* **Foreign Key Constraints:** Enforced using standard database cascading rules (`ON DELETE CASCADE`), preventing orphan rows and maintaining database integrity.
* **Index Strategy:** Created multi-column indexes on all FK coordinates inside `fact_emissions` to prevent full-table scans during relational joins, optimizing dashboard slicing latency.
