# Executive Summary Report
## Strategic Carbon Intelligence & Compliance Roadmap
**To:** The Executive Board and Sustainability Committee  
**From:** Taksha Naik, Analytics Lead & Business Intelligence Consultant  
**Date:** June 16, 2026  

---

### 1. Context & Business Challenge
The global maritime shipping industry carries **~90% of world trade** but produces **2–3% of global greenhouse gas emissions**. Fleet operators face immediate, severe regulatory and financial pressures under the European Union’s **Fit for 55** package:
- **EU ETS (Emissions Trading System):** Shipping is subject to a carbon tax (€80/t CO₂) phased in at 40% in 2024 → 70% in 2025 → 100% in 2026.
- **IMO CII (Carbon Intensity Indicator):** Operational efficiency ratings (A–E) penalize vessels with D or E grades, restricting access to charter markets.
- **CSRD (Corporate Sustainability Reporting Directive):** Demands Scope 3 carbon disclosures for international supply chains.

This project delivers an enterprise-grade analytics foundation by consolidating 7 years of EU MRV emissions data (**22,400 records, 3,200 vessels**) into a structured intelligence platform to guide capital allocation and compliance management.

---

### 2. Core Findings
Our data pipelines, SQL queries, and Python advanced analytics models have revealed three critical insights:

#### A. Disproportionate Carbon Concentration (Pareto Principle)
Fleet emissions are highly concentrated:
- The **top 24.4% of vessels** generate **50% of emissions**.
- The **top 53.2% of vessels** generate **80% of emissions**.
- Target interventions on these high-emitting segments (primarily large Container ships and Ro-Pax vessels) will yield maximum impact.

#### B. High Stranded Asset Risk
A significant portion of the fleet is financially and operationally vulnerable:
- **23.94% (766 vessels)** fall into the **High Stranded Asset Risk** category, exhibiting poor CII ratings (D or E) and annual ETS costs exceeding **€2.0 Million** per vessel.
- **6.44% (206 vessels)** are at **Medium Stranded Risk** (CII D/E, ETS cost €0.5M–€2M).
- Immediate retrofits or engine de-rating are required to prevent these vessels from becoming uncharterable and unprofitable.

#### C. Operational Drivers of Sustainability
OLS multiple linear regression shows that vessel design speed and sea utilization rate are the strongest drivers of composite sustainability scores:
- **Average Speed (Coeff: +13.53):** Larger, modern vessels designed for higher speeds achieve superior structural efficiency per transport work (g CO₂ / tonne-nm), despite higher absolute fuel consumption.
- **Utilization Rate (Coeff: +3.74):** High sea time ratios improve annual design performance, indicating that route scheduling and reducing port/anchorage congestion are key.
- **Scale Limits (Coeff: -1.95):** Size increases beyond Panamax scale show diminishing marginal efficiency gains within specific ship type classes.

---

### 3. Decarbonization Pathways (Scenario Analysis)
We modeled four mitigation scenarios against the 2024 baseline of **150.8 Mt CO₂** and **€12.06 Billion** in full ETS cost:

1. **Port Shore Power (50% berth emissions cut):** Reduces emissions by **3.25%**, saving **€392.37 Million** annually.
2. **Alternative Fuel Blend (20% biofuel/LNG transition):** Reduces emissions by **9.44%**, saving **€1.14 Billion** annually.
3. **Slow Steaming (10% fleet speed reduction):** Reduces emissions by **12.30%**, saving **€1.48 Billion** annually.
4. **Combined Clean Initiative (All three measures):** Reduces emissions by **25.22%**, saving **€3.04 Billion** annually and bringing the fleet into compliance with the IMO 2030 intensity target.

```
Baseline Fleet CO2: ── 150.8 Mt ───────────────────────────────────────── (Full ETS Liability: €12.06 Billion)
Slow Steaming Cut:   ── 132.2 Mt (-12.3%) ─────────────────────────────── (Carbon Savings: €1.48 Billion)
Alternative Fuel:    ── 136.5 Mt (-9.4%)  ─────────────────────────────── (Carbon Savings: €1.14 Billion)
Combined Clean:      ── 112.7 Mt (-25.2%) ─────────────────────────────── (Carbon Savings: €3.04 Billion)
```

---

### 4. Strategic Actions
1. **Enforce Fleet Speed Caps:** Cap speed at 12 knots for dry bulk and tankers, and 18 knots for container ships (implementing slow steaming instantly).
2. **Retrofit Stranded Assets:** Target Mewis ducts and hull air lubrication on the 766 high-risk vessels to lift their ratings from D/E to C.
3. **Contract Green Biofuels:** Secure long-term off-take agreements for low-carbon marine fuel blends to meet upcoming FuelEU Maritime mandates.
4. **Deploy Power BI Dashboard:** Roll out the dashboard to enable real-time tracking of operational metrics by operations, finance, and sustainability departments.
