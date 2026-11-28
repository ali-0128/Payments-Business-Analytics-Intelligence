# Payments Business Analytics & Intelligence

# Payments Dataset — Data Audit & Exploratory Data Analysis
### Project 1 of 6 on an electronic payments company's data (Fintech / Payments — Egypt)

> **In one sentence:** before analyzing anything in a payments company, we need to know that the numbers we're analyzing from can be **trusted**. This project audits 8 tables (over a million transactions), finds what's sound and what needs fixing, and prepares a reliable database on which  follow-up analytics projects are built.

| | |
|---|---|
| **Tools** | Python (pandas, matplotlib) · Power Query (Excel) · SQL Server (T‑SQL, SSMS) |
| **Data** | 8 tables · 1,002,000 raw transactions · 1,200 merchants · 2023‑01 → 2026‑09 https://drive.google.com/drive/folders/1Ns4GZzM7pj4JNUu2Rbl9QBQXas4mLqN4?usp=drive_link|
| **Deliverables** | EDA report · Power Query documentation · SQL documentation + ERD + Views · Data Dictionary |
| **Status** | Precedes projects 2–6 (the foundation for all of them) |

---

## 1. The Business Problem

A payments company makes decisions (pricing, expansion, merchant performance evaluation, budgets) from numbers like TPV, revenue and decline rate. **If those numbers are built on data with duplicates or conflicting classifications, the reports will be misleading** — and so will the decisions.

**The live example from this project:** if we compute TPV from the raw transactions table as-is, we get EGP `1,121,767,486`. The correct figure (after handling the duplicates) is `1,119,599,840` — **a difference of EGP 2.17 million** caused by just 2,000 duplicated rows.

## 2. Objectives

1. Assess the **reliability** of each table (duplicates, blanks, illogical values, relationships).
2. Verify the **business logic** (is revenue equal to its components? does every decline have a reason? are the dates consistent?).
3. **Surgical cleaning** based on evidence, with no exaggeration.
4. Build a **relational database** documented with its relationships and Views.
5. Record the **data limitations** so upcoming projects don't draw conclusions from something that isn't there.

## 3. Key Questions and Their Answers

| Question | Answer |
|---|---|
| Are there duplicates? | Yes — **2,000** duplicated Transaction IDs (0.2%). All other tables: zero. |
| Are the keys unique and the relationships sound? | Yes, all PK/FK are sound, **zero orphans**. The only exception: Transaction ID. |
| Are there blank values? | Two kinds: legitimate blanks (Activation Date / End Date / Decline Reason) and an error (`Card Type`, 0.3%). |
| Are there illogical values? | No — no zero amounts, no Uptime out of range, and no transactions before merchant registration. Negative amounts = Refunds (by design). |
| Are there conflicts in the classifications? | Yes — 8 merchants with industry/city names in inconsistent casing and spacing. |
| Are the dates consistent? | 10 merchants have Activation Date before Onboarding Date → corrected from `Onboarding.End Date`. |
| Is revenue consistent with its components? | **Yes, 100%** (Revenue = Transaction + Other · GP = Revenue − Cost · GM = GP/Revenue). |
| Are declines tied to appropriate reasons? | **Yes** — Decline Reason is present ⇔ Declined, and `Incorrect PIN` appears on POS only. |
| Are there records that conflict with the merchant's status? | Not for Active merchants (all of them are active). But 19 Churned merchants made transactions after 2026‑07‑01 → there is no reliable churn date. |
| Does `Revenue.TPV` match the transactions? | After removal: **1,180 / 1,200 merchants** (before: 581). The other 20 have a total difference of 0.026%. |

## 4. Methodology

```mermaid
flowchart LR
    A[8 raw CSVs] --> B[Phase 1<br/>EDA & Audit<br/>Python]
    B -->|Issues Register<br/>+ Decisions| C[Phase 2<br/>Cleaning<br/>Power Query]
    C -->|8 clean CSVs| D[Phase 3<br/>SQL Server<br/>PaymentsDB]
    D --> E[Views for each project<br/>P2 … P6]
```

**Phase 1 — EDA (Python):** checking dimensions, types, blanks, duplicates, PK/FK, distributions, outliers (distinguishing the rare from the wrong), testing every arithmetic and logical relationship, and time coverage.
**Phase 2 — Cleaning (Power Query):** 9 documented actions, each with a reason and evidence, and the original value is preserved in an audit column whenever we modify one.
**Phase 3 — SQL Server:** loading the tables, defining PK/FK, building Base Views, project Views, post-load integrity checks, and designing a Star Schema.

## 5. Key Results

### 5.1 Data Quality
- **The data is fundamentally reliable:** all financial formulas passed 100%, and all relationships are sound.
- **3 real issues** were resolved: duplicates (🔴), naming standardization (🟠), date conflicts (🟠).
- **14 observations** were documented (not errors) so they don't mislead the analysis — the most important: negative amounts = Refunds, Inactive terminals' zeros aren't performance, and the average Take Rate (2.10%) differs from the actual weighted one (1.61%).

### 5.2 A Quick Picture of the Business (after cleaning)
| Metric | Value |
|---|---:|
| Merchants (Active / Churned / Suspended) | 890 / 211 / 99 |
| Approved TPV | EGP 1.12 billion |
| Total Revenue / Gross Profit | 21.06M / 6.40M |
| Weighted Gross Margin | 30.4% |
| Decline Rate (Purchases) | 7.65% |
| Highest Decline Rate (channel) | E‑commerce 13.5% |
| Onboarding SLA (Met) | 63.6% |
| Win Rate (Sales) | 25.8% |
| Budget: department-months Over Budget | 61.3% |

### 5.3 Hypotheses Generated for Upcoming Projects (not confirmed findings)
1. **Enterprise** = 47% of TPV but 26% of profit — its margin is 22.4% versus Micro 44.2% → *is the cause pricing or cost?* (P2)
2. **E‑commerce** has the highest Decline Rate (13.5%) and the lowest margin among industries (24.5%) (P2 / P3).
3. **Micro** and **Digital Marketing** have the highest Churned rates (24.1% / 23.0%) (P4).
4. March shows a clear rise in volume in 2025 and 2026 (P6).

## 6. Deliverables

| File | Contents |
|---|---|
| `01_EDA_Data_Quality_Report.md` | Quality report + EDA + Issues Register |
| `02_Data_Cleaning_PowerQuery.md` | Cleaning log + M code per table + Checklist |
| `03_SQL_Server_Documentation.md` | Loading + ERD + DDL + Views + Code Review + Star Schema |
| `04_Project_Documentation.md` | This file (the overall documentation) |
| `charts/` | The charts + the Database Diagram image |
| Data Dictionary | Column description tables (in your Word file — move them to `data_dictionary.md` if you like) |

## 7. Data Limitations

1. **No `Terminal_ID` in Transaction** → linking declines to terminal model is at merchant level only.
2. **No churn date** → Status is a point-in-time snapshot; an operational definition is required (e.g., last transaction).
3. **Sales isn't linked to Merchants** → no prospect-to-merchant conversion.
4. **Revenue is cumulative, not monthly** → no profitability over time.
5. **Synthetic data** → contains generation patterns (the 45-day cap in Onboarding, the 20 merchants with a small difference between Revenue and Transactions).
6. **Merchants registered before 2023** have no transaction history before 2023 (the data is cut off on the left).

## 8. Linking This Project to the Five Upcoming Projects

| # | Project | Tool | What it takes from this project | The View |
|---|---|---|---|---|
| 2 | Payments Performance & Profitability | Power BI | TPV definition · weighted Take Rate · fan-out warning | `vw_Project_Performance_Monthly` + `…_Merchant` |
| 3 | Transaction Decline Analysis & Revenue Recovery | Excel | Decline Rate definition (denominator) · terminal linking limits · `Unknown` Card Type | `vw_Project_Decline_Base` |
| 4 | Merchant Churn & Retention | Power BI | Churn limits (no date) · as-of date · Onboarding + Pricing | `vw_Project_Merchant_Churn` + `…_Monthly_Activity` |
| 5 | Merchant Growth & Revenue Expansion | Power BI | Standalone Sales · Win Rate · Weighted vs. Actual | `vw_Project_Growth_Sales` + `vw_Project_Merchant_Growth` |
| 6 | TPV Forecasting & Business Planning | Python | Complete daily series · seasonality · temporal Train/Test split | `vw_Project_TPV_Daily` + `vw_Project_TPV_Forecasting` |

## 9. Skills Demonstrated
Data Profiling · Data Quality Testing · Business-Rule Validation · Cross-table Reconciliation · Data Cleaning with justified decisions (Power Query) · Data Modeling (ERD, PK/FK, Star Schema) · T‑SQL (Views, CTEs, Integrity Checks) · Code Review · Documentation.
