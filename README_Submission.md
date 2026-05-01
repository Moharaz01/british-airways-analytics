# British Airways On-Time Performance Control Tower
## Submission Package — Reviewer Read-Me

**Candidate:** Operations Analytics Professional  
**Submission Date:** April 2025  
**Project Title:** Airline On-Time Performance and Turnaround Reliability Control Tower  
**Dataset Period:** January – October 2025  
**Dataset Scale:** 5,000 flight legs · 3 departure hubs · 8 routes  
**Classification:** Portfolio Submission — British Airways Inspired Capstone

---

## 1. Submission Contents

The following files are submitted in accordance with the Submission Instructions (Section 12 of the Project Brief). All files are professionally named and categorised below by purpose.

### 1.1 Core Submission Deliverables (Section 6 Requirements)

| # | File | Type | Requirement Fulfilled |
|---|------|------|----------------------|
| 1 | `BA_Control_Tower_Dashboard.html` | HTML · Interactive · 6 tabs | Punctuality dashboard / control tower |
| 2 | `BA_Executive_Presentation.pptx` | PPTX · 11 slides | Executive presentation |
| 3 | `BA_Analytics_Report_Premium.html` | HTML · Styled report | Operations analytics report |
| 4 | `BA_Operations_Analytics_Report.md` | Markdown | Operations analytics report (plain-text version) |
| 5 | `BA_Manager_Intervention_Playbook.md` | Markdown | Manager intervention playbook |
| 6 | `BA_Technical_Notebook_GDPR.py` | Python 3 | Technical workbook / notebook |
| 7 | `BA_SQL_Query_Library_GDPR.sql` | SQL | Technical workbook / SQL component |

### 1.2 Supporting Technical Files

| File | Purpose |
|------|---------|
| `BA_Technical_Notebook.py` | Full annotated analysis pipeline with GDPR governance notes |
| `BA_SQL_Query_Library.sql` | Extended SQL library (12 sections) |
| `BA_UK_GDPR_Compliance_Framework.html` | UK GDPR compliance assessment — 12-section interactive document |
| `BA_GDPR_Compliance_Statement.html` | Supplementary GDPR compliance statement |
| `README_Submission.md` | This document |

### 1.3 Supplementary Portfolio Documents

The following documents are included in accordance with Section 13 (Interview and CV Framing Guidance) of the Project Brief. They are supplementary to the core submission and demonstrate professional readiness for the industry.

| File | Purpose |
|------|---------|
| `CAREER_STRATEGY_AND_PORTFOLIO_GUIDE.md` | Interview preparation, CV framing, and portfolio guidance aligned with Section 13 |
| `GITHUB_README.md` | Public-facing portfolio README for GitHub deployment |

---

## 2. How to Open Each File

### Dashboard — Open This First
Open `BA_Control_Tower_Dashboard.html` in Google Chrome or Microsoft Edge. No internet connection is required. The dashboard is entirely self-contained. Navigate using the six tabs along the top:

| Tab | Contents |
|-----|---------|
| Overview | Headline KPIs, monthly D15 trend, delay code distribution |
| Airports and Routes | Hub performance comparison, route D15 ranking, scorecards |
| Delay Analysis | Root-cause breakdown, propagation impact quantification |
| Time-of-Day | D15 rate by departure window, aircraft type analysis |
| Risk Model | Feature importance, departure risk rules engine |
| Intervention Playbook | Eight prioritised actions with quantified impact and success metrics |

### Executive Presentation
Open `BA_Executive_Presentation.pptx` in Microsoft PowerPoint or Google Slides. The deck contains eleven slides structured for a 15-minute executive briefing:

1. Title slide
2. Executive summary and headline findings
3. Network KPI scorecard
4. Route performance analysis
5. Delay root-cause analysis
6. Inbound delay propagation
7. Departure delay risk model
8. Intervention playbook
9. Quantified opportunity and roadmap
10. Next steps and closing
11. UK GDPR and Data Protection Act 2018 compliance

### Analytics Report
Open `BA_Analytics_Report_Premium.html` in any modern browser. The report contains: KPI framework with IATA definitions, airport and route analysis, delay root-cause breakdown, inbound propagation analysis, predictive model performance, intervention summary with quantified projections, and a UK GDPR compliance section.

### Technical Notebook
```bash
# Install required dependencies
pip install pandas numpy scikit-learn

# Execute the GDPR-compliant version (recommended for submission)
python3 BA_Technical_Notebook_GDPR.py
```
This notebook pseudonymises `tail_number` to `aircraft_id` via SHA-256, suppresses `crew_late_flag` from all shared exports, and excludes crew data from the production model feature set in compliance with UK GDPR Article 22. It produces both an internal dataset and a shareable dataset with personal data removed.

### SQL Query Library
Open `BA_SQL_Query_Library_GDPR.sql` in DB Browser for SQLite (free download) or any compatible SQL client. Load `flight_operations.csv` and `airport_weather_daily.csv` as tables. The library contains twelve sections and runs sequentially or independently. Full UK GDPR compliance annotations are embedded throughout.

---

## 3. Key Findings Summary

| Finding | Metric | Recommended Action |
|---------|--------|-------------------|
| Departure delay rate significantly above target | 34.3% vs 20% target | Full eight-action prioritised playbook |
| Manchester is the highest-risk departure hub | 46% D15 rate | Minimum 55-minute turnaround standard |
| Weather accounts for the largest share of delay events | 59.4% of all events | Three-tier weather alert protocol |
| Maintenance events produce the most severe delays | 39.7-minute average | Predictive overnight maintenance scheduling |
| Inbound delay propagation affects nearly a third of the fleet | 28% of flights, +7.9 min (+42%) | Outbound rotation propagation firewall |
| Risk model is ready for operational deployment | AUC 0.782, 5-fold CV: 0.784 ± 0.022 | Quarterly model retraining cadence |
| Evening departures carry the highest D15 rate | 37.5% in the 17–21h window | Afternoon turnaround recovery protocol |

---

## 4. Evaluation Rubric Self-Assessment

| Criterion | Weight | Evidence in Submission |
|-----------|--------|------------------------|
| Operational understanding and KPI design | 20% | Six KPIs defined with formula, business justification, and IATA SSIM standard definitions; displayed in report and dashboard |
| Root-cause and predictive analytics quality | 25% | Random Forest classifier (AUC 0.782, 5-fold CV 0.784 ± 0.022); inbound propagation analysis; delay code breakdown; time-of-day analysis |
| Control-tower usefulness | 20% | Six-tab interactive HTML dashboard; live alert banners; colour-coded risk tiers; rules engine with operational thresholds |
| Intervention logic and quantified impact | 20% | Eight-action playbook with specific trigger conditions, step-by-step response, and measurable outcome per action; D15 trajectory from 34.3% to ~21% in 90 days |
| Documentation and communication | 15% | Analytics report, manager playbook, SQL library, GDPR compliance framework, and this README — all written in business language throughout |

---

## 5. Section 14 — Optional Advanced Extensions Implemented

The following optional extensions from Section 14 of the Project Brief have been implemented:

| Extension | Implementation Status | Detail |
|-----------|----------------------|--------|
| Crew constraints as disruption drivers | Implemented | `crew_late_flag` analysed as a delay driver; aggregate impact quantified by hub; GDPR controls applied |
| Arrival-delay propagation through rotations | Implemented | Full propagation analysis: 28% of fleet affected; +7.9 min (+42%) departure delay uplift; firewall intervention designed |
| Route-cluster interventions for hub wave management | Partially implemented | Hub-level and route-level interventions defined in playbook with route-specific turnaround standards |
| Weather shock scenario simulator | Not implemented | This optional extension was not included in scope; weather is addressed through alert protocols and model feature analysis |

---

## 6. UK GDPR and Data Protection Act 2018 — Compliance Summary

| Requirement | Status | Detail |
|------------|--------|--------|
| Data field audit | Complete | All 21 dataset fields assessed; `crew_late_flag` and `tail_number` identified as requiring controls |
| Lawful basis | Documented | Article 6(1)(b) and (f) for crew performance data; legitimate interests for operational data |
| Pseudonymisation | Applied | `tail_number` replaced with `aircraft_id` via SHA-256 hashing; mapping table held internally |
| crew_late_flag controls | Applied | Suppressed from all shared exports; presented as aggregate only; excluded from automated model |
| Article 22 — automated decisions | Compliant | `crew_late_flag` excluded from production model feature set; human-in-the-loop requirement documented |
| DPIA | Completed | Three ICO screening criteria triggered; full DPIA documented in `BA_UK_GDPR_Compliance_Framework.html` Section 6 |
| Retention schedule | Defined | Per-category retention periods documented in `BA_UK_GDPR_Compliance_Framework.html` Section 7 |
| Data subject rights | Documented | All seven rights (Articles 12–23) with response timeframes and DSAR query procedure |
| Breach notification procedure | Documented | 72-hour ICO notification rule and response timeline in Section 9 of the GDPR framework |
| Shareable dataset | Produced | `enriched_flights_shareable.csv` — personal data removed; safe for external distribution |

---

## 7. Assumptions and Limitations

- The dataset is synthetic, designed to be operationally realistic but not derived from live British Airways systems. All analytical outputs are prototype findings and should be validated against live data before operational deployment.
- Weather enrichment operates at airport-day grain. Flight-level weather exposure varies by departure time within the day and is not captured at that resolution.
- Turnaround duration is recorded as a single block. Sub-process breakdowns (fuelling, catering, cleaning, boarding) are not individually modelled.
- D15 and D0 flags follow IATA SSIM standard definitions as adapted for this dataset schema.
- The predictive risk model is recommended for quarterly retraining against live operational data before production deployment.
- All UK GDPR controls documented throughout this submission apply to real deployment scenarios. In this synthetic dataset, no real individuals are affected.

---

## 8. Metric and KPI Definitions

| Term | Definition |
|------|-----------|
| D15 | Departure delayed more than 15 minutes beyond scheduled departure time (IATA SSIM standard) |
| D0 | Departure at or before scheduled departure time |
| Turnaround overrun | Ground time exceeding the 75th percentile of the network distribution (69 minutes) |
| Propagation | Inbound aircraft arriving more than 15 minutes late, causing downstream outbound departure delay |
| AUC | Area Under the Receiver Operating Characteristic Curve — model discrimination ability (1.0 = perfect; 0.5 = random) |
| DPIA | Data Protection Impact Assessment — mandatory under UK GDPR Article 35 for high-risk processing |
| Pseudonymisation | Replacement of identifying values with artificial codes; pseudonymised data remains personal data under UK GDPR Article 4(5) |
| LIA | Legitimate Interests Assessment — required documentation when relying on Article 6(1)(f) as lawful basis |

---

*All submitted files are professionally named. Synthetic data assumptions are documented throughout. UK GDPR compliance controls are applied and evidenced. Business language is used consistently in all deliverables. Metric definitions and transformation logic are documented in this read-me and in the respective deliverable files.*
