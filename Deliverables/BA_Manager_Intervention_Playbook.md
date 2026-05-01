# British Airways Operations — Manager Intervention Playbook
## On-Time Performance Control Tower

**Document type:** Operational Reference  
**Audience:** Duty Operations Managers, Hub Controllers, Turnaround Managers  
**Period:** April 2025 onwards  
**Owner:** Operations Analytics / Performance Management  
**Version:** 1.0

---

## How to Use This Playbook

This playbook translates analytics findings into **concrete actions** for every shift. Each section answers three questions:
1. **What signal triggers the action?** (What you see)
2. **What do you do?** (Step-by-step response)
3. **How do you know it worked?** (Measurable outcome)

Work through **Priority 1** actions first — they deliver the greatest D15 reduction. Priority 2 actions run in parallel once P1s are embedded.

---

## Current Performance Baseline (Jan–Oct 2025)

| Metric | Current | Target | Gap |
|--------|---------|--------|-----|
| D15 Rate (network) | 34.3% | ≤20% | **−14.3pp** |
| D0 Rate (on time) | 4.5% | ≥30% | **−25.5pp** |
| Avg Dep Delay | 21.2 min | ≤10 min | **+11.2 min** |
| MAN D15 Rate | 46% | ≤25% | **−21pp** |
| LGW D15 Rate | 37% | ≤25% | **−12pp** |
| LHR D15 Rate | 31% | ≤20% | **−11pp** |
| Turnaround Overrun | 25% | ≤15% | **−10pp** |

---

## PRIORITY 1 — IMMEDIATE ACTIONS (This Week)

---

### P1-A: Weather Response Protocol

**Why this matters:** Weather (WX) accounts for 59.4% of all delay events and drives a D15 rate of 48% — the highest of any delay code. Most WX delays are *reactive* — we respond after deterioration has already started. The fix is to act before the weather arrives.

**Trigger conditions:**
- Met Office forecast: rain_mm > 5mm for departure window
- Visibility forecast: < 5 km for departure window
- fog_flag = 1 for origin airport
- Wind: > 30 kts sustained

**Action steps:**
1. **T−3 hours before first affected wave:** Review Met Office hourly forecast for origin airports
2. **T−2.5 hours:** If any trigger met, activate AMBER weather protocol:
   - Brief all gate and ramp supervisors
   - Pre-deploy de-icing units to apron
   - Alert catering/fuel crews to adjust timing
3. **T−2 hours:** If 2+ triggers met, activate RED weather protocol:
   - Notify Duty Operations Manager (DOM) immediately
   - Contact NATS for possible slot absorption requests
   - Brief cabin crew on potential delay — early boarding initiated
4. **T−1 hour:** Final go/no-go on runway conditions
5. **Post-event:** Log WX delay reason code and actual delay in system for model re-training

**Success measure:** WX-triggered D15 rate reduced from 48% to ≤35% within 60 days

---

### P1-B: Manchester Hub Turnaround Standard

**Why this matters:** MAN has a 46% D15 rate — the highest in the network — despite having the *lowest* average delay (18 min). The root cause is structural: MAN's average turnaround is only **48 minutes**, leaving virtually no buffer. Even a minor delay in one ground process cascades into a D15 breach.

**Trigger conditions:**
- Any MAN departure with scheduled turnaround < 55 minutes
- MAN actual turnaround tracking shows > 45 minutes elapsed at T−10 min to departure

**New standards (effective immediately):**

| Route Type | Old Minimum | New Minimum |
|-----------|-------------|-------------|
| MAN→CDG (short-haul) | 45 min | 55 min |
| MAN→Any medium-haul | 50 min | 60 min |

**Action steps:**
1. **Scheduling review:** Identify all MAN rotations with turnarounds scheduled under 55 min. Flag for schedule team adjustment in next cycle.
2. **Shift handover:** Each MAN Turnaround Manager (TM) receives a prioritised list of tight-turnaround flights at start of shift.
3. **T−40 min:** TM confirms ground process status (fuelling %, catering on board, cleaning complete) for all rotations with < 55 min turnaround.
4. **T−20 min:** If any critical process incomplete, TM escalates to DOM immediately — no silent delays.
5. **T−10 min:** If departure looks at risk, TM initiates early boarding regardless of cleaning completion status (finishing clean on board).
6. **Weekly review:** DOM reviews MAN turnaround times every Monday; any route with >3 overruns in a week triggers a ground process audit.

**Success measure:** MAN D15 rate from 46% → ≤35% within 60 days; turnaround overrun rate from 25% → 15%

---

### P1-C: Inbound Delay Propagation Firewall

**Why this matters:** 48.7% of the fleet is exposed to inbound delay on any given day. A late inbound aircraft creates a +7.8 minute departure delay uplift on the outbound rotation — a 41% increase. This is network-wide contagion: one late inbound can trigger a chain of 3–5 subsequent delays through the rotation cycle.

**Trigger conditions:**
- Any inbound aircraft projected to arrive > 15 minutes behind schedule (ATD + flight time > STD + 15 min)
- Source data: OPS system real-time tracking, refreshed every 10 minutes

**Action steps:**
1. **Identification:** Operations Control monitors all inbound arrivals. When system projects inbound arrival >15 min late, the **outbound rotation is automatically flagged** on the watch-list.
2. **Notification (immediately on flag):**
   - Gate team alerted: prepare for compressed turnaround
   - Turnaround Manager assigned to flight as dedicated controller
   - Catering, fuel, cleaning crews told to be ready and in position before aircraft blocks on
3. **Fast-turnaround protocol:**
   - Fuel truck positioned at gate 10 min before projected arrival
   - Catering trolleys staged at airbridge
   - Cabin cleaning team briefed to begin immediately on door open — no waiting for catering
   - Boarding cards issued and boarding opened in-system as soon as outbound load confirmed
4. **Passenger notification:** If outbound delay appears likely (>10 min), notify passengers at gate with updated ETD — do not hold silent.
5. **Next rotation:** If outbound still delayed at pushback, flag *its* outbound rotation immediately — propagation watch activates on the next leg automatically.

**Success measure:** Average departure delay for propagation-affected flights from 27.0 → ≤22.0 min within 30 days

---

## PRIORITY 2 — SHORT-TERM ACTIONS (30 Days)

---

### P2-A: Predictive Maintenance Scheduling

**Why this matters:** Maintenance (MX) events produce the **highest average delay of any code: 39.7 minutes**. Each MX event grounds an aircraft mid-rotation. With proper predictive scheduling, most MX work can be moved to overnight windows when aircraft are parked — eliminating in-service disruptions.

**Action steps:**
1. **Tail number watch-list:** Engineering team flags tail numbers with upcoming scheduled maintenance items (next 7 days). These tails are deprioritised for high-frequency daytime rotations.
2. **Overnight block booking:** All non-AOG (Aircraft on Ground) maintenance planned during 22:00–05:00 window. DOM reviews schedule to confirm affected tails have overnight parking at correct base.
3. **MX event logging:** Every MX event coded with root cause (scheduled check overrun, unplanned defect, part unavailability). Monthly review by Maintenance Control with Engineering Director.
4. **B777 priority pilot:** B777 fleet has highest MX event rate in dataset. Pilot predictive scheduling on this type first.

**Success measure:** MX-related delay events reduced by 40% within 60 days; avg MX delay from 39.7 → ≤20 min

---

### P2-B: ATC Slot Pre-Coordination

**Why this matters:** Airport congestion index is the **#1 predictive feature** in the risk model (21.5% importance). ATC delays average 24.1 minutes. Pre-coordination with NATS (National Air Traffic Services) can secure revised slots for high-risk flights before congestion peaks.

**Action steps:**
1. **Risk model output:** Operations Control receives a departure risk score (0–100) for every flight, updated at T−4 hours and T−2 hours.
2. **HIGH RISK flights (score >70):** Duty Operations Manager contacts NATS slot coordination desk at T−3 hours to request preferred departure window.
3. **NATS liaison officer:** During peak periods (07:00–09:00 and 16:00–19:00 at LHR), one Operations Control officer is dedicated to NATS liaison — not assigned to other duties.
4. **Slot absorption strategy:** On high-congestion days, identify low-priority rotations that can absorb an extra 10–15 min ground time to protect slot sequence for high-value/connecting flights.

**Success measure:** ATC-related average delay from 24.1 → ≤20 min; ATC D15 rate from 18% → ≤14%

---

### P2-C: Route-Specific Turnaround Standards

**Why this matters:** The current network has one overrun threshold (69 minutes). Different routes require different standards. Long-haul routes inherently require more ground time (catering, wide-body cleaning, fuel volume) but the current system treats all aircraft equally.

**New Minimum Ground Time Standards:**

| Route Profile | Aircraft Type | Min Ground Time |
|--------------|--------------|----------------|
| Long-haul (JFK, DXB) | B777, B787, A350 | 75 min |
| Medium-haul (MAD, BOS) | A350, B787 | 60 min |
| Short-haul (CDG) | A321, A320 | 50 min |
| MAN all routes | All types | 55 min |

**Action steps:**
1. **Turnaround Countdown Boards:** Install physical countdown boards at all MAN, LGW, and LHR remote stands showing minutes remaining to STD and colour-coded status (Green/Amber/Red).
2. **KPI ownership:** Each Turnaround Manager is accountable for turnaround overrun rate on their shift. Weekly reporting to DOM.
3. **Overrun post-mortem:** Any turnaround exceeding standard by >15 minutes requires a 5-minute debrief with the TM within 2 hours of the event.

**Success measure:** Turnaround overrun rate from 25% → 15%; RDY-code delays reduced by 30%

---

## PRIORITY 3 — STRATEGIC ACTIONS (90 Days)

---

### P3-A: Deploy Risk Scoring System to Operations Control

The departure delay risk model (AUC 0.80) should be productionised and embedded in the Operations Control display system.

**Implementation requirements:**
- Risk score (0–100) displayed on Operations Control screen for every departing flight
- Score refreshed at T−4h, T−2h, T−1h
- Flights scoring >70 highlighted in RED, 40–70 in AMBER, <40 in GREEN
- Assign a P1-C Fast-Turn protocol automatically to all RED-scored flights
- Re-train model quarterly with previous quarter's data

---

### P3-B: Operations KPI Dashboard — Shift-Level Accountability

**Cadence:**
- **Daily stand-up (07:30):** DOM reviews overnight D15 rate by hub. Any hub >40% D15 the prior day triggers a 15-minute root cause discussion.
- **Weekly (Monday):** Route D15 table reviewed. Any route >40% D15 for the week requires written action plan from Hub Manager.
- **Monthly:** Delay code mix reviewed. Trend in WX/ATC/MX/RDY/CR shifts tracked against playbook actions.
- **Quarterly:** Risk model re-trained. Feature importances reviewed. Playbook updated.

---

## Quick Reference — D15 Risk Thresholds

Use this table at a glance when monitoring the board:

| Signal | Threshold | Action |
|--------|-----------|--------|
| Congestion index | > 0.80 | Contact NATS — HIGH RISK |
| Inbound delay | > 15 min | Activate propagation firewall |
| Turnaround elapsed | > 45 min (short-haul) | TM escalation to DOM |
| Wind speed | > 30 kts | Activate weather amber protocol |
| Fog flag | = 1 | Pre-position ground equipment |
| Maintenance flag | = 1 | Engineering to confirm AOG/non-AOG |
| Crew late flag | = 1 | Crew control — standby crew check |

---

## Escalation Matrix

| Issue Type | First Contact | If Unresolved → | Timebox |
|-----------|--------------|-----------------|---------|
| Turnaround overrun >15 min | Turnaround Manager | Duty Ops Manager | 5 min |
| Propagation watch triggered | Ops Control Officer | DOM | Immediate |
| MX event during daytime | Engineering | Duty Ops Manager + Engineering Director | 10 min |
| Weather RED protocol | DOM | Head of Operations | Immediate |
| ATC holding pattern >20 min | NATS liaison | DOM + NATS Tactical | 5 min |

---

## Glossary

| Term | Definition |
|------|-----------|
| D15 | Departure delayed more than 15 minutes from scheduled departure time |
| D0 | Departed at or before scheduled departure time |
| STD | Scheduled Time of Departure |
| ATD | Actual Time of Departure |
| DOM | Duty Operations Manager |
| TM | Turnaround Manager |
| AOG | Aircraft on Ground (unserviceable) |
| ATC | Air Traffic Control |
| WX | Weather delay code |
| MX | Maintenance delay code |
| RDY | Aircraft Not Ready delay code |
| CR | Crew delay code |
| NATS | National Air Traffic Services |

---

*This playbook is a living document. Update after each quarterly model refresh. All metrics and thresholds should be reviewed against actual outcomes and adjusted accordingly. Synthetic dataset assumptions apply — validate all thresholds against live operations data before production deployment.*

---

## SECTION 7: UK GDPR & DATA PROTECTION COMPLIANCE

*This section is mandatory reading for all Operations Managers who use the Control Tower analytics system.*

---

### 7.1 Your Legal Obligations as a Data User

You are a **data user** — you access and act on personal data on behalf of British Airways as data controller. Under the UK GDPR and Data Protection Act 2018, you have personal legal obligations. Ignorance of the law is not a defence before the ICO.

**Your key obligations:**
- Use data **only for the purpose it was collected** — operational punctuality improvement (purpose limitation, Art. 5(1)(b))
- Access **only the data you need** for your role (data minimisation, Art. 5(1)(c))
- **Never share** personal data outside authorised channels — no screenshots of crew data to personal phones, no emailing CSVs to personal accounts
- **Report any suspected data breach immediately** to the DPO — even accidental ones (72-hour notification requirement, Art. 33)
- Ensure any **decisions affecting individual crew members** are made by you — not by the automated system alone (Art. 22)

---

### 7.2 What is Personal Data in This System?

| Field | Personal Data? | Who Can Access Row-Level? |
|-------|---------------|--------------------------|
| `crew_late_flag` | **YES — employee performance data** | HR, Crew Control, Operations Director only |
| `tail_number` / `aircraft_id` | Quasi-identifier — pseudonymised | Operations team (pseudonymised form only) |
| `maintenance_event_flag` | No (aircraft data) | All authorised users |
| Flight performance fields | No (operational data) | All authorised users |
| Weather fields | No (environmental data) | All authorised users |

**Rule of thumb:** If the data relates to a specific person (crew member, maintenance engineer), it is personal data. Treat it accordingly.

---

### 7.3 crew_late_flag — Special Handling Rules

The `crew_late_flag` field records whether a crew member reported late for duty. It is **employee personal data** protected under UK GDPR. You must follow these rules:

1. **Never view or share crew_late_flag at individual flight level** without DPO authorisation
2. **Dashboard shows aggregate rates only** — this is by design and legally required
3. **Never use crew_late_flag data in disciplinary decisions without HR involvement** — always contact HR and Crew Control first
4. **Crew members have the right to know their data is used** — if a crew member asks what data is held about them, direct them to submit a DSAR through HR
5. **If you suspect a crew member's data is inaccurate** — escalate to HR and the DPO; do not attempt to correct it yourself

---

### 7.4 Article 22 — The Risk Model and Individual Decisions

The Control Tower's departure delay risk model assigns risk scores (HIGH / MEDIUM / LOW) to flights. Under **UK GDPR Article 22**, you must ensure:

- **A human (you) makes every decision** — the risk score is advisory, not binding
- **Never automatically cancel, reroute, or take action against crew** based solely on a model score
- If a crew member asks why a decision was made, you must be able to **explain it in plain English** — "the model said so" is not acceptable
- **Any crew member can request human review** of a model-influenced decision — this right is legally protected

**Practical example:** If the risk model flags a rotation as HIGH RISK and you respond by reassigning a crew member, that decision must be documented as yours — with your reasoning — not attributed to the model.

---

### 7.5 Data Breach — What to Do

A data breach includes: losing a device with data on it, accidentally emailing data to the wrong person, a system being hacked, or accidentally leaving a spreadsheet visible.

**72-hour rule:** The ICO must be notified within 72 hours if the breach is likely to cause risk to individuals.

**Your immediate actions:**
1. **Stop and contain** — close the file, disconnect the device, alert IT Security
2. **Do not investigate alone** — notify your line manager AND the DPO immediately
3. **Preserve evidence** — do not delete anything
4. **Document what happened** — time, data involved, how many individuals affected, what you did
5. **DPO decides** whether ICO notification is required — this is not your decision to make

---

### 7.6 Data Subject Access Requests (DSARs)

A crew member has the legal right to request all personal data held about them (UK GDPR Art. 15). If a crew member approaches you with a DSAR:

- **Do not respond yourself** — direct them to HR or the DPO
- Do not confirm or deny what data is held — let HR handle this
- The organisation has **one calendar month** to respond
- Failing to respond within one month is a breach of UK GDPR

---

### 7.7 International Data Transfers

Some routes in this dataset involve destinations with no UK adequacy decision:

| Destination | Adequacy Status | Requirement |
|-------------|----------------|-------------|
| JFK, BOS (USA) | ❌ No UK adequacy | IDTA (International Data Transfer Agreement) required if personal data shared with US partners |
| DXB (UAE) | ❌ No UK adequacy | IDTA or binding corporate rules required |
| CDG (France), MAD (Spain) | ✅ EU adequacy | Standard clauses apply post-Brexit |

**Practical implication:** If you share any operational data (including crew data) with partner airlines, ground handlers, or vendors in the USA or UAE, the DPO must have approved the data transfer mechanism first.

---

### 7.8 Quick Reference Card (Print This)

```
UK GDPR — Operations Manager Quick Reference
─────────────────────────────────────────────
✓ crew_late_flag = personal data → aggregate only, HR+DPO access
✓ Risk model = advisory only → YOU make the decision, not the model
✓ Data breach → contain → DPO → 72-hour ICO clock starts NOW
✓ DSAR from crew → send to HR/DPO → 1 month to respond
✓ Sharing data outside UK? → DPO approval required first
✓ Unsure if something is allowed? → Ask the DPO BEFORE acting
─────────────────────────────────────────────
DPO Contact: [Insert DPO email/phone]
ICO Helpline: 0303 123 1113
ICO Breach Report: reportable.ico.org.uk
```

