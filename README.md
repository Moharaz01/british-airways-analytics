# ✈️ British Airways On-Time Performance Control Tower

[![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)](https://python.org)
[![scikit-learn](https://img.shields.io/badge/scikit--learn-Random%20Forest-F7931E?logo=scikitlearn)](https://scikit-learn.org)
[![SQL](https://img.shields.io/badge/SQL-Query%20Library-4479A1?logo=mysql&logoColor=white)](.)
[![Power BI](https://img.shields.io/badge/Dashboard-HTML%20Control%20Tower-yellow)](.)
[![UK GDPR](https://img.shields.io/badge/UK%20GDPR-Compliant-00A86B)](https://ico.org.uk)
[![Licence: MIT](https://img.shields.io/badge/Licence-MIT-yellow.svg)](LICENSE)

An operations analytics capstone inspired by British Airways' network — turning flight punctuality data into a control-tower dashboard, a predictive delay-risk model, and a prioritised intervention playbook.

---

## 📌 What This Project Does

Airlines lose money and reputation every time a flight departs late. This project analyses **5,000 synthetic flight legs across 3 departure hubs and 8 routes** (a realistic, GDPR-safe stand-in for live operational data) to answer three questions an airline operations team actually asks:

1. **Where and why are we losing punctuality?** — root-cause breakdown by delay code, hub, route, and time of day
2. **Can we predict which departures are at risk before they happen?** — a Random Forest classifier trained on operational features
3. **What should managers actually do about it?** — an eight-action intervention playbook with quantified, trackable impact

## 🔑 Key Findings

| Finding | Metric | Recommended Action |
|---------|--------|---------------------|
| Departure delay rate significantly above target | 34.3% vs 20% target | Full eight-action prioritised playbook |
| Manchester is the highest-risk departure hub | 46% D15 rate | Minimum 55-minute turnaround standard |
| Weather accounts for the largest share of delay events | 59.4% of all events | Three-tier weather alert protocol |
| Maintenance events produce the most severe delays | 39.7-minute average | Predictive overnight maintenance scheduling |
| Inbound delay propagation affects nearly a third of the fleet | 28% of flights, +7.9 min (+42%) | Outbound rotation propagation firewall |
| Risk model is ready for operational deployment | AUC 0.782, 5-fold CV: 0.784 ± 0.022 | Quarterly model retraining cadence |
| Evening departures carry the highest D15 rate | 37.5% in the 17–21h window | Afternoon turnaround recovery protocol |

*D15 = departure delayed more than 15 minutes beyond scheduled time (IATA SSIM standard).*

## 🗂️ Deliverables

| File | What It Is |
|------|-----------|
| [`Deliverables/BA_Control_Tower_Dashboard.html`](Deliverables/BA_Control_Tower_Dashboard.html) | Six-tab interactive dashboard — open directly in any browser, no server needed |
| [`Deliverables/BA_Executive_Presentation.pptx`](Deliverables/BA_Executive_Presentation.pptx) | 11-slide executive briefing deck |
| [`Deliverables/BA_Analytics_Report_Premium.html`](Deliverables/BA_Analytics_Report_Premium.html) | Full styled analytics report |
| [`Deliverables/BA_Operations_Analytics_Report.md`](Deliverables/BA_Operations_Analytics_Report.md) | Plain-text version of the analytics report |
| [`Deliverables/BA_Manager_Intervention_Playbook.md`](Deliverables/BA_Manager_Intervention_Playbook.md) | Eight prioritised operational actions with quantified impact |
| [`Deliverables/BA_Technical_Notebook_GDPR.py`](Deliverables/BA_Technical_Notebook_GDPR.py) | Full annotated analysis pipeline (GDPR-compliant version) |
| [`Deliverables/BA_SQL_Query_Library_GDPR.sql`](Deliverables/BA_SQL_Query_Library_GDPR.sql) | 12-section SQL analysis library |
| [`Deliverables/BA_UK_GDPR_Compliance_Framework.html`](Deliverables/BA_UK_GDPR_Compliance_Framework.html) | Full UK GDPR compliance assessment and DPIA |

**Start here:** open `BA_Control_Tower_Dashboard.html` in Chrome or Edge — it's fully self-contained, no internet connection required. The six tabs cover Overview, Airports & Routes, Delay Analysis, Time-of-Day, Risk Model, and the Intervention Playbook.

## 🧠 Technical Approach

- **Root-cause analysis:** delay-code breakdown, hub and route comparison, time-of-day patterns, inbound-delay propagation quantification
- **Predictive model:** Random Forest classifier for departure delay risk — AUC 0.782, 5-fold cross-validated (0.784 ± 0.022)
- **Intervention design:** each of the eight playbook actions has a specific trigger condition, a step-by-step response, and a measurable target outcome (projected D15 trajectory: 34.3% → ~21% within 90 days)

## 🔒 UK GDPR Compliance

This project treats the synthetic dataset as if it contained real personal data, to demonstrate production-ready governance:

- `tail_number` pseudonymised to `aircraft_id` via SHA-256 hashing
- `crew_late_flag` suppressed from all shared exports and **excluded from the predictive model's feature set**, satisfying Article 22's restriction on automated decisions based on personal data
- Full DPIA, lawful-basis documentation, retention schedule, and data subject rights procedure in `BA_UK_GDPR_Compliance_Framework.html`
- A separate GDPR-safe technical notebook (`BA_Technical_Notebook_GDPR.py`) produces both an internal dataset and a shareable, personal-data-free export

## 🛠️ Running the Technical Notebook

```bash
pip install pandas numpy scikit-learn
python3 Deliverables/BA_Technical_Notebook_GDPR.py
```

## ⚠️ Assumptions and Limitations

- The dataset is synthetic — operationally realistic, but not derived from live British Airways systems. Findings are prototype results, not live operational fact.
- Weather enrichment operates at airport-day grain, not per-flight.
- Turnaround duration is recorded as a single block (fuelling, catering, cleaning, and boarding are not modelled separately).
- The risk model is recommended for quarterly retraining against live data before any production use.

## 📜 Licence

MIT Licence — free to use, modify, and distribute with attribution.

## 📬 Contact

**Mrithik Das Raz** | [LinkedIn](https://linkedin.com/in/mdrmrithik01) | [GitHub](https://github.com/Moharaz01)
