# Merchant Churn & Retention Analytics
### Project 4 of 6 — Power BI (Fintech / Payments — Egypt)

> **In one sentence:** the hard part of churn is not counting the merchants who already stopped — it is spotting the ones who are fading *before* they stop. This project defines churn from activity, measures it by segment, industry, channel and onboarding experience, looks for early-warning signals, and turns the result into a follow-up list for Sales and Customer Success.

| | |
|---|---|
| **Tools** | SQL Server · Power Query · Data Modeling · DAX · Power BI |
| **Data** | Two SQL views: `vw_Project_Merchant_Churn` (1 row per merchant, 26 columns) and `vw_Onboarding`. Built on the cleaned data from [Project 1](../Project1_Payments_Audit_EDA/04_Project_Documentation.md) |
| **Output** | 3-page report (Executive Overview · Diagnostic & Risk · CRM & Retention) · 16 DAX measures |
| **Period** | Transactions 2023‑01‑01 → 2026‑09‑30; merchants onboarded 2021‑06 → 2026‑08 |
| **Currency** | EGP |

> **Source tags:** **[W]** = figure shown in the report (reproduced exactly from the raw data). **[S]** = supplementary figure computed while documenting, to answer questions the report does not cover.

---

## 1. Business Problem

Acquiring a merchant costs time, effort and marketing and operational spend. Losing a merchant after activation reduces payment volume and revenue and creates the need to acquire a replacement.

The real challenge is not only counting merchants who have stopped, but **finding the ones showing signs of declining activity before they stop**.

## 2. Objective

Understand merchant-loss patterns, identify the segments most exposed, and build a view that helps Sales and Customer Success intervene early.

## 3. How Churn Is Defined

The data has **no churn date** — `Merchants.Status` is a current snapshot (Project 1, observation N6). A historical churn analysis therefore needs an **operational definition**:

> **A merchant is churned when it has had no transaction for more than 60 days.**

*Why 60 days:* only **7 merchants** ever resumed after a gap longer than 60 days (the longest gap was 98 days), so inactivity beyond 60 days is, in this data, effectively permanent [S]. The result is also stable to the threshold (see 3.2).

### 3.1 Definition as built in the report vs recommended

| | As built (report) | Recommended |
|---|---|---|
| Reference date for "days since last transaction" | **2026‑11‑10** — the refresh date (41 days after the last transaction in the data) | **2026‑09‑30** — last date in the data |
| Denominator | All 1,200 merchants | **1,152 activated merchants** (48 were never activated and cannot churn) |
| Churned merchants | **265** | 244 |
| Churn rate | **22.1%** | 21.2% |
| Retention rate | 77.9% | 78.8% |
| Active (not churned) | 935 | 908 |
| Average inactivity (days) | 526.33 | 523.7 |
| TPV before churn (lifetime TPV of churned merchants) | EGP 73.68M | EGP 70.27M |

The report's figures are the "as built" column; all supplementary results below use the **recommended** column so that they do not move when the report is refreshed. How the 21 extra merchants arise: shifting the reference date by 41 days pushes 10 Churned-status, 6 Suspended-status and **5 Active-status** merchants (all Micro, last transaction 21–32 days before the data ends) over the 60-day line.

### 3.2 Threshold sensitivity [S]

| Threshold | 30 days | 45 | **60** | 90 | 120 | 180 |
|---|---:|---:|---:|---:|---:|---:|
| Churned (of 1,152 activated, at 2026‑09‑30) | 260 | 251 | **244** | 232 | 221 | 196 |
| Churn rate | 22.6% | 21.8% | **21.2%** | 20.1% | 19.2% | 17.0% |

### 3.3 Agreement with the status field [S]
Of the 262 activated merchants tagged *Churned* or *Suspended*, 244 are also inactive >60 days. The other 18 are tagged but transacted within the last 60 days. **No `Active`-status merchant is inactive for more than 60 days** at the end of the data.

## 4. Business Questions and Answers

### 4.1 Understanding churn

| Question | Answer | Source |
|---|---|---|
| What is the churn rate over the period? | **22.1%** as built (265 of 1,200). **21.2%** of activated merchants (244 of 1,152) at 2026‑09‑30. Cumulative over 2021–2026 activations, not a rate per year. | [W] + [S] |
| Which industries and segments churn more? | **Industry** (report, all-merchant base): E‑Commerce 24% · Retail 24% · Food & Beverage 23% · Services 20% · Hospitality 20% · **Healthcare 16%**. **Segment** (activated base): **Micro 27.1%** · SMB 15.5% · Enterprise 10.5%. | [W] + [S] |
| Does churn differ by acquisition channel? | **Yes:** Partner 26.4% · Digital Marketing 25.8% · Inbound 20.7% · **Direct Sales 12.8%**. | [S] |
| Is onboarding duration linked to churn? | **Yes.** Churn is 16–17% when onboarding takes ≤14 days and **29–33%** above 14 days (15–21 days 29.9% · 22–30 days 29.4% · 31–45 days 32.5%). SLA breached 30.3% vs met 16.5%. Compliance-flagged 41.4% vs cleared 18.7%. | [S] |
| Does retention differ by payment model? | Retention: POS **81.6%** · Omnichannel 80.6% · **Online 74.2%** (churn 18.4% · 19.4% · 25.8%). | [S] |
| Does churn differ by city? | Mildly: Port Said 25.9% (54 merchants) · Giza 22.3% · Mansoura 22.1% · Cairo 21.4% · Hurghada 20.3% · Alexandria 19.7% · Tanta 19.5% · Assiut 18.8%. Differences are small; many city × industry cells have fewer than 10 merchants (8 of 48). | [S] |

![Churn drivers](Images/supp_01_churn_drivers.png)

### 4.2 Risk signals

| Question | Answer | Source |
|---|---|---|
| Does TPV fall before a merchant stops? | **Yes, moderately.** In the 90 days before their last transaction, churned merchants' approved TPV is **30% lower** than in the preceding 90 days; for retained merchants the same comparison is −2%. | [S] |
| Do transaction counts fall gradually? | Churned merchants average 65 transactions in the second-to-last 90 days, then **47** in the final 90 (−28%); retained merchants 111 → 105 (−5%). | [S] |
| Are there long inactivity periods? | **Yes — and mostly old.** Median inactivity of churned merchants is ~450 days and **80% have been silent for more than 180 days**; average inactivity is 526 days. Only 48 merchants stopped within the last 61–180 days. | [W] + [S] |
| Does technical performance explain lower activity? | **No evidence.** Churn by incidents-per-terminal tertile: low 21.6% · mid 12.4% · high 22.0% (no trend). Uptime 96.46% (churned) vs 96.68% (retained). The 701 incidents on the Diagnostic page is the all-merchant lifetime total. | [W] + [S] |
| Do patterns differ across sectors? | Churn is highest in E‑Commerce and Food & Beverage and lowest in Healthcare, but the sector gap (16%–24%) is smaller than the segment (10%–27%), channel (13%–26%) or risk-tier (17%–46%) gaps. | [W] + [S] |

### 4.3 Supporting retention decisions

| Question | Answer | Source |
|---|---|---|
| Which merchants need follow-up? | **Win-back:** 48 merchants that stopped 61–180 days ago hold EGP 26.1M of lifetime TPV; the largest is **MERCH‑00889** (Enterprise, TPV 10.7M, last transaction 67 days before the end of the data). **Watch-list:** 5 Micro merchants (last transaction 21–32 days before the end) that the report currently counts as churned. | [S] |
| Which segments deserve tailored programmes? | **Micro × High-risk tier (50.8%)**, SMB × High-risk (42.5%), Online merchants (25.8%), Partner and Digital Marketing-acquired merchants, and merchants with a breached SLA or a compliance flag at onboarding. | [S] |
| Which early-warning indicators can be monitored? | See Section 8.2. | — |
| How is the impact of retention actions measured? | See Section 8.3. | — |

### 4.4 Additional diagnostic questions

| Question | Answer | Source |
|---|---|---|
| Are small-ticket merchants more exposed? | **Yes.** Average approved ticket EGP 816 (churned) vs 1,100 (retained), −26%. Churned merchants' lifetime TPV averages EGP 0.29M vs 1.16M. | [S] |
| Do churned merchants experience more declines? | Decline rate 9.76% (churned) vs 7.46% (retained) — a link to Project 3. | [S] |
| What is the value at stake? | Churned merchants account for **6.3% of lifetime TPV (EGP 70.3M)** and **7.5% of revenue (EGP 1.57M of 21.06M)**. | [S] |

## 5. KPIs

| KPI | Definition | Value (as built) | Source |
|---|---|---|---|
| **Total Merchants** | All merchants | 1,200 | [W] |
| **Churned Merchants** | `Days_Since_Last_Transaction` > 60 | 265 | [W] |
| **Merchant Churn Rate** | Churned ÷ Total Merchants | 22% | [W] |
| **Retention Rate** | 1 − Churn Rate | 78% | [W] |
| **Active Merchants** | Total − Churned *(includes 48 never-activated merchants; differs from the `Active` status = 890)* | 935 | [W] |
| **TPV Before Churn** | Lifetime TPV of churned merchants | EGP 73.68M | [W] |
| **Merchant Inactivity Duration** | Average `Days_Since_Last_Transaction` of churned merchants | 526.33 days | [W] |
| **Transaction Frequency** | Average lifetime `Total_Transactions` per merchant, by status | Active 1.03K · Suspended 0.33K · Churned 0.26K | [W] |
| **Avg TPV by status** | Average lifetime TPV per merchant | Active 1.175M · Suspended 0.261M · Churned 0.226M | [W] |
| **Change in TPV** | Approved TPV, last 90 days vs previous 90 days before stopping | churned −30% · retained −2% | [S] — not in report |
| **Recovery Rate** | Merchants that resumed after a >60-day gap | 7 merchants (0.6% of activated) | [S] — defined in model, not shown |

*Also defined in the model but not shown on the three pages: ARPM, LTV, At_Risk_Merchants_Count, Churned_Followup_Count.*

## 6. Data

### 6.1 Sources

| View | Grain | Content |
|---|---|---|
| `vw_Project_Merchant_Churn` | 1 row per merchant (1,200) | Merchant attributes, lifetime TPV/revenue/profit, transaction and decline counts, terminal and incident totals, `Last_Transaction_Date`, `Days_Since_Last_Transaction` |
| `vw_Onboarding` | 1 row per merchant (1,200) | `Onboarding_ID`, `Start_Date`, `End_Date`, `Days_In_Process`, `SLA_Status`, `Documents_Status`, `Compliance_Status`, `Owner`, `Status` |

> **SQL definitions:** *(paste both view definitions here.)* Data files are not uploaded to GitHub.

### 6.2 `vw_Project_Merchant_Churn` columns (26)
`Merchant_ID` · `Merchant_Type` · `Industry` · `Segment` · `City` · `Onboarding_Date` · `Activation_Date` · `Merchant_Status` · `Primary_Channel` · `Acquisition_Channel` · `Risk_Level` · `TPV` · `Approved_TPV` · `Total_Revenue` · `Gross_Profit` · `Gross_Margin` · `Total_Transactions` · `Approved_Transactions` · `Declined_Transactions` · `Last_Transaction_Date` · `Days_Since_Last_Transaction` · `Total_Terminals` · `Active_Terminals` · `Average_Uptime` · `Total_Technical_Incidents` · `Total_Failed_Transactions`

## 7. Methodology

```mermaid
flowchart LR
    A[PaymentsDB<br/>2 SQL views] --> B[Power Query<br/>de-duplicate + standardise]
    B --> C[Data model<br/>1:1 on Merchant_ID]
    C --> D[DAX<br/>16 measures]
    D --> E[3-page<br/>Power BI report]
```

1. **SQL Server:** `vw_Project_Merchant_Churn` aggregates transactions and terminals per merchant and computes days since the last transaction; `vw_Onboarding` supplies onboarding speed and compliance.
2. **Power Query** (`Merchant_Churn` query): `Source → Removed Duplicates → Replaced Value ×10 → Filtered Rows`. The ten replace steps standardise inconsistent industry and city spellings (the issue documented in Project 1).

![Power Query](Images/power_query.png)

3. **Data model:** `Merchant_Churn` ↔ `Onboarding`, one-to-one on `Merchant_ID`, filtering in both directions; plus the `All_Measures` table.

![Data model](Images/data_model.png)

4. **DAX measures (`All_Measures`):** Active_Merchants · ARPM · At_Risk_Merchants_Count · Average_Transaction_Frequency · Avg TPV · Avg_Inactivity_Duration · Churned Merchants · Churned_Followup_Count · Churned_Merchants · LTV · Merchant_Churn_Rate · Recovery_Rate · Retention_Rate · Total Merchants · Total_TPV · TPV_Before_Churn.

![Measures](Images/measures.png)

5. **Report:** a storytelling flow — *what happened* (overview) → *why / who is at risk* (diagnostic) → *who to call* (action list).

## 8. Report Pages

### Page 1 — Executive Overview
![Overview](Images/page1_executive_overview.png)
- KPI cards: Total Merchants 1,200 · Churned 265 · Active 935 · Retention 78% · Churn 22%.
- *Merchant Status Distribution* shows the **status field** (Active 74% · Churned 18% · Suspended 8%) — a different definition from the activity-based KPIs.
- *Churn vs Retention by Month* groups merchants by the **calendar month of their activation date** (all years combined): it shows seasonality in *when merchants were activated*, not when they churned.
- *Churn Rate by City, Segment and Industry* matrix (drillable); overall 22%; highest cell Port Said × Food & Beverage 56% (**5 of 9 merchants**).
- Slicers: City · Merchant_Type · Year.

### Page 2 — Diagnostic & Risk Analysis
![Diagnostic](Images/page2_diagnostic_risk.png)
- Cards: average inactivity 526 days · 701 technical incidents (lifetime, all merchants) · TPV before churn EGP 73.68M.
- Bubble chart: days since last transaction vs TPV, sized by revenue, coloured by segment. The big bubble at ≈110 days and EGP 10.7M is MERCH‑00889.
- *Avg Transaction and Avg TPV by Status*: Active merchants average EGP 1.175M TPV against 0.261M (Suspended) and 0.226M (Churned).
- Matrix of acquisition channel × status with merchant counts, churned counts and inactivity.

### Page 3 — Actionable CRM / Retention List
![CRM list](Images/page3_crm_retention_list.png)
- Merchant-level table: `Merchant_ID`, `Total_TPV`, days since last transaction, with conditional formatting; slicers City · Industry · Segment.

## 9. Key Findings

1. **Churn is about one in five activated merchants (21–22%)** and is insensitive to the threshold (17%–23% from 30 to 180 days), because inactivity is bimodal: once a merchant is silent for 60 days it almost never returns (7 exceptions, longest gap 98 days).
2. **Most churn is old news.** 80% of churned merchants have been silent for more than 180 days; the average inactivity of 526 days describes history, while the actionable window (61–180 days) holds only 48 merchants and EGP 26.1M of lifetime TPV.
3. **Who churns:** Micro (27.1%), Online (25.8%), Partner/Digital Marketing-acquired (26.4% / 25.8%) and High-risk-tier (46.4%) merchants; Enterprise (10.5%), Direct Sales (12.8%), Low-risk (17.0%) and POS (18.4%) hold best.
4. **The onboarding experience is the strongest early signal:** churn almost doubles when onboarding takes more than 14 days (29–33% vs 16–17%), when the SLA is breached (30.3% vs 16.5%) or when compliance is flagged (41.4% vs 18.7%). *Association, not proof of cause: risk tier and compliance flags may overlap.*
5. **Churned merchants fade before they stop:** approved TPV −30% and transactions −28% in the last 90 days, against −2% and −5% for retained merchants. *Measured backwards from the last transaction, so the effect is partly built in; use it as a monitoring rule, not a forecast.*
6. **Churned merchants are smaller and see more declines:** ticket −26%, decline rate 9.8% vs 7.5%.
7. **Technical performance does not explain churn** (no trend across incident tertiles; uptime 96.5% vs 96.7%).
8. **The value at stake is concentrated:** churned merchants hold 6.3% of TPV and 7.5% of revenue, and one recent Enterprise loss (MERCH‑00889, EGP 10.7M) is 15% of all churned TPV.

## 10. Recommendations and Measurement

### 10.1 Priorities *(hypotheses to validate)*

| # | Action | Evidence |
|---|---|---|
| 1 | **Win-back outreach to the 48 recent losses**, starting with the largest (MERCH‑00889, MERCH‑00462, MERCH‑00148, MERCH‑01071) | EGP 26.1M lifetime TPV; Recovery is rare (0.6%), so timing matters |
| 2 | **Fix the onboarding experience:** target the >14-day SLA breach and clear compliance reviews faster | Churn 29–33% vs 16–17%; flagged 41% vs 19% |
| 3 | **Review acquisition quality for Partner and Digital Marketing**, and scale what Direct Sales does | 26% vs 13% churn |
| 4 | **Dedicated programme for Micro × Online × High-risk merchants** | Micro 27%, Online 26%, High-risk Micro 51% |
| 5 | **Watch-list rules** (below) | Signals appear before the 60-day line |

### 10.2 Early-warning indicators (rule-based)

| Signal | Rule |
|---|---|
| Silence | No transaction for 30+ days *(at 2026‑09‑30, 16 merchants are silent 31–54 days and not yet past 60; 15 already carry a Churned/Suspended status)* |
| Taper | Approved TPV or transaction count down 25%+ over 90 days vs the previous 90 |
| Onboarding | SLA breached (>14 days) or compliance flagged |
| Risk tier | High |
| Decline experience | Merchant decline rate well above the portfolio rate (Project 3) |

### 10.3 Measuring retention actions

| Metric | Definition | Baseline |
|---|---|---|
| Churn rate | Churned ÷ activated, fixed reference date | 21.2% |
| Cohort retention | Share of an activation cohort still transacting at 90/180/365 days | Cohorts activated 2021–2025: 20%–28% churned to date |
| Win-back rate | Churned merchants that resume transacting | 0.6% |
| Revenue retained | Revenue of treated merchants vs matched untreated | — |

**Design:** pilot vs control within the same segment and channel; compare cohorts of the same age; no information from after the churn date in any scoring rule.

## 11. Limitations

1. No churn date — churn is defined from inactivity (threshold, reference date and denominator stated in Section 3).
2. `Revenue` is a lifetime summary, so *TPV before churn* is lifetime TPV, not a period trend.
3. Transactions start in 2023 while merchants date from 2021, so history before 2023 is invisible.
4. The report contains no predictive model; "early warning" here is rule-based. Any future model must be trained only on information available before each merchant's churn date.
5. Synthetic data.

## 12. Skills Demonstrated
Operational definition of churn · Denominator and reference-date discipline · Cohort and driver analysis · Early-warning design · One-to-one modelling and DAX · Action-oriented dashboard storytelling.
