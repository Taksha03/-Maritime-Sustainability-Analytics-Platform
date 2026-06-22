# Data Dictionary
## Maritime Carbon Emissions Dataset
**Generated:** 2026-06-16 21:02
**Records:** 22,463 | **Columns:** 29 | **Years:** 2018-2024

| # | Column | Type | Non-Null | Null % | Unique | Min | Max | Mean |
|---|---|---|---|---|---|---|---|---|
| 1 | IMO Number | int64 | 22,463 | 0.0% | 3,200 | 9,000,126.00 | 9,999,890.00 | 9,500,525.40 |
| 2 | Name | str | 22,463 | 0.0% | 3,200 | - | - | - |
| 3 | Ship type | str | 22,463 | 0.0% | 15 | - | - | - |
| 4 | Reporting Period | int64 | 22,463 | 0.0% | 7 | 2,018.00 | 2,024.00 | 2,021.00 |
| 5 | Technical efficiency | str | 20,689 | 7.9% | 356 | - | - | - |
| 6 | Port of Registry | str | 22,029 | 1.9% | 55 | - | - | - |
| 7 | Flag State | str | 22,463 | 0.0% | 30 | - | - | - |
| 8 | DoC issuing Authority | str | 22,463 | 0.0% | 30 | - | - | - |
| 9 | Gross tonnage | int64 | 22,463 | 0.0% | 3,157 | 5,163.00 | 229,153.00 | 67,352.29 |
| 10 | Deadweight | float64 | 21,762 | 3.1% | 3,166 | 3,116.00 | 319,931.00 | 85,454.55 |
| 11 | Total fuel consumption [m tonnes] | float64 | 22,463 | 0.0% | 22,307 | 669.54 | 162,386.93 | 14,640.69 |
| 12 | Fuel consumption: HFO [m tonnes] | float64 | 22,463 | 0.0% | 22,239 | 317.32 | 49,901.31 | 9,109.92 |
| 13 | Fuel consumption: LFO [m tonnes] | float64 | 22,463 | 0.0% | 21,730 | 49.76 | 12,414.63 | 1,768.31 |
| 14 | Fuel consumption: MDO [m tonnes] | float64 | 22,463 | 0.0% | 21,430 | 26.34 | 9,025.16 | 1,277.68 |
| 15 | Fuel consumption: MGO [m tonnes] | float64 | 22,463 | 0.0% | 21,704 | 7.06 | 20,783.47 | 2,076.40 |
| 16 | Fuel consumption: LNG [m tonnes] | float64 | 22,463 | 0.0% | 1,669 | 0.00 | 21,685.83 | 250.56 |
| 17 | Total CO₂ emissions [m tonnes] | float64 | 22,463 | 0.0% | 22,368 | 2,110.12 | 202,800.87 | 45,382.48 |
| 18 | CO₂ emissions from all voyages between ports under a MS jurisdiction [m tonnes] | float64 | 22,463 | 0.0% | 22,318 | 475.21 | 81,486.09 | 13,976.80 |
| 19 | CO₂ emissions from all voyages which departed from ports under a MS jurisdiction [m tonnes] | float64 | 22,463 | 0.0% | 22,305 | 455.64 | 75,096.52 | 14,237.44 |
| 20 | CO₂ emissions from all voyages to ports under a MS jurisdiction [m tonnes] | float64 | 22,463 | 0.0% | 22,302 | 584.88 | 78,090.58 | 14,220.06 |
| 21 | CO₂ emissions which occurred within ports under a MS jurisdiction at berth [m tonnes] | float64 | 22,463 | 0.0% | 21,957 | 80.59 | 19,960.04 | 2,948.18 |
| 22 | Annual Total time spent at sea [hours] | float64 | 22,463 | 0.0% | 17,433 | 2,880.40 | 10,046.80 | 6,609.47 |
| 23 | Annual average time spent at sea per voyage [hours] | float64 | 21,372 | 4.9% | 3,977 | 52.90 | 626.20 | 207.02 |
| 24 | Total distance travelled [n miles] | float64 | 22,463 | 0.0% | 22,212 | 16,481.90 | 236,160.20 | 103,421.00 |
| 25 | Monitoring Method | str | 22,463 | 0.0% | 4 | - | - | - |
| 26 | Annual average Fuel consumption per distance [kg / n mile] | float64 | 22,463 | 0.0% | 22,312 | 6.14 | 1,785.61 | 158.83 |
| 27 | Annual average Fuel consumption per transport work [g / (m tonnes · n miles)] | float64 | 19,783 | 11.9% | 16,765 | 0.09 | 290.64 | 5.58 |
| 28 | Annual average CO₂ emissions per distance [kg CO₂ / n mile] | float64 | 22,463 | 0.0% | 22,368 | 19.35 | 5,607.21 | 497.88 |
| 29 | Annual average CO₂ emissions per transport work [g CO₂ / (m tonnes · n miles)] | float64 | 19,676 | 12.4% | 18,602 | 0.28 | 912.59 | 17.70 |

---

*Auto-generated from data profiling pipeline*
