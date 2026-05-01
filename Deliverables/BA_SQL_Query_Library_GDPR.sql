-- ============================================================
-- British Airways On-Time Performance Control Tower
-- SQL Query Library  |  Version 2.0
-- ============================================================
-- Author  : Operations Analytics Team
-- Dataset : flight_operations, airport_weather_daily
-- Engine  : Standard SQL (compatible with SQLite, PostgreSQL)
--
-- ============================================================
-- UK GDPR & DATA PROTECTION COMPLIANCE NOTICE
-- ============================================================
-- DATA STATUS: SYNTHETIC — No real personal data is processed.
-- These queries operate on synthetic data only. No ICO
-- notification, lawful basis, or DPIA is required for this
-- prototype.
--
-- PRODUCTION DEPLOYMENT — MANDATORY REQUIREMENTS:
--
-- crew_late_flag:
--   In production this field links to identifiable crew members
--   (employees). It is PERSONAL DATA under UK GDPR Art. 4(1).
--   Before running any of these queries on live data:
--   1. Pseudonymise crew identifiers at the source database layer
--   2. Ensure lawful basis is documented (Art. 6)
--   3. Issue privacy notices to all crew members (Art. 13/14)
--   4. Complete a DPIA (Art. 35) — mandatory for large-scale
--      employee monitoring
--   5. Restrict individual-level crew queries to authorised
--      roles only (Data Protection Officer, HR Director,
--      Duty Operations Manager under RBAC policy)
--
-- primary_delay_code = 'CR' (Crew delays):
--   Individual-level CR attribution is restricted. Analytics
--   queries should use aggregated counts only. Individual-level
--   CR records must only be accessible to authorised ops
--   personnel with a documented need-to-know.
--
-- International routes (JFK, BOS = USA; DXB = UAE):
--   No UK adequacy decision for USA or UAE. If personal data
--   is transferred to US/UAE systems (e.g., ground handlers,
--   codeshare partners), a UK IDTA must be in place per
--   UK GDPR Art. 46. EU routes (CDG, MAD) are covered by
--   the UK-EU adequacy decisions.
--
-- Automated decision-making (UK GDPR Art. 22):
--   The risk classification query (Section 9) produces a risk
--   SCORE only. This score is an input to human decision-making
--   by Duty Operations Managers — it is NOT an automated
--   decision that directly affects individuals.
--
-- REGULATOR: Information Commissioner's Office (ICO)
--            ico.org.uk | Fines up to £17.5M or 4% turnover
-- ============================================================

-- ============================================================
-- SECTION 1: DATA PREPARATION & ENRICHMENT
-- ============================================================

-- 1.1 Create enriched view joining flights with weather
-- GDPR Note: All fields in this view are operational/synthetic.
-- In production, ensure crew_late_flag is sourced from a
-- pseudonymised layer — never from raw HR/crew systems.
CREATE VIEW v_flights_enriched AS
SELECT
    f.*,
    w.visibility_km,
    w.wind_kts,
    w.rain_mm,
    w.fog_flag,
    w.storm_flag,
    CAST(strftime('%m', f.flight_date) AS INTEGER)            AS month_num,
    strftime('%Y-%m', f.flight_date)                          AS year_month,
    CAST(strftime('%H', f.scheduled_departure_ts) AS INTEGER) AS dep_hour,
    CASE
        WHEN CAST(strftime('%H', f.scheduled_departure_ts) AS INTEGER) < 7  THEN 'Night (00-07)'
        WHEN CAST(strftime('%H', f.scheduled_departure_ts) AS INTEGER) < 10 THEN 'Early AM (07-10)'
        WHEN CAST(strftime('%H', f.scheduled_departure_ts) AS INTEGER) < 13 THEN 'Midday (10-13)'
        WHEN CAST(strftime('%H', f.scheduled_departure_ts) AS INTEGER) < 17 THEN 'Afternoon (13-17)'
        ELSE 'Evening (17-21)'
    END AS time_band,
    f.origin || '→' || f.destination AS route
FROM flight_operations f
LEFT JOIN airport_weather_daily w
    ON f.flight_date = w.date
    AND f.origin     = w.airport;


-- ============================================================
-- SECTION 2: HEADLINE KPIs
-- ============================================================

-- 2.1 Network headline KPIs
-- GDPR: Aggregate only — no individual-level data returned.
SELECT
    COUNT(*)                                        AS total_flights,
    ROUND(AVG(d15_flag)     * 100, 1)              AS d15_rate_pct,
    ROUND(AVG(d0_flag)      * 100, 1)              AS d0_rate_pct,
    ROUND(AVG(departure_delay_min), 1)             AS avg_dep_delay_min,
    ROUND(AVG(arrival_delay_min), 1)               AS avg_arr_delay_min,
    ROUND(AVG(turnaround_duration_min), 1)         AS avg_turnaround_min,
    SUM(maintenance_event_flag)                    AS total_mx_events,
    -- crew_late_flag: aggregate count only (GDPR compliant)
    SUM(crew_late_flag)                            AS total_crew_late_events
FROM flight_operations;


-- 2.2 Turnaround overrun rate
SELECT
    ROUND(
        100.0 * SUM(CASE WHEN turnaround_duration_min > 69 THEN 1 ELSE 0 END)
        / COUNT(*), 1
    ) AS turnaround_overrun_rate_pct,
    ROUND(AVG(turnaround_duration_min), 1) AS avg_turnaround_min,
    COUNT(*) AS total_flights
FROM flight_operations;


-- ============================================================
-- SECTION 3: AIRPORT & HUB ANALYSIS
-- ============================================================

-- 3.1 KPIs by departure hub
-- GDPR: crew_late_flag reported as aggregate SUM only.
-- Production: ensure source data is pseudonymised.
SELECT
    origin                                              AS hub,
    COUNT(*)                                            AS flights,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag)   * 100, 1)                    AS d15_rate_pct,
    ROUND(AVG(d0_flag)    * 100, 1)                    AS d0_rate_pct,
    ROUND(AVG(turnaround_duration_min), 1)             AS avg_turnaround,
    SUM(maintenance_event_flag)                        AS mx_events,
    SUM(crew_late_flag)                                AS crew_late_total, -- aggregate only
    ROUND(
        100.0 * SUM(CASE WHEN turnaround_duration_min > 69 THEN 1 ELSE 0 END)
        / COUNT(*), 1
    )                                                   AS overrun_rate_pct
FROM flight_operations
GROUP BY origin
ORDER BY d15_rate_pct DESC;


-- 3.2 Route-level punctuality ranking
SELECT
    origin || '→' || destination                        AS route,
    COUNT(*)                                            AS flights,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag)   * 100, 1)                    AS d15_rate_pct,
    ROUND(AVG(d0_flag)    * 100, 1)                    AS d0_rate_pct,
    ROUND(AVG(turnaround_duration_min), 1)             AS avg_turnaround,
    -- International transfer flag for GDPR compliance awareness
    CASE
        WHEN destination IN ('JFK','BOS') THEN 'USA — No UK adequacy; IDTA required for personal data'
        WHEN destination = 'DXB'          THEN 'UAE — No UK adequacy; IDTA required for personal data'
        WHEN destination IN ('CDG','MAD') THEN 'EU — UK adequacy decision applies'
        ELSE 'UK domestic'
    END                                                 AS gdpr_transfer_status,
    CASE
        WHEN AVG(d15_flag) >= 0.40 THEN 'CRITICAL'
        WHEN AVG(d15_flag) >= 0.35 THEN 'HIGH'
        WHEN AVG(d15_flag) >= 0.30 THEN 'WATCH'
        ELSE 'STABLE'
    END                                                 AS risk_status
FROM flight_operations
GROUP BY origin, destination
ORDER BY d15_rate_pct DESC;


-- ============================================================
-- SECTION 4: DELAY ROOT-CAUSE ANALYSIS
-- ============================================================

-- 4.1 Delay code mix
-- GDPR Note: CR (Crew) code shown as aggregate only.
-- Individual-level CR attribution MUST NOT appear in analytics
-- outputs accessible to unauthorised personnel.
SELECT
    primary_delay_code                                  AS delay_code,
    CASE primary_delay_code
        WHEN 'WX'  THEN 'Weather'
        WHEN 'ATC' THEN 'Air Traffic Control'
        WHEN 'MX'  THEN 'Maintenance'
        WHEN 'RDY' THEN 'Aircraft Not Ready'
        WHEN 'CR'  THEN 'Crew [aggregate only — see GDPR note]'
        ELSE 'Unknown'
    END                                                 AS delay_meaning,
    COUNT(*)                                            AS flights,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_pct,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS d15_rate_pct,
    CASE
        WHEN primary_delay_code IN ('MX','RDY','CR') THEN 'HIGH — Internal (controllable)'
        WHEN primary_delay_code = 'ATC'              THEN 'MEDIUM — Slot management'
        ELSE                                              'LOW — External (weather)'
    END                                                 AS controllability
FROM flight_operations
GROUP BY primary_delay_code
ORDER BY avg_dep_delay DESC;


-- 4.2 Delay code by airport
SELECT
    origin,
    primary_delay_code,
    COUNT(*)                                            AS flights,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS d15_pct
FROM flight_operations
GROUP BY origin, primary_delay_code
ORDER BY origin, avg_delay DESC;


-- ============================================================
-- SECTION 5: INBOUND DELAY PROPAGATION
-- ============================================================

-- 5.1 Propagation effect
SELECT
    CASE WHEN inbound_delay_min > 15
         THEN 'Inbound Delay >15 min'
         ELSE 'No Significant Inbound' END              AS inbound_status,
    COUNT(*)                                            AS flights,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_total,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS d15_rate_pct,
    ROUND(AVG(turnaround_duration_min), 1)             AS avg_turnaround
FROM flight_operations
GROUP BY inbound_status
ORDER BY avg_dep_delay DESC;


-- 5.2 Propagation severity buckets
SELECT
    CASE
        WHEN inbound_delay_min = 0   THEN '0 — No inbound delay'
        WHEN inbound_delay_min <= 10 THEN '1–10 min inbound'
        WHEN inbound_delay_min <= 20 THEN '11–20 min inbound'
        WHEN inbound_delay_min <= 30 THEN '21–30 min inbound'
        ELSE                              '30+ min inbound'
    END                                                 AS inbound_bucket,
    COUNT(*)                                            AS flights,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS d15_rate_pct
FROM flight_operations
GROUP BY inbound_bucket
ORDER BY inbound_bucket;


-- ============================================================
-- SECTION 6: TIME-OF-DAY ANALYSIS
-- ============================================================

-- 6.1 Performance by departure time window
SELECT
    CASE
        WHEN CAST(strftime('%H', scheduled_departure_ts) AS INTEGER) < 7  THEN '1 Night (00-07)'
        WHEN CAST(strftime('%H', scheduled_departure_ts) AS INTEGER) < 10 THEN '2 Early AM (07-10)'
        WHEN CAST(strftime('%H', scheduled_departure_ts) AS INTEGER) < 13 THEN '3 Midday (10-13)'
        WHEN CAST(strftime('%H', scheduled_departure_ts) AS INTEGER) < 17 THEN '4 Afternoon (13-17)'
        ELSE                                                                   '5 Evening (17-21)'
    END                                                 AS time_window,
    COUNT(*)                                            AS flights,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS d15_rate_pct,
    ROUND(AVG(turnaround_duration_min), 1)             AS avg_turnaround,
    SUM(maintenance_event_flag)                        AS mx_events
FROM flight_operations
GROUP BY time_window
ORDER BY time_window;


-- 6.2 Day-of-week performance
SELECT
    CASE strftime('%w', flight_date)
        WHEN '1' THEN '1 Mon' WHEN '2' THEN '2 Tue' WHEN '3' THEN '3 Wed'
        WHEN '4' THEN '4 Thu' WHEN '5' THEN '5 Fri' WHEN '6' THEN '6 Sat'
        WHEN '0' THEN '7 Sun'
    END                                                 AS day_of_week,
    COUNT(*)                                            AS flights,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS d15_rate_pct
FROM flight_operations
GROUP BY day_of_week
ORDER BY day_of_week;


-- ============================================================
-- SECTION 7: MONTHLY & SEASONAL TRENDS
-- ============================================================

SELECT
    strftime('%Y-%m', flight_date)                      AS year_month,
    COUNT(*)                                            AS flights,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS d15_rate_pct,
    ROUND(AVG(d0_flag)  * 100, 1)                      AS d0_rate_pct,
    ROUND(AVG(turnaround_duration_min), 1)             AS avg_turnaround
FROM flight_operations
GROUP BY year_month
ORDER BY year_month;


-- ============================================================
-- SECTION 8: WEATHER IMPACT ANALYSIS
-- ============================================================

SELECT
    CASE
        WHEN w.fog_flag = 1 OR w.storm_flag = 1 THEN 'Fog or Storm'
        WHEN w.wind_kts > 30                     THEN 'High Wind (>30 kts)'
        WHEN w.rain_mm > 5                       THEN 'Heavy Rain (>5mm)'
        WHEN w.visibility_km < 5                 THEN 'Low Visibility (<5km)'
        ELSE                                          'Normal Conditions'
    END                                                 AS weather_condition,
    COUNT(f.flight_id)                                  AS flights,
    ROUND(AVG(f.departure_delay_min), 1)               AS avg_dep_delay,
    ROUND(AVG(f.d15_flag) * 100, 1)                    AS d15_rate_pct
FROM flight_operations f
LEFT JOIN airport_weather_daily w
    ON f.flight_date = w.date AND f.origin = w.airport
GROUP BY weather_condition
ORDER BY avg_dep_delay DESC;


-- ============================================================
-- SECTION 9: RISK CLASSIFICATION (Advisory — Art. 22 Compliant)
-- ============================================================
-- GDPR Art. 22 COMPLIANCE NOTE:
-- This query produces a risk SCORE for human review only.
-- It is NOT an automated decision that significantly affects
-- individuals. Duty Ops Managers review scores and decide.
-- The model output must never be used to automatically
-- re-assign crew, cancel flights, or issue disciplinary
-- actions without human review and appropriate HR process.

SELECT
    flight_id,
    flight_date,
    origin,
    destination,
    scheduled_departure_ts,
    departure_delay_min,
    d15_flag,
    airport_congestion_index,
    inbound_delay_min,
    turnaround_duration_min,
    maintenance_event_flag,
    -- crew_late_flag: included as binary operational input;
    -- production source must be pseudonymised
    crew_late_flag,
    CASE
        WHEN airport_congestion_index > 0.8
         AND inbound_delay_min > 20             THEN 'HIGH'
        WHEN turnaround_duration_min  > 69
          OR (w.wind_kts > 30 AND w.fog_flag=1) THEN 'MEDIUM'
        WHEN maintenance_event_flag = 1         THEN 'MX_WATCH'
        ELSE                                         'LOW'
    END AS risk_level,
    -- Risk label for Dom/International GDPR transfer awareness
    CASE destination
        WHEN 'JFK' THEN 'USA-No-Adequacy'
        WHEN 'BOS' THEN 'USA-No-Adequacy'
        WHEN 'DXB' THEN 'UAE-No-Adequacy'
        ELSE 'Adequacy-OK'
    END AS gdpr_transfer_note
FROM flight_operations f
LEFT JOIN airport_weather_daily w
    ON f.flight_date = w.date AND f.origin = w.airport
ORDER BY
    CASE
        WHEN airport_congestion_index > 0.8 AND inbound_delay_min > 20 THEN 1
        WHEN turnaround_duration_min > 69 THEN 2
        WHEN maintenance_event_flag = 1   THEN 3
        ELSE 4
    END,
    departure_delay_min DESC;


-- 9.2 Risk level summary
SELECT
    risk_level,
    COUNT(*)                                            AS flights,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_pct,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS actual_d15_pct
FROM (
    SELECT f.*,
        CASE
            WHEN f.airport_congestion_index > 0.8
             AND f.inbound_delay_min > 20              THEN 'HIGH'
            WHEN f.turnaround_duration_min > 69
              OR (w.wind_kts > 30 AND w.fog_flag = 1)  THEN 'MEDIUM'
            WHEN f.maintenance_event_flag = 1          THEN 'MX_WATCH'
            ELSE                                            'LOW'
        END AS risk_level
    FROM flight_operations f
    LEFT JOIN airport_weather_daily w
        ON f.flight_date = w.date AND f.origin = w.airport
) sub
GROUP BY risk_level
ORDER BY actual_d15_pct DESC;


-- ============================================================
-- SECTION 10: AIRCRAFT & TAIL NUMBER ANALYSIS
-- ============================================================
-- GDPR note: tail_number is not personal data per se, but in
-- production may indirectly link to crew rotations. Use
-- aircraft_type aggregations for general analytics; restrict
-- individual tail number queries to authorised ops personnel.

-- 10.1 Aircraft type performance (recommended for general analytics)
SELECT
    aircraft_type,
    COUNT(*)                                            AS flights,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_dep_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS d15_rate_pct,
    ROUND(AVG(turnaround_duration_min), 1)             AS avg_turnaround,
    SUM(maintenance_event_flag)                        AS mx_events
FROM flight_operations
GROUP BY aircraft_type
ORDER BY d15_rate_pct DESC;


-- 10.2 Problem aircraft by tail number (RESTRICT IN PRODUCTION)
-- Production: restrict to Maintenance Control and Engineering
-- Director only — not general analytics dashboard.
SELECT
    tail_number,
    aircraft_type,
    COUNT(*)                                            AS flights,
    ROUND(AVG(departure_delay_min), 1)                 AS avg_delay,
    ROUND(AVG(d15_flag) * 100, 1)                      AS d15_rate_pct,
    SUM(maintenance_event_flag)                        AS mx_events
FROM flight_operations
GROUP BY tail_number, aircraft_type
HAVING COUNT(*) > 5
ORDER BY mx_events DESC, avg_delay DESC
LIMIT 20;


-- ============================================================
-- SECTION 11: EXECUTIVE SUMMARY — MASTER KPI QUERY
-- ============================================================

SELECT 'Total Flights'     AS metric, CAST(COUNT(*) AS TEXT) AS value FROM flight_operations
UNION ALL SELECT 'D15 Rate (%)',    CAST(ROUND(AVG(d15_flag)*100,1) AS TEXT) FROM flight_operations
UNION ALL SELECT 'D0 Rate (%)',     CAST(ROUND(AVG(d0_flag)*100,1) AS TEXT)  FROM flight_operations
UNION ALL SELECT 'Avg Dep Delay',   CAST(ROUND(AVG(departure_delay_min),1) AS TEXT) FROM flight_operations
UNION ALL SELECT 'MAN D15 (%)',     CAST(ROUND(AVG(d15_flag)*100,1) AS TEXT) FROM flight_operations WHERE origin='MAN'
UNION ALL SELECT 'LGW D15 (%)',     CAST(ROUND(AVG(d15_flag)*100,1) AS TEXT) FROM flight_operations WHERE origin='LGW'
UNION ALL SELECT 'LHR D15 (%)',     CAST(ROUND(AVG(d15_flag)*100,1) AS TEXT) FROM flight_operations WHERE origin='LHR'
UNION ALL SELECT 'WX Share (%)',    CAST(ROUND(100.0*SUM(CASE WHEN primary_delay_code='WX' THEN 1 ELSE 0 END)/COUNT(*),1) AS TEXT) FROM flight_operations
UNION ALL SELECT 'MX Avg Delay',    CAST(ROUND(AVG(departure_delay_min),1) AS TEXT) FROM flight_operations WHERE primary_delay_code='MX'
UNION ALL SELECT 'GDPR Status',     'Synthetic data — no real personal data processed' AS value;

-- ============================================================
-- END OF SQL QUERY LIBRARY v2.0
-- UK GDPR & DPA 2018 Compliant | ICO: ico.org.uk
-- ============================================================
