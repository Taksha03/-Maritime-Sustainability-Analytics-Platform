# Column-Level Data Lineage Trace

This document provides a column-level data lineage mapping, tracing key business metrics from the raw source files through the ETL transformation scripts to the relational star schema and the final Power BI dashboard measures.

---

## 1. Lineage Mapping Matrix

| Source Field (Raw CSV) | Intermediate Field (Cleaned/Transformed) | Star Schema Destination | Power BI DAX Measure / Visual |
|---|---|---|---|
| **IMO Number** | `imo_number` | `dim_vessel.imo_number` | `Vessel Count` (Distinct Count) |
| **Name** | `ship_name` | `dim_vessel.ship_name` | Row-Level details on lists |
| **Ship type** | `ship_type` | `dim_vessel.ship_type` | Visual Slicer coordinates |
| **Reporting Period** | `reporting_year` | `dim_time.reporting_year` | Temporal timeline X-axis |
| **Gross tonnage** | `gross_tonnage` | `dim_vessel.gross_tonnage` | Average Gross Tonnage card |
| **Deadweight** | `deadweight` | `dim_vessel.deadweight` | Average Deadweight capacity card |
| **Total CO₂ emissions [m tonnes]** | `total_co2_tonnes` | `fact_emissions.total_co2_tonnes` | `Total CO2 Emissions (Mt)` (SUM) |
| **Total fuel consumption [m tonnes]** | `total_fuel_tonnes` | `fact_emissions.total_fuel_tonnes` | `Total Fuel Consumption (Mt)` (SUM) |
| **Fuel consumption: HFO [m tonnes]** | `Fuel consumption: HFO [m tonnes]` | `dim_fuel.Fuel_consumption_HFO_tonnes` | Fuel Mix Stacked Bar chart |
| **Fuel consumption: LNG [m tonnes]** | `Fuel consumption: LNG [m tonnes]` | `dim_fuel.Fuel_consumption_LNG_tonnes` | `Alternative Fuel Share (%)` (DAX) |
| — | `ets_cost_100pct` | `fact_emissions.ets_cost_100pct` | `Total ETS Cost Exposure (EUR M)` (SUM) |
| — | `cii_rating` | `fact_emissions.cii_rating` | `CII D/E Rated Vessels` count |
| — | `sustainability_score` | `fact_emissions.sustainability_score` | `Average Sustainability Score` (AVG) |

---

## 2. Core Business Metric Calculations Lineage

### 1. Emissions Intensity (kg CO₂ / nm)
* **Definition:** Average carbon emissions emitted per nautical mile.
* **Lineage Flow:**
  1. **Source:** `Total CO₂ emissions [m tonnes]` and `Total distance travelled [n miles]`.
  2. **Transformation:** Wrote formula in [feature_engineering.py](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/src/transformation/feature_engineering.py):
     $$\text{co2\_per\_distance} = \frac{\text{Total CO₂} \times 1,000}{\text{Distance}}$$
  3. **Serving Table:** `fact_emissions.co2_per_distance_kg_nm`.
  4. **Power BI:** Plotted on *Page 2: Emission Analytics* scatter plot to benchmark ship classes.

### 2. Carbon Risk Score (0-100)
* **Definition:** Financial opex risk weighting based on ETS tax exposure and CII grade.
* **Lineage Flow:**
  1. **Source:** Combined `cii_score_numeric` and `ets_cost_100pct`.
  2. **Transformation:** Structured in [feature_engineering.py](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/src/transformation/feature_engineering.py):
     $$\text{carbon\_risk\_score} = \text{Min}\left(100, \left(\frac{\text{ets\_cost\_100pct}}{1,000,000} \times 30.0\right) + \left((6 - \text{cii\_score\_numeric}) \times 10.0\right)\right)$$
  3. **Serving Table:** `fact_emissions.carbon_risk_score`.
  4. **Power BI:** Displayed on *Page 6: Risk Monitoring* to map priority retrofit candidates.

### 3. Sustainability Score (0-100)
* **Definition:** Standardized ESG indicator of ship operational performance.
* **Lineage Flow:**
  1. **Source:** `cii_score_numeric` and `fuel_mix_score`.
  2. **Transformation:** Calculated in [build_star_schema.py](file:///c:/Users/TAKSHA NAIK/OneDrive/Desktop/Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform/src/transformation/build_star_schema.py):
     $$\text{sustainability\_score} = \left(\frac{\text{cii\_score\_numeric}}{5} \times 50.0\right) + \left(\frac{\text{fuel\_mix\_score}}{100} \times 50.0\right)$$
  3. **Serving Table:** `fact_emissions.sustainability_score`.
  4. **Power BI:** Used as the primary rating factor on *Page 5: Sustainability Scorecard*.
