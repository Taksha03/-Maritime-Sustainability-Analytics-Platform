-- ============================================================
-- Q01_total_emissions_by_year
-- ============================================================
-- Q01: Total CO2 emissions by reporting year
    SELECT
        reporting_year,
        COUNT(*) as vessel_count,
        ROUND(SUM(total_co2_tonnes), 2) as total_co2_tonnes,
        ROUND(SUM(total_co2_tonnes) / 1e6, 2) as total_co2_mt,
        ROUND(AVG(total_co2_tonnes), 2) as avg_co2_per_vessel,
        ROUND(SUM(total_fuel_tonnes), 2) as total_fuel_tonnes
    FROM emissions
    GROUP BY reporting_year
    ORDER BY reporting_year

-- ============================================================
-- Q02_emissions_by_ship_type
-- ============================================================
-- Q02: CO2 emissions breakdown by ship type
    SELECT
        ship_type,
        COUNT(*) as total_records,
        ROUND(SUM(total_co2_tonnes) / 1e6, 2) as total_co2_mt,
        ROUND(AVG(total_co2_tonnes), 2) as avg_co2_per_vessel,
        ROUND(AVG(co2_per_distance_kg_nm), 2) as avg_emission_intensity
    FROM emissions
    GROUP BY ship_type
    ORDER BY total_co2_mt DESC

-- ============================================================
-- Q03_emissions_by_flag_state
-- ============================================================
-- Q03: CO2 emissions by flag state (top 15)
    SELECT
        flag_state,
        COUNT(DISTINCT imo_number) as unique_ships,
        ROUND(SUM(total_co2_tonnes) / 1e6, 2) as total_co2_mt,
        ROUND(AVG(total_co2_tonnes), 2) as avg_co2_per_vessel,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability
    FROM emissions
    GROUP BY flag_state
    ORDER BY total_co2_mt DESC
    LIMIT 15

-- ============================================================
-- Q04_top_20_emitters_latest
-- ============================================================
-- Q04: Top 20 highest CO2 emitting vessels (latest year)
    SELECT
        imo_number,
        ship_name,
        ship_type,
        flag_state,
        ROUND(total_co2_tonnes, 2) as co2_tonnes,
        ROUND(total_fuel_tonnes, 2) as fuel_tonnes,
        cii_rating,
        ROUND(sustainability_score, 1) as sustainability,
        ROUND(ets_cost_100pct, 2) as ets_cost_eur
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    ORDER BY total_co2_tonnes DESC
    LIMIT 20

-- ============================================================
-- Q05_bottom_20_efficient
-- ============================================================
-- Q05: Top 20 most efficient vessels (lowest emission intensity, latest year)
    SELECT
        imo_number,
        ship_name,
        ship_type,
        ROUND(co2_per_distance_kg_nm, 4) as emission_intensity,
        ROUND(sustainability_score, 1) as sustainability,
        cii_rating,
        ROUND(fuel_productivity_nm_per_t, 2) as fuel_productivity
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    ORDER BY co2_per_distance_kg_nm ASC
    LIMIT 20

-- ============================================================
-- Q06_pareto_analysis
-- ============================================================
-- Q06: Pareto analysis — what % of ships produce 80% of emissions (latest year)
    WITH ranked AS (
        SELECT
            imo_number,
            total_co2_tonnes,
            SUM(total_co2_tonnes) OVER (ORDER BY total_co2_tonnes DESC) as cumulative_co2,
            SUM(total_co2_tonnes) OVER () as total_fleet_co2,
            ROW_NUMBER() OVER (ORDER BY total_co2_tonnes DESC) as rank_num,
            COUNT(*) OVER () as total_ships
        FROM emissions
        WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    )
    SELECT
        ROUND(rank_num * 100.0 / total_ships, 1) as ship_percentile,
        ROUND(cumulative_co2 * 100.0 / total_fleet_co2, 1) as cumulative_co2_pct
    FROM ranked
    WHERE cumulative_co2 * 100.0 / total_fleet_co2 >= 80
    ORDER BY rank_num
    LIMIT 1

-- ============================================================
-- Q07_yoy_change_summary
-- ============================================================
-- Q07: Year-over-year CO2 change summary
    SELECT
        reporting_year,
        ROUND(SUM(total_co2_tonnes) / 1e6, 2) as total_co2_mt,
        ROUND(
            (SUM(total_co2_tonnes) - LAG(SUM(total_co2_tonnes)) OVER (ORDER BY reporting_year))
            / LAG(SUM(total_co2_tonnes)) OVER (ORDER BY reporting_year) * 100
        , 2) as yoy_change_pct
    FROM emissions
    GROUP BY reporting_year
    ORDER BY reporting_year

-- ============================================================
-- Q08_covid_impact
-- ============================================================
-- Q08: COVID-19 impact analysis (2019 vs 2020)
    SELECT
        reporting_year,
        COUNT(*) as vessel_count,
        ROUND(SUM(total_co2_tonnes) / 1e6, 2) as total_co2_mt,
        ROUND(AVG(total_distance_nm), 0) as avg_distance,
        ROUND(AVG(time_at_sea_hours), 0) as avg_time_at_sea,
        ROUND(AVG(total_fuel_tonnes), 0) as avg_fuel
    FROM emissions
    WHERE reporting_year IN (2019, 2020)
    GROUP BY reporting_year

-- ============================================================
-- Q09_emission_intensity_by_type_year
-- ============================================================
-- Q09: Emission intensity trend by ship type
    SELECT
        reporting_year,
        ship_type,
        ROUND(AVG(co2_per_distance_kg_nm), 4) as avg_intensity,
        ROUND(MEDIAN(co2_per_distance_kg_nm), 4) as median_intensity
    FROM emissions
    GROUP BY reporting_year, ship_type
    ORDER BY ship_type, reporting_year

-- ============================================================
-- Q10_total_fuel_by_type
-- ============================================================
-- Q10: Fuel consumption breakdown by type and fuel category
    SELECT
        ship_type,
        ROUND(SUM(fuel_hfo_tonnes), 0) as total_hfo,
        ROUND(SUM(fuel_lfo_tonnes), 0) as total_lfo,
        ROUND(SUM(fuel_mdo_tonnes), 0) as total_mdo,
        ROUND(SUM(fuel_mgo_tonnes), 0) as total_mgo,
        ROUND(SUM(fuel_lng_tonnes), 0) as total_lng,
        ROUND(SUM(fuel_hfo_tonnes) * 100.0 / SUM(total_fuel_tonnes), 1) as hfo_pct
    FROM emissions
    GROUP BY ship_type
    ORDER BY total_hfo DESC

-- ============================================================
-- Q11_cii_distribution
-- ============================================================
-- Q11: CII rating distribution by year
    SELECT
        reporting_year,
        cii_rating,
        COUNT(*) as vessel_count,
        ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY reporting_year), 1) as pct
    FROM emissions
    GROUP BY reporting_year, cii_rating
    ORDER BY reporting_year, cii_rating

-- ============================================================
-- Q12_sustainability_by_type
-- ============================================================
-- Q12: Sustainability score by ship type
    SELECT
        ship_type,
        ROUND(AVG(sustainability_score), 1) as avg_score,
        ROUND(MIN(sustainability_score), 1) as min_score,
        ROUND(MAX(sustainability_score), 1) as max_score,
        COUNT(CASE WHEN sustainability_grade LIKE 'A%' THEN 1 END) as grade_a,
        COUNT(CASE WHEN sustainability_grade LIKE 'E%' THEN 1 END) as grade_e
    FROM emissions
    GROUP BY ship_type
    ORDER BY avg_score DESC

-- ============================================================
-- Q13_efficiency_quartile
-- ============================================================
-- Q13: Vessel count by efficiency quartile and ship type
    SELECT
        ship_type,
        efficiency_quartile,
        COUNT(*) as count,
        ROUND(AVG(total_co2_tonnes), 0) as avg_co2,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability
    FROM emissions
    GROUP BY ship_type, efficiency_quartile
    ORDER BY ship_type, efficiency_quartile

-- ============================================================
-- Q14_size_category_performance
-- ============================================================
-- Q14: Performance by vessel size category
    SELECT
        vessel_size_category,
        COUNT(DISTINCT imo_number) as unique_ships,
        ROUND(AVG(total_co2_tonnes), 0) as avg_co2,
        ROUND(AVG(co2_per_distance_kg_nm), 2) as avg_intensity,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability,
        ROUND(AVG(ets_cost_100pct), 0) as avg_ets_cost
    FROM emissions
    GROUP BY vessel_size_category
    ORDER BY avg_co2 DESC

-- ============================================================
-- Q15_monitoring_method_quality
-- ============================================================
-- Q15: Data quality by monitoring method
    SELECT
        monitoring_method,
        COUNT(*) as records,
        ROUND(AVG(co2_per_distance_kg_nm), 4) as avg_intensity,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability
    FROM emissions
    GROUP BY monitoring_method
    ORDER BY monitoring_method

-- ============================================================
-- Q16_utilization_analysis
-- ============================================================
-- Q16: Fleet utilization analysis
    SELECT
        ship_type,
        ROUND(AVG(utilization_rate), 1) as avg_utilization_pct,
        ROUND(AVG(avg_speed_knots), 1) as avg_speed,
        ROUND(AVG(time_at_sea_hours), 0) as avg_hours_at_sea,
        ROUND(AVG(total_distance_nm), 0) as avg_distance
    FROM emissions
    GROUP BY ship_type
    ORDER BY avg_utilization_pct DESC

-- ============================================================
-- Q17_improving_vessels
-- ============================================================
-- Q17: Vessels showing consistent improvement
    SELECT
        imo_number,
        ship_name,
        ship_type,
        COUNT(*) as years_reported,
        ROUND(AVG(co2_yoy_change_pct), 2) as avg_yoy_change,
        co2_trend
    FROM emissions
    WHERE co2_trend = 'Major Improvement'
    GROUP BY imo_number, ship_name, ship_type
    HAVING years_reported >= 3
    ORDER BY avg_yoy_change ASC
    LIMIT 20

-- ============================================================
-- Q18_declining_vessels
-- ============================================================
-- Q18: Vessels with worsening emissions
    SELECT
        imo_number,
        ship_name,
        ship_type,
        flag_state,
        ROUND(total_co2_tonnes, 0) as co2_tonnes,
        cii_rating,
        ROUND(co2_yoy_change_pct, 1) as yoy_change
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    AND co2_trend = 'Major Decline'
    ORDER BY co2_yoy_change_pct DESC
    LIMIT 20

-- ============================================================
-- Q19_flag_performance_ranking
-- ============================================================
-- Q19: Flag state performance ranking
    SELECT
        flag_state,
        COUNT(DISTINCT imo_number) as fleet_size,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability,
        ROUND(AVG(co2_per_distance_kg_nm), 2) as avg_intensity,
        COUNT(CASE WHEN cii_rating IN ('D', 'E') THEN 1 END) as de_rated_vessels,
        ROUND(COUNT(CASE WHEN cii_rating IN ('D', 'E') THEN 1 END) * 100.0 / COUNT(*), 1) as de_pct
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY flag_state
    HAVING fleet_size >= 20
    ORDER BY avg_sustainability DESC

-- ============================================================
-- Q20_vessel_benchmark
-- ============================================================
-- Q20: Fleet benchmark summary
    SELECT
        benchmark_status,
        COUNT(*) as vessel_count,
        ROUND(AVG(total_co2_tonnes), 0) as avg_co2,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability,
        ROUND(SUM(ets_cost_100pct) / 1e6, 2) as total_ets_cost_m
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY benchmark_status

-- ============================================================
-- Q21_ets_cost_by_year
-- ============================================================
-- Q21: EU ETS cost exposure by year
    SELECT
        reporting_year,
        ROUND(SUM(ets_cost_40pct) / 1e6, 2) as ets_40pct_eur_m,
        ROUND(SUM(ets_cost_70pct) / 1e6, 2) as ets_70pct_eur_m,
        ROUND(SUM(ets_cost_100pct) / 1e6, 2) as ets_100pct_eur_m
    FROM emissions
    GROUP BY reporting_year
    ORDER BY reporting_year

-- ============================================================
-- Q22_ets_cost_by_type
-- ============================================================
-- Q22: EU ETS cost by ship type (latest year)
    SELECT
        ship_type,
        COUNT(*) as vessels,
        ROUND(SUM(ets_cost_100pct) / 1e6, 2) as total_ets_m,
        ROUND(AVG(ets_cost_100pct), 0) as avg_ets_per_vessel,
        ROUND(MAX(ets_cost_100pct), 0) as max_ets_single_vessel
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY ship_type
    ORDER BY total_ets_m DESC

-- ============================================================
-- Q23_ets_cost_by_flag
-- ============================================================
-- Q23: EU ETS cost by flag state (latest year, top 10)
    SELECT
        flag_state,
        COUNT(DISTINCT imo_number) as fleet_size,
        ROUND(SUM(ets_cost_100pct) / 1e6, 2) as total_ets_m,
        ROUND(AVG(ets_cost_100pct), 0) as avg_per_vessel
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY flag_state
    ORDER BY total_ets_m DESC
    LIMIT 10

-- ============================================================
-- Q24_high_risk_vessels
-- ============================================================
-- Q24: Highest carbon cost risk vessels
    SELECT
        imo_number,
        ship_name,
        ship_type,
        flag_state,
        cii_rating,
        ROUND(ets_cost_100pct, 0) as ets_cost_eur,
        ROUND(carbon_risk_score, 1) as risk_score,
        ROUND(sustainability_score, 1) as sustainability
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    ORDER BY ets_cost_100pct DESC
    LIMIT 25

-- ============================================================
-- Q25_cost_by_cii
-- ============================================================
-- Q25: ETS cost by CII rating
    SELECT
        cii_rating,
        COUNT(*) as vessels,
        ROUND(AVG(ets_cost_100pct), 0) as avg_ets_cost,
        ROUND(SUM(ets_cost_100pct) / 1e6, 2) as total_ets_m,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY cii_rating
    ORDER BY cii_rating

