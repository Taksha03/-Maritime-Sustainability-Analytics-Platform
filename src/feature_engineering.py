"""
Phase 7 — Feature Engineering
===============================
Computes 15+ business metrics and derived features:
- Emission Intensity Score
- Fuel Productivity Index
- Sustainability Score (composite 0-100)
- Carbon Risk Score (EU ETS exposure)
- CII Rating Estimate (A-E)
- Vessel Size Category
- Efficiency Quartile
- Year-over-Year Change
- Fleet Benchmark (above/below median)

Author: Taksha Naik
Project: Global Maritime Carbon Emissions & Supply Chain Sustainability Intelligence Platform
"""

import pandas as pd
import numpy as np
import sys
import warnings
from pathlib import Path
from datetime import datetime

if sys.platform == 'win32':
    try:
        sys.stdout.reconfigure(encoding='utf-8', errors='replace')
    except Exception:
        pass

warnings.filterwarnings('ignore')

# ============================================================
# CONFIGURATION
# ============================================================

PROJECT_ROOT = Path(__file__).resolve().parent.parent
CLEANED_DIR = PROJECT_ROOT / "data" / "cleaned"
TRANSFORMED_DIR = PROJECT_ROOT / "data" / "transformed"
TRANSFORMED_DIR.mkdir(parents=True, exist_ok=True)

# EU ETS price per tonne CO2 (EUR)
ETS_PRICE = 80.0

# CII Reference values (simplified — based on IMO guidelines)
# Using CO2 per transport work as proxy
CII_THRESHOLDS = {
    'Bulk carrier':       {'A': 3.0, 'B': 4.5, 'C': 6.5, 'D': 9.0},
    'Oil tanker':         {'A': 3.5, 'B': 5.0, 'C': 7.0, 'D': 10.0},
    'Container ship':     {'A': 5.0, 'B': 8.0, 'C': 12.0, 'D': 16.0},
    'Chemical tanker':    {'A': 4.0, 'B': 6.0, 'C': 9.0, 'D': 13.0},
    'General cargo ship': {'A': 6.0, 'B': 9.0, 'C': 14.0, 'D': 20.0},
    'Gas carrier':        {'A': 5.0, 'B': 8.0, 'C': 12.0, 'D': 16.0},
    'LNG carrier':        {'A': 4.0, 'B': 7.0, 'C': 10.0, 'D': 14.0},
    'Ro-ro ship':         {'A': 8.0, 'B': 12.0, 'C': 18.0, 'D': 25.0},
    'Ro-pax ship':        {'A': 10.0, 'B': 15.0, 'C': 22.0, 'D': 30.0},
    'Passenger ship':     {'A': 12.0, 'B': 18.0, 'C': 25.0, 'D': 35.0},
}


def load_cleaned_data():
    """Load cleaned dataset."""
    filepath = CLEANED_DIR / "maritime_emissions_cleaned.csv"
    print(f"[LOADING] {filepath.name}...")
    df = pd.read_csv(filepath, encoding='utf-8')
    print(f"  Records: {len(df):,} | Columns: {len(df.columns)}")
    return df


def fe01_emission_intensity_score(df):
    """Compute normalized emission intensity score (0-100, higher = cleaner)."""
    print("\n[FE-01] Emission Intensity Score")

    # CO2 per nautical mile — lower is better
    col = 'co2_per_distance_kg_nm'
    if col in df.columns:
        # Percentile rank (inverted — lower emission = higher score)
        df['emission_intensity_score'] = 100 - df.groupby('ship_type')[col].rank(pct=True) * 100
        df['emission_intensity_score'] = df['emission_intensity_score'].round(2)
        print(f"  Computed for {df['emission_intensity_score'].notna().sum():,} records")
        print(f"  Mean score: {df['emission_intensity_score'].mean():.1f}")
    return df


def fe02_fuel_productivity(df):
    """Compute fuel productivity index (distance per tonne of fuel)."""
    print("\n[FE-02] Fuel Productivity Index")

    df['fuel_productivity_nm_per_t'] = (
        df['total_distance_nm'] / df['total_fuel_tonnes']
    ).round(4)

    # Normalized score (0-100)
    df['fuel_productivity_score'] = df.groupby('ship_type')['fuel_productivity_nm_per_t'].rank(pct=True) * 100
    df['fuel_productivity_score'] = df['fuel_productivity_score'].round(2)

    print(f"  Mean: {df['fuel_productivity_nm_per_t'].mean():.2f} nm/tonne")
    print(f"  Mean score: {df['fuel_productivity_score'].mean():.1f}")
    return df


def fe03_carbon_risk_score(df):
    """Compute EU ETS carbon cost exposure."""
    print("\n[FE-03] Carbon Risk Score (EU ETS)")

    # ETS exposure phases
    df['ets_cost_40pct'] = (df['total_co2_tonnes'] * 0.40 * ETS_PRICE).round(2)  # 2024
    df['ets_cost_70pct'] = (df['total_co2_tonnes'] * 0.70 * ETS_PRICE).round(2)  # 2025
    df['ets_cost_100pct'] = (df['total_co2_tonnes'] * 1.00 * ETS_PRICE).round(2)  # 2026+

    # Risk score (normalized cost — higher = more risk)
    df['carbon_risk_score'] = df.groupby('ship_type')['ets_cost_100pct'].rank(pct=True) * 100
    df['carbon_risk_score'] = df['carbon_risk_score'].round(2)

    total_cost = df[df['reporting_year'] == df['reporting_year'].max()]['ets_cost_100pct'].sum()
    print(f"  ETS Price: EUR {ETS_PRICE}/tonne CO2")
    print(f"  Total fleet ETS cost (100%, latest year): EUR {total_cost/1e6:,.2f}M")
    return df


def fe04_cii_rating(df):
    """Estimate CII (Carbon Intensity Indicator) rating A-E."""
    print("\n[FE-04] CII Rating Estimation")

    def assign_cii(row):
        stype = row['ship_type']
        intensity = row.get('co2_per_transport_work', None)
        if pd.isna(intensity) or intensity <= 0:
            return 'Unknown'
        thresholds = CII_THRESHOLDS.get(stype, {'A': 5, 'B': 8, 'C': 12, 'D': 18})
        if intensity <= thresholds['A']:
            return 'A'
        elif intensity <= thresholds['B']:
            return 'B'
        elif intensity <= thresholds['C']:
            return 'C'
        elif intensity <= thresholds['D']:
            return 'D'
        else:
            return 'E'

    df['cii_rating'] = df.apply(assign_cii, axis=1)

    cii_dist = df['cii_rating'].value_counts().sort_index()
    print("  CII Distribution:")
    for rating, count in cii_dist.items():
        pct = count / len(df) * 100
        print(f"    {rating}: {count:,} ({pct:.1f}%)")

    return df


def fe05_sustainability_score(df):
    """Compute composite sustainability score (0-100)."""
    print("\n[FE-05] Sustainability Score (Composite)")

    # Weighted composite:
    # 40% Emission Intensity Score
    # 30% Fuel Productivity Score
    # 20% CII component (100 for A, 80 for B, 60 for C, 40 for D, 20 for E)
    # 10% Fuel mix (bonus for LNG usage)

    cii_map = {'A': 100, 'B': 80, 'C': 60, 'D': 40, 'E': 20, 'Unknown': 50}
    df['cii_score_numeric'] = df['cii_rating'].map(cii_map)

    # LNG bonus (0-100 based on LNG share)
    df['lng_share_pct'] = (df['fuel_lng_tonnes'] / df['total_fuel_tonnes'] * 100).clip(0, 100)
    df['fuel_mix_score'] = df['lng_share_pct'].clip(0, 100)

    df['sustainability_score'] = (
        df['emission_intensity_score'] * 0.40 +
        df['fuel_productivity_score'] * 0.30 +
        df['cii_score_numeric'] * 0.20 +
        df['fuel_mix_score'] * 0.10
    ).round(2)

    # Grade mapping
    def grade(score):
        if score >= 80:
            return 'A - Excellent'
        elif score >= 65:
            return 'B - Good'
        elif score >= 50:
            return 'C - Average'
        elif score >= 35:
            return 'D - Below Average'
        else:
            return 'E - Poor'

    df['sustainability_grade'] = df['sustainability_score'].apply(grade)

    grade_dist = df['sustainability_grade'].value_counts().sort_index()
    print("  Sustainability Grade Distribution:")
    for g, count in grade_dist.items():
        pct = count / len(df) * 100
        print(f"    {g}: {count:,} ({pct:.1f}%)")

    return df


def fe06_vessel_categories(df):
    """Create vessel size categories and operational bins."""
    print("\n[FE-06] Vessel Categories")

    # Size category based on gross tonnage
    def size_cat(gt):
        if gt < 10000:
            return 'Small (<10K GT)'
        elif gt < 30000:
            return 'Handysize (10-30K GT)'
        elif gt < 60000:
            return 'Handymax (30-60K GT)'
        elif gt < 100000:
            return 'Panamax (60-100K GT)'
        elif gt < 150000:
            return 'Capesize (100-150K GT)'
        else:
            return 'VLOC/ULCC (150K+ GT)'

    df['vessel_size_category'] = df['gross_tonnage'].apply(size_cat)

    # Efficiency quartile (within ship type)
    df['efficiency_quartile'] = df.groupby('ship_type')['co2_per_distance_kg_nm'].transform(
        lambda x: pd.qcut(x, q=4, labels=['Q1 (Most Efficient)', 'Q2', 'Q3', 'Q4 (Least Efficient)'])
    )

    # Operational intensity (hours at sea / 8760 hours in year)
    df['utilization_rate'] = (df['time_at_sea_hours'] / 8760 * 100).round(2)

    print(f"  Size categories: {df['vessel_size_category'].nunique()}")
    print(f"  Size distribution:")
    for cat, count in df['vessel_size_category'].value_counts().items():
        print(f"    {cat}: {count:,}")

    return df


def fe07_yoy_change(df):
    """Compute year-over-year emission changes per vessel."""
    print("\n[FE-07] Year-over-Year Change")

    df = df.sort_values(['imo_number', 'reporting_year'])

    # YoY CO2 change
    df['co2_prev_year'] = df.groupby('imo_number')['total_co2_tonnes'].shift(1)
    df['co2_yoy_change_pct'] = (
        (df['total_co2_tonnes'] - df['co2_prev_year']) / df['co2_prev_year'] * 100
    ).round(2)

    # YoY fuel change
    df['fuel_prev_year'] = df.groupby('imo_number')['total_fuel_tonnes'].shift(1)
    df['fuel_yoy_change_pct'] = (
        (df['total_fuel_tonnes'] - df['fuel_prev_year']) / df['fuel_prev_year'] * 100
    ).round(2)

    # Trend classification
    def classify_trend(pct):
        if pd.isna(pct):
            return 'New Entry'
        elif pct <= -10:
            return 'Major Improvement'
        elif pct <= -2:
            return 'Improving'
        elif pct <= 2:
            return 'Stable'
        elif pct <= 10:
            return 'Declining'
        else:
            return 'Major Decline'

    df['co2_trend'] = df['co2_yoy_change_pct'].apply(classify_trend)

    trend_dist = df['co2_trend'].value_counts()
    print("  CO2 Trend Distribution:")
    for trend, count in trend_dist.items():
        pct = count / len(df) * 100
        print(f"    {trend}: {count:,} ({pct:.1f}%)")

    # Drop helper columns
    df = df.drop(columns=['co2_prev_year', 'fuel_prev_year'], errors='ignore')
    return df


def fe08_fleet_benchmarks(df):
    """Compute fleet benchmark flags."""
    print("\n[FE-08] Fleet Benchmarks")

    # Above/below median by ship type
    type_medians = df.groupby('ship_type')['co2_per_distance_kg_nm'].transform('median')
    df['above_type_median_co2'] = df['co2_per_distance_kg_nm'] > type_medians
    df['benchmark_status'] = np.where(df['above_type_median_co2'],
                                       'Above Median (Less Efficient)',
                                       'Below Median (More Efficient)')

    above = df['above_type_median_co2'].sum()
    below = len(df) - above
    print(f"  Above type median: {above:,} ({above/len(df)*100:.1f}%)")
    print(f"  Below type median: {below:,} ({below/len(df)*100:.1f}%)")

    return df


def fe09_voyage_metrics(df):
    """Compute voyage-level derived metrics."""
    print("\n[FE-09] Voyage Metrics")

    # CO2 per hour at sea
    df['co2_per_hour'] = (df['total_co2_tonnes'] / df['time_at_sea_hours']).round(4)

    # Fuel per hour at sea
    df['fuel_per_hour'] = (df['total_fuel_tonnes'] / df['time_at_sea_hours']).round(4)

    # Average speed estimate (distance / time)
    df['avg_speed_knots'] = (df['total_distance_nm'] / df['time_at_sea_hours']).round(2)

    # EU voyage share (intra-EU CO2 as % of total)
    df['eu_voyage_co2_share'] = (
        (df['co2_intra_eu_tonnes'] / df['total_co2_tonnes']) * 100
    ).round(2)

    print(f"  Avg speed: {df['avg_speed_knots'].mean():.1f} knots")
    print(f"  Avg CO2/hour: {df['co2_per_hour'].mean():.2f} tonnes/hr")
    print(f"  Avg EU voyage CO2 share: {df['eu_voyage_co2_share'].mean():.1f}%")

    return df


def main():
    print("=" * 70)
    print("PHASE 7 -- FEATURE ENGINEERING")
    print("=" * 70)
    print(f"[START] {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")

    # Load cleaned data
    df = load_cleaned_data()
    initial_cols = len(df.columns)

    # Apply all feature engineering steps
    df = fe01_emission_intensity_score(df)
    df = fe02_fuel_productivity(df)
    df = fe03_carbon_risk_score(df)
    df = fe04_cii_rating(df)
    df = fe05_sustainability_score(df)
    df = fe06_vessel_categories(df)
    df = fe07_yoy_change(df)
    df = fe08_fleet_benchmarks(df)
    df = fe09_voyage_metrics(df)

    new_cols = len(df.columns) - initial_cols

    # Save transformed data
    output_path = TRANSFORMED_DIR / "maritime_analytics_transformed.csv"
    df.to_csv(output_path, index=False, encoding='utf-8')

    print("\n" + "=" * 70)
    print("FEATURE ENGINEERING SUMMARY")
    print("=" * 70)
    print(f"  Records: {len(df):,}")
    print(f"  Original columns: {initial_cols}")
    print(f"  New features: {new_cols}")
    print(f"  Total columns: {len(df.columns)}")
    print(f"\n  New columns added:")
    new_col_names = df.columns[initial_cols:]
    for col in new_col_names:
        print(f"    - {col}")

    print(f"\n[SAVED] {output_path.name}")
    print(f"[COMPLETE] {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 70)


if __name__ == "__main__":
    main()
