# Power BI Dashboard Design & Implementation Guide

This document combines the technical build specifications and page-by-page design layout specifications for the Global Maritime Carbon Emissions Intelligence Platform in Power BI.

---

# Power BI Dashboard Specification
## Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform

---

## 1. Global Design System & Theme

To match a premium, corporate consulting aesthetic, the dashboard implements a **Sleek Maritime Dark Theme** with glassmorphic cards and subtle micro-borders.

### Color Palette

| Token | Hex Code | Visual Role |
|---|---|---|
| **Primary Canvas Background** | `#0a0f1d` | Main page canvas background |
| **Card / Visual Container Background** | `#13192e` | Individual chart card background (opacity 90%) |
| **Primary Text / Headers** | `#ffffff` | Headings, titles, data labels |
| **Secondary Text / Axis Labels** | `#98a2c2` | Axis text, descriptions, sub-labels |
| **Accent Color (Safe / Clean)** | `#3498db` | High performing segments, A/B CII ratings, standard lines |
| **Highlight Color (Green / Alternative)** | `#2ecc71` | Optimal performance, LNG adoption, target alignment |
| **Alert Color (Medium Risk / Warning)** | `#f39c12` | Compliance watch, C/D CII ratings |
| **Critical Color (High Risk / Penalty)** | `#e74c3c` | Stranded asset risks, E CII ratings, high carbon cost |
| **Gridlines / Borders** | `#202945` | Subtle separator borders |

### Typography

- **Title Fonts**: `Segoe UI Semibold` or `Outfit`
- **Body / Table / Axis Fonts**: `Segoe UI` or `Inter`
- **KPI Display Unit Font**: `Segoe UI Bold` or `DIN`

### Canvas Settings

- **Page Size**: 16:9 widescreen (1280 x 720 pixels)
- **Grid Alignment**: Enabled (8px padding between cards)
- **Global Filters Pane**: Hidden by default (using custom on-canvas filter panel)

### On-Canvas Global Slicers (Top Navigation Bar)

A synchronized navigation panel at the top of every page contains:
- **Reporting Year Slicer**: Dropdown (2018–2024, default = 2024)
- **Vessel Type Slicer**: Multi-select dropdown (All ship types)
- **Flag State Slicer**: Multi-select dropdown (All flags)
- **Vessel Size Slicer**: Multi-select dropdown (All sizes)
- **Reset Filters Button**: Action button linked to bookmarks

---

## 2. Page-by-Page Layout & Visual Blueprint

### Page 1 — Executive Overview
**Objective:** Deliver a high-level fleet dashboard summarizing emissions, financial exposure, compliance state, and year-over-year trends.
**Target Audience:** CSO, CFO, VP of Fleet Operations.

#### Visual Layout Grid
```
┌────────────────────────────────────────────────────────────────────────┐
│                        Top Navigation Bar (Slicers)                     │
├────────────────────────────────────────────────────────────────────────┤
│ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐    │
│ │   Total CO2  │ │ Fleet CII    │ │ Total ETS    │ │ YoY CO2      │    │
│ │   (Mt) KPI   │ │ Avg Rating   │ │ Cost (EUR M) │ │ Change %     │    │
│ └──────────────┘ └──────────────┘ └──────────────┘ └──────────────┘    │
│ ┌──────────────────────────────┐ ┌───────────────────────────────────┐ │
│ │                              │ │                                   │ │
│ │  Total Fleet CO2 Emissions   │ │   CO2 Emissions Composition       │ │
│ │  Trend (2018-2024)           │ │   by Ship Type                    │ │
│ │  (Line & Area Chart)         │ │   (Treemap Visual)                │ │
│ │                              │ │                                   │ │
│ └──────────────────────────────┘ └───────────────────────────────────┘ │
│ ┌──────────────────────────────┐ ┌───────────────────────────────────┐ │
│ │  EU ETS Phased Cost          │ │   Vessels at Stranded Risk        │ │
│ │  Projection (2024-2026+)     │ │   by CII Rating                   │ │
│ │  (Stacked Column Chart)      │ │   (Donut Chart)                   │ │
│ └──────────────────────────────┘ └───────────────────────────────────┘ │
└────────────────────────────────────────────────────────────────────────┘
```

- **KPI Cards (Row 1):**
  - Card 1: `Total CO2 Emissions (Mt)` (Format: `150.8 Mt`)
  - Card 2: `Fleet Average Sustainability Score` / Average CII Rating (Format: `C` or `49.4`)
  - Card 3: `Active ETS Cost Exposure (EUR M)` (Format: `€12,060.9M`)
  - Card 4: `YoY CO2 Change (%)` (Format: `-1.2%` with dynamic green/red conditional coloring)
- **Chart A (Row 2, Left):** Line and Area Chart showing `Total CO2 Emissions (Mt)` on the Y-axis and `Reporting Year` on the X-axis. Area under the curve shaded in accent color (`#3498db` with 20% opacity).
- **Chart B (Row 2, Right):** Treemap showing CO2 emissions breakdown. Categories: `Ship type`, Value: `Total CO2 Emissions (Mt)`. Shows which sectors are responsible for the largest shares of carbon.
- **Chart C (Row 3, Left):** Stacked Column Chart displaying the phased implementation of EU ETS costs. X-axis: `Reporting Year`. Columns show `ets_cost_40pct` (2024), `ets_cost_70pct` (2025), and `ets_cost_100pct` (2026+). Colors range from light orange to deep red.
- **Chart D (Row 3, Right):** Donut Chart representing the share of vessels at stranded asset risk. Slices: `stranded_risk_category` (High, Medium, Watch, Aligned), Value: `Vessel Count`.

---

### Page 2 — Emission Analytics
**Objective:** Provide detailed visual breakdowns of emissions by vessel category, flag state, fuel type, and voyage jurisdiction.
**Target Audience:** Compliance Managers, ESG Analysts, Port Authorities.

#### Visual Layout Grid
```
┌────────────────────────────────────────────────────────────────────────┐
│                        Top Navigation Bar (Slicers)                     │
├────────────────────────────────────────────────────────────────────────┤
│ ┌──────────────────────────────────┐ ┌───────────────────────────────┐ │
│ │                                  │ │                               │ │
│ │  CO2 Emissions & Intensity       │ │  Top 10 Flag States           │ │
│ │  by Ship Type                    │ │  by Total Emissions           │ │
│ │  (Clustered Bar & Line Combo)    │ │  (Horizontal Bar Chart)       │ │
│ │                                  │ │                               │ │
│ └──────────────────────────────────┘ └───────────────────────────────┘ │
│ ┌──────────────────────┐ ┌─────────────────┐ ┌───────────────────────┐ │
│ │                      │ │                 │ │                       │ │
│ │  Fuel Consumption    │ │  Intra-EU vs.   │ │  At-Berth Emissions   │ │
│ │  Mix (Fleetwide)     │ │  Ext-EU Voyage  │ │  by Ship Type         │ │
│ │  (Donut Chart)       │ │  CO2 Share (%)  │ │  (Stacked Bar Chart)  │ │
│ │                      │ │  (Gauge Visual) │ │                       │ │
│ └──────────────────────┘ └─────────────────┘ └───────────────────────┘ │
└────────────────────────────────────────────────────────────────────────┘
```

- **Chart A (Row 1, Left):** Combo Chart (Clustered Column and Line). Columns: `total_co2_tonnes` (Y1). Line: `co2_per_distance_kg_nm` (Y2). X-axis: `Ship type` sorted descending by Y1.
- **Chart B (Row 1, Right):** Horizontal Bar Chart. Y-axis: `Flag State` (Top 10). X-axis: `Total CO2 Emissions (Mt)`. Bars colored by average sustainability score.
- **Chart C (Row 2, Left):** Donut Chart of Fuel Type Mix. Slices: HFO, LFO, MDO, MGO, LNG. Represents alternative fuel adoption vs. legacy fossil fuels.
- **Chart D (Row 2, Center):** Gauge Visual for `Intra-EU CO2 Share (%)`. Min: 0%, Max: 100%. Target value line at 50% average. Shows transit concentration in EU waters.
- **Chart E (Row 2, Right):** Stacked Bar Chart. Y-axis: `Ship type`. X-axis: `co2_at_berth_tonnes` vs. sea voyage emissions. Displays port decarbonization potential (cold ironing opportunity).

---

### Page 3 — Fleet Performance & Benchmarking
**Objective:** Benchmarking individual vessels and operator fleets, highlighting leading and lagging performers.
**Target Audience:** VP of Fleet Operations, Chartering Teams.

#### Visual Layout Grid
```
┌────────────────────────────────────────────────────────────────────────┐
│                        Top Navigation Bar (Slicers)                     │
├────────────────────────────────────────────────────────────────────────┤
│ ┌──────────────────────────────────┐ ┌───────────────────────────────┐ │
│ │                                  │ │  CII Rating Distribution     │ │
│ │  Vessel Speed vs. CO2 Intensity   │ │  by Ship Type                 │ │
│ │  (Scatter Plot with Quadrants)   │ │  (100% Stacked Bar Chart)     │ │
│ │                                  │ │                               │ │
│ └──────────────────────────────────┘ └───────────────────────────────┘ │
│ ┌────────────────────────────────────────────────────────────────────┐ │
│ │                                                                    │ │
│ │  Vessel Performance & Compliance Leaderboard                       │ │
│ │  (Table Visual with KPI Icons and Sparklines)                      │ │
│ │                                                                    │ │
│ └────────────────────────────────────────────────────────────────────┘ │
└────────────────────────────────────────────────────────────────────────┘
```

- **Chart A (Row 1, Left):** Scatter Plot. X-axis: `avg_speed_knots`. Y-axis: `co2_per_distance_kg_nm` (log scale). Legend: `Ship type`. Quadrant lines drawn at speed = 12 knots and intensity median. Bottom-left = highly efficient; top-right = fast, high-emission segment.
- **Chart B (Row 1, Right):** 100% Stacked Bar Chart. Y-axis: `Ship type`. X-axis: Percentage. Slices: `cii_rating` (A, B, C, D, E). Legend colors: A (Green), B (Light Green), C (Yellow), D (Orange), E (Red).
- **Chart C (Row 2):** Leaderboard Table. Columns:
  - `imo_number` (formatted as hyperlink to THETIS MRV portal)
  - `ship_name`
  - `ship_type`
  - `sustainability_score` (conditional color data bar)
  - `cii_rating` (colored circle indicator matching status)
  - `ets_cost_100pct` (currency format)
  - `co2_trend` (arrow icons: green up for improvement, red down for worsening)
  - Sparkline representing the last 3 years of emission intensity.

---

### Page 4 — Operational Efficiency
**Objective:** Analyze operational parameters like ship speed, utilization rate, time spent at sea vs. berth, and fuel productivity.
**Target Audience:** Fleet Operations, Procurement Managers.

#### Visual Layout Grid
```
┌────────────────────────────────────────────────────────────────────────┐
│                        Top Navigation Bar (Slicers)                     │
├────────────────────────────────────────────────────────────────────────┤
│ ┌──────────────────────────────┐ ┌───────────────────────────────────┐ │
│ │                              │ │                                   │ │
│ │  Fuel Productivity Index     │ │   Average Speed vs.               │ │
│ │  Trend (2018-2024)           │ │   Utilization Rate                │ │
│ │  (Line Chart per Ship Type)  │ │   (Scatter Plot)                  │ │
│ │                              │ │                                   │ │
│ └──────────────────────────────┘ └───────────────────────────────────┘ │
│ ┌──────────────────────────────┐ ┌───────────────────────────────────┐ │
│ │  Sea vs. Berth Time Ratio    │ │   Fuel Consumption per Distance   │ │
│ │  by Size Category            │ │   (Violin/Box Plot Grouped)       │ │
│ │  (Clustered Column Chart)    │ │   (Box Plot Visual)               │ │
│ └──────────────────────────────┘ └───────────────────────────────────┘ │
└────────────────────────────────────────────────────────────────────────┘
```

- **Chart A (Row 1, Left):** Line Chart. X-axis: `reporting_year`. Y-axis: `fuel_productivity_nm_per_t` (nm traveled per tonne of fuel). Multiple colored lines for the top 5 vessel types.
- **Chart B (Row 1, Right):** Scatter Plot. X-axis: `utilization_rate` (time at sea %). Y-axis: `avg_speed_knots`. Points colored by `efficiency_quartile` to identify operational sweet spots.
- **Chart C (Row 2, Left):** Clustered Column Chart. X-axis: `vessel_size_category`. Y-axis: Hours. Series: `time_at_sea_hours` (blue) and time at berth (derived from `8760 - time_at_sea_hours`, orange).
- **Chart D (Row 2, Right):** Box Plot Visual showing the dispersion of fuel consumption. Y-axis: `vessel_size_category`. X-axis: `fuel_per_distance_kg_nm`. Outliers visible as points.

---

### Page 5 — Sustainability Scorecard
**Objective:** Provide an audit-ready view of ESG performance, tracking fleet metrics against IMO targets and Poseidon Principles.
**Target Audience:** CSO, Sustainability Auditors, ESG Investors.

#### Visual Layout Grid
```
┌────────────────────────────────────────────────────────────────────────┐
│                        Top Navigation Bar (Slicers)                     │
├────────────────────────────────────────────────────────────────────────┤
│ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐    │
│ │   Avg Fleet  │ │  % IMO 2030  │ │  LNG Vessel  │ │ Green Fleet  │    │
│ │   Score KPI  │ │  Alignment   │ │  Count KPI   │ │  Share (%)   │    │
│ └──────────────┘ └──────────────┘ └──────────────┘ └──────────────┘    │
│ ┌──────────────────────────────┐ ┌───────────────────────────────────┐ │
│ │                              │ │                                   │ │
│ │  IMO 2030 Target Alignment   │ │   Sustainability Grade            │ │
│ │  Gap Analysis                │ │   Composition by Size             │ │
│ │  (Target Gauge Visual)       │ │   (Stacked Column Chart)          │ │
│ │                              │ │                                   │ │
│ └──────────────────────────────┘ └───────────────────────────────────┘ │
│ ┌────────────────────────────────────────────────────────────────────┐ │
│ │  Flag State Benchmarking Matrix                                    │ │
│ │  (Heatmap Table showing Avg Sustainability, CII ratings, Ets cost) │ │
│ └────────────────────────────────────────────────────────────────────┘ │
└────────────────────────────────────────────────────────────────────────┘
```

- **KPI Cards (Row 1):**
  - Card 1: `Average Sustainability Score` (Format: `49.4 / 100`)
  - Card 2: `IMO 2030 Alignment Share (%)` (Format: `12.5%`)
  - Card 3: `LNG Fueled Vessels` (Format: `210 ships`)
  - Card 4: `Alternative Fuel Share (%)` (Format: `1.7%`)
- **Chart A (Row 2, Left):** Target Gauge Visual representing the fleet's carbon intensity reduction progress. Needle = `reduction_achieved_pct`. Target Marker = 20.0% (IMO 2030 target relative to baseline). Red/Yellow/Green bands for progress mapping.
- **Chart B (Row 2, Right):** Stacked Column Chart. X-axis: `vessel_size_category`. Y-axis: Vessel Count. Legend: `sustainability_grade` (A, B, C, D, E). Shows which sizes drive environmental performance.
- **Chart C (Row 3):** Flag State Benchmarking Matrix (Table with conditional formatting). Row: `flag_state`. Columns: `Vessel Count`, `Average Sustainability Score` (gradient fill), `CII D/E Rated Vessels Share (%)` (red data bars), `Average ETS Cost per Vessel` (currency text).

---

### Page 6 — Compliance & Risk Monitoring
**Objective:** Focus exclusively on financial liability under EU ETS, compliance penalties, and stranded asset risk profiles.
**Target Audience:** Compliance Officers, CFO, Fleet Managers.

#### Visual Layout Grid
```
┌────────────────────────────────────────────────────────────────────────┐
│                        Top Navigation Bar (Slicers)                     │
├────────────────────────────────────────────────────────────────────────┤
│ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐    │
│ │  ETS Cost    │ │  Stranded    │ │  Vessels at  │ │  Potential   │    │
│ │  (EUR M)     │ │  Assets Count│ │  High Risk   │ │  Savings (M) │    │
│ └──────────────┘ └──────────────┘ └──────────────┘ └──────────────┘    │
│ ┌──────────────────────────────┐ ┌───────────────────────────────────┐ │
│ │                              │ │                                   │ │
│ │  Carbon Risk Matrix          │ │   High-Risk Vessels Priority      │ │
│ │  CII Rating vs. Carbon Cost  │ │   Intervention List               │ │
│ │  (Heatmap Grid Visual)       │ │   (Table with Action Prompts)     │ │
│ │                              │ │                                   │ │
│ └──────────────────────────────┘ └───────────────────────────────────┘ │
│ ┌──────────────────────────────┐ ┌───────────────────────────────────┐ │
│ │  EU ETS Liability            │ │   Compliance Gap                  │ │
│ │  by Flag State               │ │   by Ship Type                    │ │
│ │  (Horizontal Bar Chart)      │ │   (Clustered Column Chart)        │ │
│ └──────────────────────────────┘ └───────────────────────────────────┘ │
└────────────────────────────────────────────────────────────────────────┘
```

- **KPI Cards (Row 1):**
  - Card 1: `Total ETS Cost Exposure (EUR M)` (Format: `€12,060.9M`)
  - Card 2: `Stranded Asset Risk Vessels` (Format: `972 ships`)
  - Card 3: `High Carbon Risk Vessels` (Format: `4,480 ships`)
  - Card 4: `Cost Savings from Combined Initiative` (Format: `€3,042.3M` based on scenario outputs)
- **Chart A (Row 2, Left):** Heatmap Matrix Visual showing count of vessels by `cii_rating` (rows) and `ets_cost_100pct` (columns, binned). High risk cell (D/E rated and >1.5M EUR) highlighted with thick crimson border.
- **Chart B (Row 2, Right):** Actionable table listing high-risk priority targets. Columns: `ship_name`, `ship_type`, `cii_rating`, `ets_cost_100pct`, `carbon_risk_score`. Sorted descending by carbon risk score. Action column: "Retrofit Target" for D/E and high cost.
- **Chart C (Row 3, Left):** Horizontal Bar Chart. Y-axis: `Flag State` (Top 10). X-axis: `Total ETS Cost Exposure (EUR M)`. Bars colored by CII D/E rating share.
- **Chart D (Row 3, Right):** Clustered Column Chart. X-axis: `Ship type`. Y-axis: Counts. Grouped columns show `Vessel Count` vs. `CII D/E Rated Vessels`.

---

## 3. Drill-Through and Tooltip Strategy

### Interactive Tooltips (Hover Cards)

When hovering over any ship data point in the charts, a **Custom Tooltip Page** is displayed:
- **Title:** `ship_name` (IMO: `imo_number`)
- **Key Cards:** CII Rating (`cii_rating`), Sustainability Grade (`sustainability_grade`), Annual Carbon Cost (`ets_cost_100pct`).
- **Gauge:** Utilization Rate (`utilization_rate`) vs. fleet type average.
- **Text:** DoC Issuing Authority and Flag State.

### Detail Drill-Through Page

Right-clicking on a vessel segment, flag state, or individual vessel redirects to a **Vessel Deep-Dive Page**:
- Displays full longitudinal data (2018–2024 trends).
- Charts showing emissions trends, fuel type shift over time, speed trends, and a year-over-year percentage comparison list.
- Contains direct action buttons to export data for compliance submissions.


---

# Power BI Dashboard Build & Implementation Guide

This guide details the step-by-step technical implementation instructions for configuring, structuring, and launching the 7-page maritime carbon emissions dashboard in Microsoft Power BI Desktop.

---

## 1. Data Connection & Relationship Model Configuration

### Database Connection Setup
1. Open **Power BI Desktop**.
2. Select **Get Data** $\rightarrow$ **ODBC** or **SQLite** (if using the SQLite ODBC Driver) or use **Python Script** to load the database tables directly.
3. Query the following tables from `data/maritime_star_schema.db`:
   - `fact_emissions`
   - `dim_vessel`
   - `dim_operator`
   - `dim_route`
   - `dim_port`
   - `dim_fuel`
   - `dim_time`
   - `dim_flag_state`

### Relationship Settings
Switch to the **Model View** and establish the relationship coordinates:

| From Table (Fact) | From Column | To Table (Dimension) | To Column | Cardinality | Cross Filter Direction |
|---|---|---|---|---|---|
| `fact_emissions` | `vessel_key` | `dim_vessel` | `vessel_key` | Many to One ($*:1$) | Single |
| `fact_emissions` | `operator_key` | `dim_operator` | `operator_key` | Many to One ($*:1$) | Single |
| `fact_emissions` | `route_key` | `dim_route` | `route_key` | Many to One ($*:1$) | Single |
| `fact_emissions` | `port_key` | `dim_port` | `port_key` | Many to One ($*:1$) | Single |
| `fact_emissions` | `fuel_key` | `dim_fuel` | `fuel_key` | Many to One ($*:1$) | Single |
| `fact_emissions` | `time_key` | `dim_time` | `time_key` | Many to One ($*:1$) | Single |
| `fact_emissions` | `flag_state_key` | `dim_flag_state` | `flag_state_key`| Many to One ($*:1$) | Single |

---

## 2. Setting Up What-If Parameter Sliders

For *Page 7: Carbon Tax Simulator*, configure the sliding what-if inputs using the **Modeling** tab in Power BI:

### 1. Carbon Price Parameter
* **Action:** Select **New Parameter** $\rightarrow$ **Numeric Range**.
* **Settings:**
  - Name: `Carbon Price Value`
  - Data Type: `Decimal number`
  - Minimum: `40`, Maximum: `250`, Increment: `5`, Default: `80`
* **Generated DAX:**
  ```dax
  Carbon Price Value = GENERATESERIES(40, 250, 5)
  Carbon Price Value Value = SELECTEDVALUE('Carbon Price Value'[Carbon Price Value], 80)
  ```

### 2. Speed Reduction Parameter
* **Action:** Select **New Parameter** $\rightarrow$ **Numeric Range**.
* **Settings:**
  - Name: `Speed Reduction Value`
  - Data Type: `Decimal number`
  - Minimum: `0`, Maximum: `25`, Increment: `1`, Default: `10`
* **Generated DAX:**
  ```dax
  Speed Reduction Value = GENERATESERIES(0, 25, 1)
  Speed Reduction Value Value = SELECTEDVALUE('Speed Reduction Value'[Speed Reduction Value], 10)
  ```

### 3. Biofuel Blending Parameter
* **Action:** Select **New Parameter** $\rightarrow$ **Numeric Range**.
* **Settings:**
  - Name: `Biofuel Blend Value`
  - Data Type: `Decimal number`
  - Minimum: `0`, Maximum: `50`, Increment: `5`, Default: `15`
* **Generated DAX:**
  ```dax
  Biofuel Blend Value = GENERATESERIES(0, 50, 5)
  Biofuel Blend Value Value = SELECTEDVALUE('Biofuel Blend Value'[Biofuel Blend Value], 15)
  ```

---

## 3. Creating Custom Page Tooltips

To display vessel detail tooltips on hover actions:
1. Create a new page named **Vessel Detail Tooltip**.
2. Go to the **Format Page** settings pane:
   - **Page Information:** Set **Tooltip** to **On**.
   - **Canvas Settings:** Set Type to **Tooltip** ($320 \times 240$ pixels).
3. Add a card showing `ship_name` and metrics like `Average Sustainability Score` and `cii_rating`.
4. Bind this tooltip: Select a visual on *Page 5: Sustainability Scorecard*, go to **Format Visual** $\rightarrow$ **General** $\rightarrow$ **Tooltips** $\rightarrow$ Set Page to `Vessel Detail Tooltip`.

---

## 4. Configuring Drill-Through Target Pages

To allow drill-throughs from flag state aggregations to specific vessel breakdowns:
1. Create a new page named **Flag State Detail**.
2. Drag `dim_flag_state.flag_state` into the **Drill-Through Filters** bucket in the visualization pane.
3. Configure a detailed table visual on this page showing lists of vessels registered to the selected flag.
4. When a user right-clicks a flag segment on *Page 1: Executive Overview*, Power BI automatically displays the option to navigate to the `Flag State Detail` page, carrying the filter context forward.

