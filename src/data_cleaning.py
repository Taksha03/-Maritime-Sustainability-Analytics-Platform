"""
Phase 6 — Data Cleaning
========================
Comprehensive data cleaning pipeline:
- Missing value handling
- Duplicate removal
- Data standardization
- Data validation
- Outlier treatment
- Quality reporting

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
RAW_DIR = PROJECT_ROOT / "data" / "raw"
CLEANED_DIR = PROJECT_ROOT / "data" / "cleaned"
CLEANED_DIR.mkdir(parents=True, exist_ok=True)

# Column name standardization mapping
COLUMN_RENAME = {
    'Total CO\u2082 emissions [m tonnes]': 'total_co2_tonnes',
    'CO\u2082 emissions from all voyages between ports under a MS jurisdiction [m tonnes]': 'co2_intra_eu_tonnes',
    'CO\u2082 emissions from all voyages which departed from ports under a MS jurisdiction [m tonnes]': 'co2_from_eu_tonnes',
    'CO\u2082 emissions from all voyages to ports under a MS jurisdiction [m tonnes]': 'co2_to_eu_tonnes',
    'CO\u2082 emissions which occurred within ports under a MS jurisdiction at berth [m tonnes]': 'co2_at_berth_tonnes',
    'Total fuel consumption [m tonnes]': 'total_fuel_tonnes',
    'Fuel consumption: HFO [m tonnes]': 'fuel_hfo_tonnes',
    'Fuel consumption: LFO [m tonnes]': 'fuel_lfo_tonnes',
    'Fuel consumption: MDO [m tonnes]': 'fuel_mdo_tonnes',
    'Fuel consumption: MGO [m tonnes]': 'fuel_mgo_tonnes',
    'Fuel consumption: LNG [m tonnes]': 'fuel_lng_tonnes',
    'Total distance travelled [n miles]': 'total_distance_nm',
    'Annual Total time spent at sea [hours]': 'time_at_sea_hours',
    'Annual average time spent at sea per voyage [hours]': 'avg_time_per_voyage_hours',
    'Annual average Fuel consumption per distance [kg / n mile]': 'fuel_per_distance_kg_nm',
    'Annual average Fuel consumption per transport work [g / (m tonnes \u00b7 n miles)]': 'fuel_per_transport_work',
    'Annual average CO\u2082 emissions per distance [kg CO\u2082 / n mile]': 'co2_per_distance_kg_nm',
    'Annual average CO\u2082 emissions per transport work [g CO\u2082 / (m tonnes \u00b7 n miles)]': 'co2_per_transport_work',
    'IMO Number': 'imo_number',
    'Name': 'ship_name',
    'Ship type': 'ship_type',
    'Reporting Period': 'reporting_year',
    'Technical efficiency': 'technical_efficiency',
    'Port of Registry': 'port_of_registry',
    'Flag State': 'flag_state',
    'DoC issuing Authority': 'doc_authority',
    'Gross tonnage': 'gross_tonnage',
    'Deadweight': 'deadweight',
    'Monitoring Method': 'monitoring_method',
}


def load_raw_data():
    """Load combined raw data."""
    filepath = RAW_DIR / "thetis_mrv_combined_raw.csv"
    print(f"[LOADING] {filepath.name}...")
    df = pd.read_csv(filepath, encoding='utf-8')
    print(f"  Loaded: {len(df):,} records, {len(df.columns)} columns")
    return df


def step1_standardize_columns(df):
    """Standardize column names to snake_case."""
    print("\n[STEP 1] Standardize Column Names")
    df = df.rename(columns=COLUMN_RENAME)
    print(f"  Renamed {len(COLUMN_RENAME)} columns to snake_case")
    return df


def step2_remove_duplicates(df):
    """Remove duplicate records based on IMO + Year."""
    print("\n[STEP 2] Remove Duplicates")
    before = len(df)
    df = df.drop_duplicates(subset=['imo_number', 'reporting_year'], keep='first')
    after = len(df)
    removed = before - after
    print(f"  Before: {before:,} | After: {after:,} | Removed: {removed:,} ({removed/before*100:.2f}%)")
    return df


def step3_handle_missing_values(df):
    """Handle missing values with appropriate strategies."""
    print("\n[STEP 3] Handle Missing Values")

    missing_before = df.isnull().sum().sum()
    print(f"  Total missing values before: {missing_before:,}")

    # Strategy 1: Technical efficiency - fill with 'Unknown'
    if 'technical_efficiency' in df.columns:
        n_missing = df['technical_efficiency'].isnull().sum()
        df['technical_efficiency'] = df['technical_efficiency'].fillna('Unknown')
        print(f"  technical_efficiency: {n_missing:,} filled with 'Unknown'")

    # Strategy 2: Port of Registry - fill with 'Unknown'
    if 'port_of_registry' in df.columns:
        n_missing = df['port_of_registry'].isnull().sum()
        df['port_of_registry'] = df['port_of_registry'].fillna('Unknown')
        print(f"  port_of_registry: {n_missing:,} filled with 'Unknown'")

    # Strategy 3: Deadweight - fill with median by ship type
    if 'deadweight' in df.columns:
        n_missing = df['deadweight'].isnull().sum()
        df['deadweight'] = df.groupby('ship_type')['deadweight'].transform(
            lambda x: x.fillna(x.median())
        )
        # Fill any remaining with overall median
        df['deadweight'] = df['deadweight'].fillna(df['deadweight'].median())
        print(f"  deadweight: {n_missing:,} filled with ship-type median")

    # Strategy 4: avg_time_per_voyage - recalculate where possible
    if 'avg_time_per_voyage_hours' in df.columns:
        n_missing = df['avg_time_per_voyage_hours'].isnull().sum()
        # Fill with type median
        df['avg_time_per_voyage_hours'] = df.groupby('ship_type')['avg_time_per_voyage_hours'].transform(
            lambda x: x.fillna(x.median())
        )
        df['avg_time_per_voyage_hours'] = df['avg_time_per_voyage_hours'].fillna(
            df['avg_time_per_voyage_hours'].median()
        )
        print(f"  avg_time_per_voyage_hours: {n_missing:,} filled with ship-type median")

    # Strategy 5: Transport work metrics - fill with type median
    for col in ['fuel_per_transport_work', 'co2_per_transport_work']:
        if col in df.columns:
            n_missing = df[col].isnull().sum()
            df[col] = df.groupby('ship_type')[col].transform(
                lambda x: x.fillna(x.median())
            )
            df[col] = df[col].fillna(df[col].median())
            print(f"  {col}: {n_missing:,} filled with ship-type median")

    missing_after = df.isnull().sum().sum()
    print(f"  Total missing values after: {missing_after:,}")
    print(f"  Resolved: {missing_before - missing_after:,} missing values")

    return df


def step4_treat_outliers(df):
    """Treat outliers using IQR capping method."""
    print("\n[STEP 4] Outlier Treatment (IQR Capping)")

    outlier_cols = [
        'total_fuel_tonnes', 'total_co2_tonnes', 'total_distance_nm',
        'time_at_sea_hours', 'fuel_per_distance_kg_nm', 'co2_per_distance_kg_nm',
    ]

    for col in outlier_cols:
        if col not in df.columns:
            continue
        col_data = df[col].dropna()
        q1 = col_data.quantile(0.01)
        q3 = col_data.quantile(0.99)

        lower = q1
        upper = q3

        outliers_low = (df[col] < lower).sum()
        outliers_high = (df[col] > upper).sum()
        total_outliers = outliers_low + outliers_high

        # Cap outliers
        df[col] = df[col].clip(lower=lower, upper=upper)

        if total_outliers > 0:
            print(f"  {col}: capped {total_outliers:,} outliers "
                  f"(low: {outliers_low}, high: {outliers_high})")

    return df


def step5_data_type_casting(df):
    """Ensure correct data types."""
    print("\n[STEP 5] Data Type Casting")

    # Integer columns
    int_cols = ['imo_number', 'reporting_year', 'gross_tonnage']
    for col in int_cols:
        if col in df.columns:
            df[col] = df[col].astype(int)

    # Float columns (ensure numeric)
    float_cols = [c for c in df.columns if any(kw in c for kw in
                  ['fuel', 'co2', 'distance', 'time', 'deadweight', 'per_'])]
    for col in float_cols:
        if col in df.columns:
            df[col] = pd.to_numeric(df[col], errors='coerce')

    # String columns
    str_cols = ['ship_name', 'ship_type', 'flag_state', 'port_of_registry',
                'doc_authority', 'monitoring_method', 'technical_efficiency']
    for col in str_cols:
        if col in df.columns:
            df[col] = df[col].astype(str).str.strip()

    print(f"  Cast {len(int_cols)} int columns, {len(float_cols)} float columns, {len(str_cols)} string columns")
    return df


def step6_validate(df):
    """Run validation checks on cleaned data."""
    print("\n[STEP 6] Final Validation")

    checks = {
        'Record count > 0': len(df) > 0,
        'No null IMO numbers': df['imo_number'].isnull().sum() == 0,
        'No null ship types': df['ship_type'].isnull().sum() == 0,
        'No null reporting years': df['reporting_year'].isnull().sum() == 0,
        'Valid year range (2018-2024)': df['reporting_year'].between(2018, 2024).all(),
        'No duplicate IMO+Year': df.duplicated(subset=['imo_number', 'reporting_year']).sum() == 0,
        'CO2 > 0': (df['total_co2_tonnes'] > 0).all(),
        'Fuel > 0': (df['total_fuel_tonnes'] > 0).all(),
        'Distance > 0': (df['total_distance_nm'] > 0).all(),
        'Gross tonnage > 0': (df['gross_tonnage'] > 0).all(),
    }

    all_pass = True
    for check_name, result in checks.items():
        status = "PASS" if result else "FAIL"
        if not result:
            all_pass = False
        print(f"  [{status}] {check_name}")

    return all_pass


def generate_cleaning_report(df_raw, df_clean):
    """Generate a cleaning report comparing raw and cleaned data."""
    print("\n" + "=" * 70)
    print("DATA CLEANING REPORT")
    print("=" * 70)

    print(f"\n{'Metric':<40} {'Raw':>12} {'Cleaned':>12} {'Change':>12}")
    print("-" * 76)
    print(f"{'Records':<40} {len(df_raw):>12,} {len(df_clean):>12,} {len(df_clean)-len(df_raw):>+12,}")

    raw_dupes = df_raw.duplicated(subset=['IMO Number', 'Reporting Period']).sum()
    print(f"{'Duplicate Records':<40} {raw_dupes:>12,} {0:>12,} {-raw_dupes:>+12,}")

    raw_missing = df_raw.isnull().sum().sum()
    clean_missing = df_clean.isnull().sum().sum()
    print(f"{'Missing Values':<40} {raw_missing:>12,} {clean_missing:>12,} {clean_missing-raw_missing:>+12,}")

    raw_completeness = (1 - df_raw.isnull().sum().sum() / (len(df_raw) * len(df_raw.columns))) * 100
    clean_completeness = (1 - df_clean.isnull().sum().sum() / (len(df_clean) * len(df_clean.columns))) * 100
    print(f"{'Completeness %':<40} {raw_completeness:>11.2f}% {clean_completeness:>11.2f}% {clean_completeness-raw_completeness:>+11.2f}%")

    print(f"\n{'Columns':<40} {len(df_raw.columns):>12} {len(df_clean.columns):>12}")
    print(f"{'Unique Ships':<40} {df_raw['IMO Number'].nunique():>12,} {df_clean['imo_number'].nunique():>12,}")
    print(f"{'Years Covered':<40} {'2018-2024':>12} {'2018-2024':>12}")

    print("\n" + "=" * 70)


def main():
    print("=" * 70)
    print("PHASE 6 -- DATA CLEANING")
    print("=" * 70)
    print(f"[START] {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")

    # Load raw data
    df_raw = load_raw_data()

    # Execute cleaning pipeline
    df = df_raw.copy()
    df = step1_standardize_columns(df)
    df = step2_remove_duplicates(df)
    df = step3_handle_missing_values(df)
    df = step4_treat_outliers(df)
    df = step5_data_type_casting(df)

    # Validate
    all_pass = step6_validate(df)

    # Save cleaned data
    output_path = CLEANED_DIR / "maritime_emissions_cleaned.csv"
    df.to_csv(output_path, index=False, encoding='utf-8')
    print(f"\n[SAVED] {output_path.name} ({len(df):,} records)")

    # Also save a sample for quick testing
    sample_path = PROJECT_ROOT / "data" / "sample" / "sample_emissions_1000.csv"
    sample_path.parent.mkdir(parents=True, exist_ok=True)
    df.sample(min(1000, len(df)), random_state=42).to_csv(sample_path, index=False)
    print(f"[SAVED] sample_emissions_1000.csv (1,000 records)")

    # Generate report
    generate_cleaning_report(df_raw, df)

    print(f"\n[COMPLETE] {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print(f"[STATUS] {'ALL CHECKS PASSED' if all_pass else 'SOME CHECKS FAILED'}")
    print("=" * 70)


if __name__ == "__main__":
    main()
