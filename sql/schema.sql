-- ============================================================
-- SQL DDL Create Script: Relational Star Schema
-- Project: Global Maritime Carbon Emissions & Supply Chain
--          Sustainability Intelligence Platform
-- Target Database: SQLite / ANSI SQL Standard
-- Author: Taksha Naik
-- ============================================================

PRAGMA foreign_keys = ON;

-- ------------------------------------------------------------
-- 1. dim_vessel Table
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_vessel (
    vessel_key INTEGER PRIMARY KEY AUTOINCREMENT,
    imo_number INTEGER NOT NULL UNIQUE,
    ship_name VARCHAR(100) NOT NULL,
    ship_type VARCHAR(50) NOT NULL,
    gross_tonnage INTEGER NOT NULL,
    deadweight REAL NOT NULL,
    technical_efficiency VARCHAR(50),
    vessel_size_category VARCHAR(30)
);

-- ------------------------------------------------------------
-- 2. dim_operator Table
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_operator (
    operator_key INTEGER PRIMARY KEY AUTOINCREMENT,
    operator_name VARCHAR(100) NOT NULL UNIQUE,
    operator_headquarters VARCHAR(100) NOT NULL,
    operator_type VARCHAR(50) NOT NULL
);

-- ------------------------------------------------------------
-- 3. dim_route Table
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_route (
    route_key INTEGER PRIMARY KEY AUTOINCREMENT,
    total_distance_nm REAL NOT NULL,
    time_at_sea_hours REAL NOT NULL,
    avg_speed_knots REAL NOT NULL,
    speed_category VARCHAR(30) NOT NULL
);

-- ------------------------------------------------------------
-- 4. dim_port Table
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_port (
    port_key INTEGER PRIMARY KEY AUTOINCREMENT,
    port_of_registry VARCHAR(100),
    doc_authority VARCHAR(150),
    monitoring_method VARCHAR(50) NOT NULL
);

-- ------------------------------------------------------------
-- 5. dim_fuel Table
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_fuel (
    fuel_key INTEGER PRIMARY KEY AUTOINCREMENT,
    Fuel_consumption_HFO_tonnes REAL,
    Fuel_consumption_LFO_tonnes REAL,
    Fuel_consumption_MDO_tonnes REAL,
    Fuel_consumption_MGO_tonnes REAL,
    Fuel_consumption_LNG_tonnes REAL,
    lng_share_pct REAL NOT NULL,
    fuel_mix_score REAL NOT NULL
);

-- ------------------------------------------------------------
-- 6. dim_time Table
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_time (
    time_key INTEGER PRIMARY KEY AUTOINCREMENT,
    reporting_year INTEGER NOT NULL UNIQUE
);

-- ------------------------------------------------------------
-- 7. dim_flag_state Table
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_flag_state (
    flag_state_key INTEGER PRIMARY KEY AUTOINCREMENT,
    flag_state VARCHAR(100) NOT NULL UNIQUE
);

-- ------------------------------------------------------------
-- 8. fact_emissions Table
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS fact_emissions (
    vessel_key INTEGER NOT NULL,
    operator_key INTEGER NOT NULL,
    route_key INTEGER NOT NULL,
    port_key INTEGER NOT NULL,
    fuel_key INTEGER NOT NULL,
    time_key INTEGER NOT NULL,
    flag_state_key INTEGER NOT NULL,
    total_co2_tonnes REAL NOT NULL,
    total_fuel_tonnes REAL NOT NULL,
    co2_intra_eu_tonnes REAL,
    co2_from_eu_tonnes REAL,
    co2_to_eu_tonnes REAL,
    co2_at_berth_tonnes REAL,
    co2_per_distance_kg_nm REAL,
    co2_per_work_g_tnm REAL,
    ets_cost_40pct REAL NOT NULL,
    ets_cost_70pct REAL NOT NULL,
    ets_cost_100pct REAL NOT NULL,
    cii_rating VARCHAR(1) CHECK (cii_rating IN ('A', 'B', 'C', 'D', 'E')),
    cii_score_numeric INTEGER,
    sustainability_score REAL,
    sustainability_grade VARCHAR(1),
    
    PRIMARY KEY (vessel_key, operator_key, route_key, port_key, fuel_key, time_key, flag_state_key),
    
    FOREIGN KEY (vessel_key) REFERENCES dim_vessel (vessel_key) ON DELETE CASCADE,
    FOREIGN KEY (operator_key) REFERENCES dim_operator (operator_key) ON DELETE CASCADE,
    FOREIGN KEY (route_key) REFERENCES dim_route (route_key) ON DELETE CASCADE,
    FOREIGN KEY (port_key) REFERENCES dim_port (port_key) ON DELETE CASCADE,
    FOREIGN KEY (fuel_key) REFERENCES dim_fuel (fuel_key) ON DELETE CASCADE,
    FOREIGN KEY (time_key) REFERENCES dim_time (time_key) ON DELETE CASCADE,
    FOREIGN KEY (flag_state_key) REFERENCES dim_flag_state (flag_state_key) ON DELETE CASCADE
);

-- ------------------------------------------------------------
-- Indexes for Performance Tuning (Relational Joins)
-- ------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_fact_vessel ON fact_emissions (vessel_key);
CREATE INDEX IF NOT EXISTS idx_fact_operator ON fact_emissions (operator_key);
CREATE INDEX IF NOT EXISTS idx_fact_route ON fact_emissions (route_key);
CREATE INDEX IF NOT EXISTS idx_fact_port ON fact_emissions (port_key);
CREATE INDEX IF NOT EXISTS idx_fact_fuel ON fact_emissions (fuel_key);
CREATE INDEX IF NOT EXISTS idx_fact_time ON fact_emissions (time_key);
CREATE INDEX IF NOT EXISTS idx_fact_flag ON fact_emissions (flag_state_key);
