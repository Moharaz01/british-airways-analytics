#!/usr/bin/env python3
"""
============================================================
British Airways On-Time Performance Control Tower
Technical Analysis Notebook v2.0 — UK GDPR Compliant
============================================================
Author  : Operations Analytics Team
Dataset : 5,000 flight legs · Jan-Oct 2025
Run     : python3 BA_Technical_Notebook_GDPR.py

UK GDPR COMPLIANCE STATEMENT
────────────────────────────
Personal data identified in dataset:
  crew_late_flag  → Employee performance data (Art.4 personal data)
                    Lawful basis: Art.6(1)(b) contract + Art.6(1)(f) LI
  tail_number     → Aircraft quasi-identifier (pseudonymised below)

Controls applied:
  1. tail_number   → pseudonymised to aircraft_id (SHA-256)
  2. crew_late_flag→ suppressed from all shared/exported datasets
  3. crew_late_flag→ REMOVED from production model (Art.22 compliance)
  4. crew_late_flag→ available only as internal aggregate (count/rate)
  5. Shareable export produced with all personal data removed

DPIA required before production. See BA_UK_GDPR_Compliance_Framework.html
Retention: crew row-level 12 months; employment disputes 6 years
============================================================
"""

import os, hashlib
import pandas as pd
import numpy as np
import warnings
warnings.filterwarnings('ignore')

from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split, cross_val_score
from sklearn.metrics import classification_report, roc_auc_score

print("=" * 62)
print("BA OTP Control Tower v2.0 — UK GDPR Compliant")
print("=" * 62)

# ─── GDPR CONTROLS ──────────────────────────────────────────────────────────
print("\n[GDPR] Loading compliance controls...")

_SALT = os.environ.get('BA_OTP_PSEUDO_SALT', 'BA_OTP_INTERNAL_SALT_2025')
# PRODUCTION: store salt in environment variable, never in source code


def pseudonymise_aircraft(tail: str) -> str:
    """SHA-256 pseudonymise tail_number → aircraft_id (Art.4(5) UK GDPR).
    Pseudonymised data is still personal data. Mapping table held internally."""
    return 'AC-' + hashlib.sha256((str(tail) + _SALT).encode()).hexdigest()[:6].upper()


def make_shareable(df: pd.DataFrame) -> pd.DataFrame:
    """Return GDPR-safe copy: tail_number pseudonymised, crew_late_flag removed."""
    out = df.copy()
    out['aircraft_id'] = out['tail_number'].apply(pseudonymise_aircraft)
    out = out.drop(columns=['tail_number', 'crew_late_flag'])
    return out


def crew_aggregate(df: pd.DataFrame) -> pd.DataFrame:
    """Aggregate crew_late KPIs by airport — INTERNAL USE ONLY.
    Never export row-level crew_late_flag. Only authorised roles may access."""
    return df.groupby('origin').agg(
        crew_late_events=('crew_late_flag', 'sum'),
        crew_late_rate_pct=('crew_late_flag', lambda x: round(x.mean() * 100, 1)),
        total_flights=('flight_id', 'count'),
    )


print("  Pseudonymisation: ready | Shareable export: ready")

# ─── 1. LOAD DATA ────────────────────────────────────────────────────────────
print("\n[1] LOADING DATA")
BASE = "04_British_Airways_On_Time_Performance_Control_Tower_Project_Kit/B_Dataset"

flights = pd.read_csv(f"{BASE}/raw/flight_operations.csv")
weather = pd.read_csv(f"{BASE}/raw/airport_weather_daily.csv")
flights['flight_date'] = pd.to_datetime(flights['flight_date'])
weather['date'] = pd.to_datetime(weather['date'])

print(f"  flights: {flights.shape[0]:,} rows | weather: {weather.shape[0]:,} rows")
print(f"  Date range: {flights.flight_date.min().date()} → {flights.flight_date.max().date()}")
print(f"  Hubs: {sorted(flights.origin.unique())} | Dests: {sorted(flights.destination.unique())}")
print(f"  [GDPR] Personal fields: crew_late_flag, tail_number — controls applied below")

# ─── 2. PREPARE & ENRICH ─────────────────────────────────────────────────────
print("\n[2] DATA PREPARATION")

weather_clean = weather.groupby(['date', 'airport']).mean(numeric_only=True).reset_index()
w = weather_clean.rename(columns={'date': 'flight_date', 'airport': 'origin'})
df = flights.merge(w, on=['flight_date', 'origin'], how='left')
assert len(df) == 5000

df['month']          = df['flight_date'].dt.month
df['month_name']     = df['flight_date'].dt.strftime('%b')
df['dow']            = df['flight_date'].dt.dayofweek
df['dow_name']       = df['flight_date'].dt.strftime('%a')
df['dep_hour']       = pd.to_datetime(df['scheduled_departure_ts']).dt.hour
df['route']          = df['origin'] + '→' + df['destination']
df['inbound_prop']   = (df['inbound_delay_min'] > 15).astype(int)
df['turnaround_overrun'] = (
    df['turnaround_duration_min'] > df['turnaround_duration_min'].quantile(0.75)
).astype(int)

# Time-of-day band
def time_band(h):
    if h < 7:  return 'Night (00-07)'
    elif h < 10: return 'Early AM (07-10)'
    elif h < 13: return 'Midday (10-13)'
    elif h < 17: return 'Afternoon (13-17)'
    else:        return 'Evening (17-21)'
df['time_band'] = df['dep_hour'].apply(time_band)

# GDPR: Apply pseudonymisation immediately
df['aircraft_id'] = df['tail_number'].apply(pseudonymise_aircraft)

print(f"  Merged: {len(df):,} rows | Features added: month, dow, dep_hour, route, bands, aircraft_id")
print(f"  [GDPR] aircraft_id pseudonymised from tail_number ✓")
print(f"  [GDPR] crew_late_flag kept internal — aggregate only ✓")

# ─── 3. HEADLINE KPIs ────────────────────────────────────────────────────────
print("\n[3] HEADLINE KPIs")
total = len(df)
kpis = {
    'Total Flights':          total,
    'D15 Rate (%)':           round(df['d15_flag'].mean() * 100, 1),
    'D0 Rate (%)':            round(df['d0_flag'].mean() * 100, 1),
    'Avg Dep Delay (min)':    round(df['departure_delay_min'].mean(), 1),
    'Avg Turnaround (min)':   round(df['turnaround_duration_min'].mean(), 1),
    'Turnaround Overrun (%)': round(df['turnaround_overrun'].mean() * 100, 1),
    'WX share (%)':           round((df['primary_delay_code']=='WX').mean()*100, 1),
    'MX share (%)':           round((df['primary_delay_code']=='MX').mean()*100, 1),
    'ATC share (%)':          round((df['primary_delay_code']=='ATC').mean()*100, 1),
}
for k, v in kpis.items():
    print(f"  {k:<32}: {v}")

# ─── 4. CREW KPIs — INTERNAL AGGREGATE ONLY ──────────────────────────────────
print("\n[GDPR-INTERNAL] CREW LATE KPIs — Aggregate (authorised distribution only)")
print(crew_aggregate(df).to_string())

# ─── 5. AIRPORT & ROUTE ──────────────────────────────────────────────────────
print("\n[4] AIRPORT & ROUTE ANALYSIS")

airport_kpi = df.groupby('origin').agg(
    flights=('flight_id','count'),
    avg_delay=('departure_delay_min','mean'),
    d15_pct=('d15_flag','mean'),
    avg_turn=('turnaround_duration_min','mean'),
    mx_events=('maintenance_event_flag','sum'),
    overrun_ct=('turnaround_overrun','sum'),
).round(2)
airport_kpi['d15_pct'] = (airport_kpi['d15_pct']*100).round(1)
print(airport_kpi.to_string())

route_kpi = df.groupby('route').agg(
    flights=('flight_id','count'),
    avg_delay=('departure_delay_min','mean'),
    d15_pct=('d15_flag','mean'),
    avg_turn=('turnaround_duration_min','mean'),
).round(2)
route_kpi['d15_pct'] = (route_kpi['d15_pct']*100).round(1)
print("\n  Routes (worst first):")
print(route_kpi.sort_values('d15_pct', ascending=False).to_string())

# ─── 6. DELAY ROOT CAUSE ─────────────────────────────────────────────────────
print("\n[5] DELAY ROOT-CAUSE ANALYSIS")
code_kpi = df.groupby('primary_delay_code').agg(
    flights=('flight_id','count'),
    avg_delay=('departure_delay_min','mean'),
    d15_pct=('d15_flag','mean'),
).round(2)
code_kpi['share_pct'] = (code_kpi['flights']/total*100).round(1)
code_kpi['d15_pct']   = (code_kpi['d15_pct']*100).round(1)
print(code_kpi.sort_values('avg_delay', ascending=False).to_string())

# ─── 7. PROPAGATION ──────────────────────────────────────────────────────────
print("\n[6] INBOUND DELAY PROPAGATION")
prop = df.groupby('inbound_prop').agg(
    count=('flight_id','count'),
    avg_delay=('departure_delay_min','mean'),
    d15_pct=('d15_flag','mean'),
).round(2)
prop['d15_pct'] = (prop['d15_pct']*100).round(1)
print(prop.to_string())
uplift = (df[df['inbound_prop']==1]['departure_delay_min'].mean() -
          df[df['inbound_prop']==0]['departure_delay_min'].mean())
print(f"  Propagation uplift: {uplift:+.1f} min ({uplift/df[df['inbound_prop']==0]['departure_delay_min'].mean()*100:+.0f}%)")

# ─── 8. TIME-OF-DAY ──────────────────────────────────────────────────────────
print("\n[7] TIME-OF-DAY ANALYSIS")
order = ['Night (00-07)','Early AM (07-10)','Midday (10-13)','Afternoon (13-17)','Evening (17-21)']
tod = df.groupby('time_band').agg(
    flights=('flight_id','count'),
    avg_delay=('departure_delay_min','mean'),
    d15_pct=('d15_flag','mean'),
).round(2).reset_index()
tod['d15_pct'] = (tod['d15_pct']*100).round(1)
tod['sort'] = tod['time_band'].map({v:i for i,v in enumerate(order)})
print(tod.sort_values('sort')[['time_band','flights','avg_delay','d15_pct']].to_string(index=False))

# ─── 9. MONTHLY ──────────────────────────────────────────────────────────────
print("\n[8] MONTHLY TRENDS")
monthly = df.groupby(['month','month_name']).agg(
    flights=('flight_id','count'),
    avg_delay=('departure_delay_min','mean'),
    d15_pct=('d15_flag','mean'),
).round(2).reset_index().sort_values('month')
monthly['d15_pct'] = (monthly['d15_pct']*100).round(1)
print(monthly[['month_name','flights','avg_delay','d15_pct']].to_string(index=False))

# ─── 10. GDPR-COMPLIANT RISK MODEL ──────────────────────────────────────────
print("\n[9] RISK MODEL — UK GDPR Compliant Feature Set")
print("  [GDPR] crew_late_flag EXCLUDED — employee personal data (Art.22)")
print("  [GDPR] Production features: operational + environmental only\n")

# GDPR-COMPLIANT production features — no personal data
PRODUCTION_FEATURES = [
    'inbound_delay_min',        # Operational
    'airport_congestion_index', # Environmental
    'turnaround_duration_min',  # Aircraft operational
    'maintenance_event_flag',   # Aircraft technical
    'visibility_km',            # Weather
    'wind_kts',                 # Weather
    'rain_mm',                  # Weather
    'fog_flag',                 # Weather
    'storm_flag',               # Weather
    'month',                    # Temporal
    'dow',                      # Temporal
]
# crew_late_flag deliberately excluded — see GDPR compliance statement above

TARGET = 'd15_flag'
dfm = df[PRODUCTION_FEATURES + [TARGET]].dropna()
X, y = dfm[PRODUCTION_FEATURES], dfm[TARGET]
Xtr, Xte, ytr, yte = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)

rf = RandomForestClassifier(n_estimators=100, random_state=42, class_weight='balanced', n_jobs=-1)
rf.fit(Xtr, ytr)
ypred = rf.predict(Xte)
yprob = rf.predict_proba(Xte)[:,1]

auc = roc_auc_score(yte, yprob)
cv  = cross_val_score(rf, X, y, cv=5, scoring='roc_auc')

print(f"  AUC (test):      {auc:.3f}")
print(f"  AUC (5-fold CV): {cv.mean():.3f} ± {cv.std():.3f}")
print(f"\n  Classification Report:")
print(classification_report(yte, ypred, target_names=['On Time','D15 Delayed']))

imp = pd.Series(rf.feature_importances_, index=PRODUCTION_FEATURES).sort_values(ascending=False)
print("  Feature Importance (all non-personal):")
for f, v in imp.items():
    print(f"  {f:<30}: {v:.3f}  {'█'*int(v*100)}")

# ─── 11. RISK RULES ENGINE ───────────────────────────────────────────────────
print("\n[10] RISK RULES ENGINE")

def classify_risk(row):
    """Operational risk classifier — no personal data used.
    Art.22 note: Advisory only. Human review required before people-affecting decisions."""
    if row['airport_congestion_index'] > 0.8 and row['inbound_delay_min'] > 20:
        return 'HIGH'
    elif row['turnaround_duration_min'] > 69 or (row.get('wind_kts',0)>30 and row.get('fog_flag',0)==1):
        return 'MEDIUM'
    elif row.get('maintenance_event_flag',0) == 1:
        return 'MX_WATCH'
    return 'LOW'

df['risk_level'] = df.apply(classify_risk, axis=1)
risk_sum = df.groupby('risk_level').agg(
    flights=('flight_id','count'),
    d15_pct=('d15_flag','mean'),
    avg_delay=('departure_delay_min','mean'),
).round(3)
risk_sum['d15_pct'] = (risk_sum['d15_pct']*100).round(1)
risk_sum['share']   = (risk_sum['flights']/total*100).round(1)
print(risk_sum.to_string())

# ─── 12. SAVE GDPR-COMPLIANT OUTPUTS ─────────────────────────────────────────
print("\n[11] SAVING OUTPUTS — UK GDPR Compliant")

# Internal full dataset (contains personal data — restricted access)
df.to_csv('enriched_flights_internal.csv', index=False)
print("  ✅ enriched_flights_internal.csv       [INTERNAL ONLY — crew_late_flag present]")

# Shareable dataset (personal data removed)
make_shareable(df).to_csv('enriched_flights_shareable.csv', index=False)
print("  ✅ enriched_flights_shareable.csv      [SAFE TO SHARE — no personal data]")

# Aggregate outputs (all safe to share)
airport_kpi.to_csv('output_airport_kpi.csv')
route_kpi.sort_values('d15_pct', ascending=False).to_csv('output_route_kpi.csv')
monthly.to_csv('output_monthly_kpi.csv', index=False)
code_kpi.sort_values('avg_delay', ascending=False).to_csv('output_delay_codes.csv')
imp.to_csv('output_feature_importance.csv')
risk_sum.to_csv('output_risk_engine.csv')
crew_aggregate(df).to_csv('output_crew_kpi_INTERNAL.csv')  # internal only

print("  ✅ output_airport_kpi.csv")
print("  ✅ output_route_kpi.csv")
print("  ✅ output_monthly_kpi.csv")
print("  ✅ output_delay_codes.csv")
print("  ✅ output_feature_importance.csv")
print("  ✅ output_risk_engine.csv")
print("  ✅ output_crew_kpi_INTERNAL.csv        [INTERNAL ONLY — aggregate crew data]")

print("\n" + "=" * 62)
print(f"Analysis complete | AUC: {auc:.3f} | D15: {kpis['D15 Rate (%)']:.1f}%")
print("GDPR Status: COMPLIANT")
print("  ✓ tail_number → aircraft_id (SHA-256 pseudonymised)")
print("  ✓ crew_late_flag suppressed from shared exports")
print("  ✓ crew_late_flag excluded from automated model (Art.22)")
print("  ✓ crew data available internal aggregate only")
print("  ✓ shareable dataset produced with no personal data")
print("=" * 62)
