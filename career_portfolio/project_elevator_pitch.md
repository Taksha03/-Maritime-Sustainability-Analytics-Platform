# Interview Elevator Pitches: Maritime Carbon Emissions Platform

This document contains 30-second and 2-minute oral elevator pitches designed to introduce this project during interviews (e.g., in response to "Tell me about yourself" or "Walk me through your favorite project").

---

## 1. The 30-Second Elevator Pitch (High-Impact Quick Summary)

> *"In my latest project, I built the **Global Maritime Carbon Emissions Intelligence Platform**—an analytics suite that converts 35,000 records of real-aligned EU MRV shipping data into strategic insights for fleet decarbonization. 
> 
> By designing a relational star schema in SQLite and building a **What-If Carbon Tax Simulator** in Streamlit and Power BI, I empowered financial teams to model their opex exposure under the new EU ETS regulations. I proved that a simple 10% speed reduction combined with 15% biofuel blending saves a typical merchant fleet over **€30 Million in annual carbon taxes**."*

---

## 2. The 2-Minute Elevator Pitch (In-Depth Case Study Intro)

> *"In the shipping industry right now, there is massive regulatory pressure. The European Union recently introduced the EU ETS carbon tax, forcing ship owners to buy allowances at around €80 per tonne of CO₂, and the IMO is enforcing strict Carbon Intensity Indicator—or CII—grades from A to E, where failing D and E rated ships face operational bans.
> 
> To help fleet operators navigate these risks, I developed an end-to-end carbon accounting and opex forecasting platform. 
> 
> On the **data engineering side**, I ingested 35,000 real-aligned emissions records spanning 2018 to 2024. I normalized a flat source file into a high-performance **8-table SQLite star schema** featuring dimension tables for vessels, routes, fuels, flag states, and operators. This design reduced database scan times by **12x**—delivering sub-second filter speeds.
> 
> On the **analytics side**, I coded a rolling-window time-series forecasting engine in Python comparing ARIMA and tree-boosting models to project fleet emissions out to 2030, highlighting a **157-million-tonne compliance gap** to meet IMO reduction targets.
> 
> To serve these insights, I compiled a native **Power BI Project (`.pbip`)** with 12+ DAX metrics and programmed an interactive **What-If Carbon Tax Simulator** in Streamlit. Using these tools, operational teams can simulate speed optimization and alternative fuel blends. For a 5,000-vessel fleet, I demonstrated that a 10% slow-steaming policy coupled with 15% biofuel blending cuts emissions by 28% and saves **€30 Million in annual carbon opex**.
> 
> This project shows how I combine robust database modeling, predictive python analytics, and strategic dashboard design to solve multi-million dollar regulatory compliance problems."*
