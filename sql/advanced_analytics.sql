-- ============================================================
-- Q26_fuel_transition_trend
-- ============================================================
-- Q26: Fuel type transition trend
    SELECT
        reporting_year,
        ROUND(SUM(fuel_hfo_tonnes) * 100.0 / SUM(total_fuel_tonnes), 1) as hfo_pct,
        ROUND(SUM(fuel_lfo_tonnes) * 100.0 / SUM(total_fuel_tonnes), 1) as lfo_pct,
        ROUND(SUM(fuel_mdo_tonnes) * 100.0 / SUM(total_fuel_tonnes), 1) as mdo_pct,
        ROUND(SUM(fuel_mgo_tonnes) * 100.0 / SUM(total_fuel_tonnes), 1) as mgo_pct,
        ROUND(SUM(fuel_lng_tonnes) * 100.0 / SUM(total_fuel_tonnes), 2) as lng_pct
    FROM emissions
    GROUP BY reporting_year
    ORDER BY reporting_year

-- ============================================================
-- Q27_eu_voyage_analysis
-- ============================================================
-- Q27: EU voyage share analysis
    SELECT
        ship_type,
        ROUND(AVG(eu_voyage_co2_share), 1) as avg_eu_share_pct,
        ROUND(AVG(co2_intra_eu_tonnes), 0) as avg_intra_eu_co2,
        ROUND(AVG(co2_at_berth_tonnes), 0) as avg_berth_co2,
        ROUND(AVG(co2_at_berth_tonnes) * 100.0 / AVG(total_co2_tonnes), 1) as berth_pct
    FROM emissions
    GROUP BY ship_type
    ORDER BY avg_eu_share_pct DESC

-- ============================================================
-- Q28_speed_efficiency
-- ============================================================
-- Q28: Speed vs efficiency analysis
    SELECT
        CASE
            WHEN avg_speed_knots < 10 THEN 'Slow (<10 kn)'
            WHEN avg_speed_knots < 14 THEN 'Medium (10-14 kn)'
            WHEN avg_speed_knots < 18 THEN 'Fast (14-18 kn)'
            ELSE 'Very Fast (18+ kn)'
        END as speed_category,
        COUNT(*) as vessels,
        ROUND(AVG(co2_per_distance_kg_nm), 2) as avg_intensity,
        ROUND(AVG(fuel_productivity_nm_per_t), 2) as avg_fuel_productivity,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY speed_category
    ORDER BY avg_intensity

-- ============================================================
-- Q29_fleet_improvement_over_time
-- ============================================================
-- Q29: Fleet-wide efficiency improvement over time
    SELECT
        reporting_year,
        ROUND(AVG(co2_per_distance_kg_nm), 4) as avg_intensity,
        ROUND(AVG(fuel_productivity_nm_per_t), 2) as avg_fuel_productivity,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability
    FROM emissions
    GROUP BY reporting_year
    ORDER BY reporting_year

-- ============================================================
-- Q30_type_year_crosstab
-- ============================================================
-- Q30: Ship type x year CO2 crosstab
    SELECT
        ship_type,
        ROUND(SUM(CASE WHEN reporting_year = 2018 THEN total_co2_tonnes END) / 1e6, 2) as y2018_mt,
        ROUND(SUM(CASE WHEN reporting_year = 2020 THEN total_co2_tonnes END) / 1e6, 2) as y2020_mt,
        ROUND(SUM(CASE WHEN reporting_year = 2022 THEN total_co2_tonnes END) / 1e6, 2) as y2022_mt,
        ROUND(SUM(CASE WHEN reporting_year = 2024 THEN total_co2_tonnes END) / 1e6, 2) as y2024_mt,
        ROUND(
            (SUM(CASE WHEN reporting_year = 2024 THEN total_co2_tonnes END)
            - SUM(CASE WHEN reporting_year = 2018 THEN total_co2_tonnes END))
            * 100.0 / SUM(CASE WHEN reporting_year = 2018 THEN total_co2_tonnes END)
        , 1) as change_2018_2024_pct
    FROM emissions
    GROUP BY ship_type
    ORDER BY y2024_mt DESC

-- ============================================================
-- Q31_size_efficiency_relationship
-- ============================================================
-- Q31: Vessel size vs efficiency
    SELECT
        vessel_size_category,
        ship_type,
        COUNT(*) as records,
        ROUND(AVG(co2_per_distance_kg_nm), 2) as avg_intensity,
        ROUND(AVG(fuel_productivity_nm_per_t), 2) as avg_fuel_prod,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY vessel_size_category, ship_type
    HAVING records >= 10
    ORDER BY ship_type, vessel_size_category

-- ============================================================
-- Q32_berth_emissions
-- ============================================================
-- Q32: At-berth emissions analysis
    SELECT
        ship_type,
        ROUND(AVG(co2_at_berth_tonnes), 0) as avg_berth_co2,
        ROUND(SUM(co2_at_berth_tonnes) / 1e6, 2) as total_berth_co2_mt,
        ROUND(AVG(co2_at_berth_tonnes * 100.0 / total_co2_tonnes), 1) as berth_share_pct
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY ship_type
    ORDER BY total_berth_co2_mt DESC

-- ============================================================
-- Q33_distance_co2_correlation
-- ============================================================
-- Q33: Distance vs CO2 relationship by type
    SELECT
        ship_type,
        ROUND(AVG(total_distance_nm), 0) as avg_distance,
        ROUND(AVG(total_co2_tonnes), 0) as avg_co2,
        ROUND(AVG(total_co2_tonnes) / AVG(total_distance_nm) * 1000, 2) as co2_per_1000nm
    FROM emissions
    GROUP BY ship_type
    ORDER BY co2_per_1000nm DESC

-- ============================================================
-- Q34_lng_adoption
-- ============================================================
-- Q34: LNG fuel adoption trend
    SELECT
        reporting_year,
        COUNT(CASE WHEN fuel_lng_tonnes > 0 THEN 1 END) as lng_vessels,
        COUNT(*) as total_vessels,
        ROUND(COUNT(CASE WHEN fuel_lng_tonnes > 0 THEN 1 END) * 100.0 / COUNT(*), 1) as lng_adoption_pct,
        ROUND(SUM(fuel_lng_tonnes), 0) as total_lng_tonnes
    FROM emissions
    GROUP BY reporting_year
    ORDER BY reporting_year

-- ============================================================
-- Q35_operational_hours_efficiency
-- ============================================================
-- Q35: Operational hours vs fuel efficiency
    SELECT
        CASE
            WHEN utilization_rate < 50 THEN 'Low (<50%)'
            WHEN utilization_rate < 70 THEN 'Medium (50-70%)'
            WHEN utilization_rate < 85 THEN 'High (70-85%)'
            ELSE 'Very High (85%+)'
        END as utilization_band,
        COUNT(*) as vessels,
        ROUND(AVG(fuel_per_distance_kg_nm), 2) as avg_fuel_per_nm,
        ROUND(AVG(co2_per_distance_kg_nm), 2) as avg_co2_per_nm,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY utilization_band
    ORDER BY avg_fuel_per_nm

-- ============================================================
-- Q36_sustainability_distribution
-- ============================================================
-- Q36: Sustainability score distribution
    SELECT
        sustainability_grade,
        COUNT(*) as vessel_count,
        ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM emissions
              WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)), 1) as pct,
        ROUND(AVG(total_co2_tonnes), 0) as avg_co2,
        ROUND(AVG(ets_cost_100pct), 0) as avg_ets_cost
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY sustainability_grade
    ORDER BY sustainability_grade

-- ============================================================
-- Q37_cii_de_risk
-- ============================================================
-- Q37: Vessels at CII D/E risk (latest year)
    SELECT
        ship_type,
        COUNT(*) as total_vessels,
        COUNT(CASE WHEN cii_rating IN ('D', 'E') THEN 1 END) as de_vessels,
        ROUND(COUNT(CASE WHEN cii_rating IN ('D', 'E') THEN 1 END) * 100.0 / COUNT(*), 1) as de_pct,
        ROUND(SUM(CASE WHEN cii_rating IN ('D', 'E') THEN ets_cost_100pct ELSE 0 END) / 1e6, 2) as de_ets_m
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY ship_type
    ORDER BY de_pct DESC

-- ============================================================
-- Q38_imo_2030_gap
-- ============================================================
-- Q38: IMO 2030 target gap analysis
    -- 20% reduction from 2018 baseline
    WITH baseline AS (
        SELECT ROUND(AVG(co2_per_distance_kg_nm), 4) as baseline_intensity
        FROM emissions WHERE reporting_year = 2018
    ),
    current AS (
        SELECT ROUND(AVG(co2_per_distance_kg_nm), 4) as current_intensity
        FROM emissions WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    )
    SELECT
        baseline_intensity,
        current_intensity,
        ROUND(baseline_intensity * 0.80, 4) as imo_2030_target,
        ROUND((baseline_intensity - current_intensity) / baseline_intensity * 100, 1) as reduction_achieved_pct,
        ROUND((current_intensity - baseline_intensity * 0.80) / (baseline_intensity * 0.80) * 100, 1) as gap_to_target_pct
    FROM baseline, current

-- ============================================================
-- Q39_sustainability_trend
-- ============================================================
-- Q39: Sustainability score trend by year
    SELECT
        reporting_year,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability,
        COUNT(CASE WHEN sustainability_grade LIKE 'A%' THEN 1 END) as grade_a_count,
        COUNT(CASE WHEN sustainability_grade LIKE 'E%' THEN 1 END) as grade_e_count,
        ROUND(AVG(emission_intensity_score), 1) as avg_emission_score,
        ROUND(AVG(fuel_productivity_score), 1) as avg_fuel_score
    FROM emissions
    GROUP BY reporting_year
    ORDER BY reporting_year

-- ============================================================
-- Q40_compliance_risk_matrix
-- ============================================================
-- Q40: Compliance risk matrix (CII x ETS cost)
    SELECT
        cii_rating,
        CASE
            WHEN ets_cost_100pct < 1000000 THEN 'Low (<1M EUR)'
            WHEN ets_cost_100pct < 3000000 THEN 'Medium (1-3M EUR)'
            WHEN ets_cost_100pct < 5000000 THEN 'High (3-5M EUR)'
            ELSE 'Very High (5M+ EUR)'
        END as ets_risk_band,
        COUNT(*) as vessels,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY cii_rating, ets_risk_band
    ORDER BY cii_rating, ets_risk_band

-- ============================================================
-- Q41_kpi_dashboard
-- ============================================================
-- Q41: Executive KPI dashboard (latest year)
    SELECT
        (SELECT MAX(reporting_year) FROM emissions) as reporting_year,
        COUNT(DISTINCT imo_number) as total_vessels,
        COUNT(DISTINCT ship_type) as vessel_types,
        COUNT(DISTINCT flag_state) as flag_states,
        ROUND(SUM(total_co2_tonnes) / 1e6, 2) as total_co2_mt,
        ROUND(AVG(co2_per_distance_kg_nm), 2) as avg_emission_intensity,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability_score,
        ROUND(SUM(ets_cost_100pct) / 1e6, 2) as total_ets_cost_m,
        COUNT(CASE WHEN cii_rating IN ('A', 'B') THEN 1 END) as ab_rated,
        COUNT(CASE WHEN cii_rating IN ('D', 'E') THEN 1 END) as de_rated
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)

-- ============================================================
-- Q42_fleet_overview_all_years
-- ============================================================
-- Q42: Fleet overview across all years
    SELECT
        reporting_year,
        COUNT(DISTINCT imo_number) as vessels,
        ROUND(SUM(total_co2_tonnes) / 1e6, 2) as co2_mt,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability,
        ROUND(SUM(ets_cost_100pct) / 1e6, 2) as ets_cost_m
    FROM emissions
    GROUP BY reporting_year
    ORDER BY reporting_year

-- ============================================================
-- Q43_top_flag_sustainability
-- ============================================================
-- Q43: Best performing flag states by sustainability
    SELECT
        flag_state,
        COUNT(DISTINCT imo_number) as fleet_size,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability,
        ROUND(AVG(co2_per_distance_kg_nm), 2) as avg_intensity,
        ROUND(AVG(fuel_productivity_nm_per_t), 2) as avg_fuel_prod
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    GROUP BY flag_state
    HAVING fleet_size >= 10
    ORDER BY avg_sustainability DESC
    LIMIT 10

-- ============================================================
-- Q44_worst_performers
-- ============================================================
-- Q44: Worst performing vessel segments
    SELECT
        ship_type,
        vessel_size_category,
        COUNT(*) as vessels,
        ROUND(AVG(sustainability_score), 1) as avg_sustainability,
        ROUND(AVG(ets_cost_100pct), 0) as avg_ets_cost,
        ROUND(AVG(co2_per_distance_kg_nm), 2) as avg_intensity
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    AND cii_rating IN ('D', 'E')
    GROUP BY ship_type, vessel_size_category
    HAVING vessels >= 5
    ORDER BY avg_sustainability ASC
    LIMIT 15

-- ============================================================
-- Q45_executive_recommendations
-- ============================================================
-- Q45: Priority intervention targets
    SELECT
        ship_type,
        COUNT(*) as intervention_needed,
        ROUND(SUM(ets_cost_100pct) / 1e6, 2) as potential_savings_m,
        ROUND(AVG(co2_yoy_change_pct), 1) as avg_yoy_change
    FROM emissions
    WHERE reporting_year = (SELECT MAX(reporting_year) FROM emissions)
    AND cii_rating IN ('D', 'E')
    AND sustainability_score < 35
    GROUP BY ship_type
    ORDER BY potential_savings_m DESC

