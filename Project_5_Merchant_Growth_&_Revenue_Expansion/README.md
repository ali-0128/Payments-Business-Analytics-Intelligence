# Merchant Growth & Revenue Expansion Analytics
### Project 5 of 6 — Power BI (Fintech / Payments — Egypt)

> **In one sentence:** Project 2 explains what happened and how the business looks today; this project looks forward — where TPV and revenue can grow, whether growth comes from new merchants or deeper use by existing ones, and which opportunities are worth pursuing, with profitability and risk kept in view.

| | |
|---|---|
| **Tools** | SQL Server · Power Query · Data Modeling · DAX · Power BI |
| **Data** | Two SQL views from `PaymentsDB`: `vw_Project_Merchant_Growth` (1 row per merchant, 17 columns) and `vw_Project_Growth_Sales` (1 row per sales opportunity, 14 columns). Built on the cleaned data from [Project 1](../Project1_Payments_Audit_EDA/04_Project_Documentation.md) |
| **Output** | 5-page report (Growth Overview · Acquisition & Activation · Merchant Value & TPV · Revenue & Profitability · Sales Pipeline & Growth) · 49 DAX measures in 4 measure tables · 2 date tables |
| **Period** | Transactions 2023‑01‑01 → 2026‑09‑30; merchants onboarded 2021‑06 → 2026‑08 |
| **Currency** | EGP |

> **Source tags:** **[W]** = figure shown in the report (each one reproduced from the raw data). **[S]** = supplementary figure computed while documenting, because the report's tables are lifetime snapshots and cannot show growth over time.

---

## 1. Business Problem

A company can have a large merchant base and still miss growth: some merchants do not use the full service, some industries grow faster than others, and some sales opportunities never become contracts. The company needs to find the **most viable sources of growth** rather than relying only on adding more merchants.

## 2. Objective

Identify the opportunities that can raise TPV and revenue and improve the value of the merchant base — by acquiring new merchants, increasing activity of existing ones, improving activation, or targeting the industries with the best return. The target is **sustainable growth that respects profitability and risk**, not TPV for its own sake.

## 3. Business Questions and Answers

### 3.1 Merchant-base growth

| Question | Answer | Source |
|---|---|---|
| How do acquired and activated merchants change over time? | Onboardings per year: 2021 168 · 2022 **282** · 2023 200 · 2024 250 · 2025 200 · 2026 (to mid-Aug) 100. The monthly pace has slowed: **13.7 per month (Jan–Jul 2026) vs 16.7 in 2025 and 20.8 in 2024**. Activations follow onboardings closely (96%). | [S] |
| Which channels deliver the best acquisition results? | **Direct Sales** — 97% activation, 13 days, **84%** of its merchants still Active, EGP 23K revenue per active merchant. **Inbound** — 95%, 14 days, 74% Active, **highest revenue per active merchant (25K)**. **Digital Marketing** — most merchants (344) but 69% Active and the **lowest revenue per active merchant (17K)**. **Partner** — 94%, 69% Active, 21K. TPV: Direct 346M · Inbound 330M · Digital Marketing 236M · Partner 207M. | [W] |
| Which industries attract the most new merchants? | Onboarded merchants: Retail 312 · Food & Beverage 245 · Services 212 · E‑Commerce 194 · Hospitality 139 · Healthcare 98. | [W] (see note in Section 8) |
| Is there a gap between registration and activation? | Small. 1,152 of 1,200 activated (**96%**), **48 never activated**. Median time to activate is **10 days** (mean 13.4); channels differ by less than one day. | [W] + [S] |

### 3.2 Payment growth

| Question | Answer | Source |
|---|---|---|
| Which merchants drive TPV growth? | Growth is spread out: the top 10 contributors add 20.8% of the net increase (all Enterprise), and the top 10% of merchants add 72.6%. Overall concentration is moderate (top 10 = 12.7% of lifetime TPV). | [W] + [S] |
| Which industries grow fastest? | TPV, Jan–Sep 2026 vs Jan–Sep 2025: **E‑Commerce +56.1%** · Retail +47.5% · Healthcare +42.7% · Services +40.6% · Hospitality +37.9% · Food & Beverage +29.7%. By segment: Enterprise +50.4% · SMB +39.2% · Micro +34.8%. | [S] |
| Does growth come from new merchants or from existing ones? | **Mostly existing ones.** Jan–Sep 2026 vs 2025: TPV +EGP 120.2M = continuing merchants **+86.3M (72%)** + new merchants **+39.6M (33%)** − lost merchants −5.8M. Same-merchant growth is +32.2% (median merchant +26.1%). In 2025 vs 2024: continuing +77.0M (65%), new +45.3M (38%), lost −4.1M. | [S] |
| How fast is overall TPV growing? | Approved TPV: 2023 113.1M → 2024 225.5M → 2025 386.9M → 2026 (Jan–Sep) 394.1M. Like-for-like Jan–Sep growth is **decelerating: +103% (2024) → +76% (2025) → +44% (2026)**. | [S] |
| Which merchants lost TPV while still using the service? | 59 of 827 continuing merchants fell more than 20%, but most are already fading toward churn (Project 4). Only **12 are still transacting recently** (last transaction since 1 August) — EGP 0.28M of lost TPV, 11 of them Micro. | [S] |

![Growth sources](images/supp_01_growth_sources.png)

### 3.3 Revenue opportunities

| Question | Answer | Source |
|---|---|---|
| Which industries combine growth and healthy margin? | **Retail** (+47.5%, margin 33.2%), **Services** (+40.6%, 32.3%) and **Healthcare** (+42.7%, 30.2%). **E‑Commerce** grows fastest but has the lowest margin (24.5%). | [S] |
| Are there opportunities to expand services at existing merchants? | **260 Expansion Candidates** — active merchants with TPV at or above their segment median but revenue per TPV below their segment average (Micro 128 · SMB 113 · Enterprise 19; EGP 472M of TPV, 45% of active TPV). Bringing them to the segment-average revenue per TPV would add ≈ **EGP 0.86M** over the 45 months (≈ 4% of total revenue, ≈ 0.23M a year): a ceiling, not a forecast. | [W] + [S] |
| What is the value of open sales opportunities? | **17 open opportunities: EGP 16.7M expected TPV, 3.2M weighted**; the risk gap is 13.5M. **One deal is 47%** of the open pipeline (PROSP‑0295, Healthcare Enterprise, 7.87M, Proposal Sent, expected close 2026‑12‑31). | [W] |
| What share of opportunities converts? | **Win rate 25.8%** (73 of 283 closed). By segment: Micro **33.6%** · SMB 18.3% · Enterprise 17.9%. By industry: Retail 34.4% · Healthcare 32.0% · Services 26.9% · Hospitality 22.6% · Food & Beverage 21.4% · E‑commerce 16.3%. By owner: Karim Nabil 37.1% · Dina Mahmoud 27.9% · Youssef Ahmed 24.0% · Tarek Ziad 15.6%. | [W] + [S] |
| How far is Weighted TPV from actual TPV after activation? | **Cannot be measured deal-by-deal** — `Sales` has no merchant key. At segment level, expected TPV per won deal (Enterprise 3.6M · SMB 0.95M · Micro 0.18M) is close to the average lifetime TPV of merchants activated since 2023 (4.4M · 0.85M · 0.18M); Enterprise rests on 5 deals. Won deals (73) are only ~10% of the 729 merchants activated since 2023, so the pipeline covers a small part of acquisition. | [S] — indicative |

## 4. KPIs

| KPI | Definition | Value | Source |
|---|---|---|---|
| **New / Onboarded Merchants** | Merchants by onboarding date | 1,200 (lifetime) | [W] |
| **Merchant Activation Rate** | Activated ÷ onboarded | **96%** (1,152 of 1,200) | [W] |
| **Never Activated** | Onboarded without an activation date | 48 | [W] |
| **Avg Days to Activate** | Mean (`Activation_Date − Onboarding_Date`) | 13 | [W] |
| **Active Merchants** | `Merchant_Status = Active` | 890 (74%) | [W] |
| **Merchant Acquisition by Channel** | Onboarded, activation rate, days, active rate, revenue per active merchant | Section 3.1 | [W] |
| **Average TPV per Active Merchant** | Lifetime TPV of Active merchants ÷ 890 | EGP 1.175M (shown as "1M") | [W] |
| **Median TPV per Active** | | EGP 413K | [W] |
| **Total TPV / Active TPV** | | EGP 1,119M / 1,046M | [W] |
| **TPV at Risk** | Lifetime TPV of *Churned + Suspended* merchants | EGP 74M (73.5M) | [W] |
| **Revenue per TPV** | **Total** revenue ÷ TPV (not the 1.61% take rate, which is transaction revenue only) | 1.9% | [W] |
| **Expansion Candidates** | See 3.3 | 260 | [W] |
| **Sales Pipeline TPV** | Open pipeline expected / weighted | EGP 17M / 3M | [W] |
| **Win Rate** | Won ÷ closed | 26% | [W] |
| **TPV Growth Rate** | Like-for-like TPV change | +43.8% (Jan–Sep 2026 vs 2025) | [S] — not in report |
| **Revenue Growth Rate** | — | **Not computable** — `Revenue` is a lifetime summary per merchant | limitation |

## 5. Data

| Table | Grain | Rows | Notes |
|---|---|---:|---|
| `Merchant_Growth` (`vw_Project_Merchant_Growth`) | merchant | 1,200 | `Merchant_ID`, `Merchant_Type`, `Merchant_Status`, `Industry`, `Segment`, `City`, `Acquisition_Channel`, `Onboarding_Date`, `Activation_Date`, `Days_To_Activate`, `Is_Activated`, `TPV`, `Approved_TPV`, `Total_Revenue`, `Gross_Profit`, `Gross_Margin`, `Transaction_Count` |
| `Growth_Sales` (`vw_Project_Growth_Sales`) | sales opportunity | 300 | `Prospect_ID`, `Prospect_Name`, `Created_Date`, `Close_Date`, `City`, `Industry`, `Segment`, `Stage`, `Stage_Order`, `Probability`, `Expected_TPV`, `Weighted_TPV`, `Sales_Cycle_Days`, `Sales_Owner` |
| `Date_Merchant`, `Date_Sales` | day | — | `Date`, `Month`, `Month No`, `Quarter`, `Year` |

> **SQL definitions:** *(paste both view definitions here.)* Data files are not uploaded to GitHub.

**`Sales` and `Merchants` are not linked.** The brief notes that converting an opportunity into an active merchant needs a trusted shared identifier; the data has none (`Prospect_ID` and `Merchant_ID` are unrelated), so the pipeline is analysed on its own, and `Expected_TPV` / `Weighted_TPV` are treated as commercial forecasts, never as realised volume.

## 6. Methodology

```mermaid
flowchart LR
    A[PaymentsDB<br/>2 SQL views] --> B[Power Query<br/>de-duplicate + trim + capitalise]
    B --> C[Data model<br/>2 facts + 2 date tables<br/>+ 4 measure tables]
    C --> D[DAX<br/>49 measures]
    D --> E[5-page<br/>Power BI report]
```

1. **SQL Server:** one view per subject — merchants (with TPV, revenue, activation) and sales opportunities.
2. **Power Query:** `Growth_Sales`: `Source → Removed Duplicates → Trimmed Text → Capitalized Each Word` (`Prospect_Name`, `City`, `Industry`); `Merchant_Growth` has its own preparation steps (not shown in the screenshot).

![Power Query](images/power_query.png)

3. **Data model:** `Merchant_Growth` ↔ `Date_Merchant` and `Growth_Sales` ↔ `Date_Sales` (many-to-one); the two fact tables are deliberately not connected. The measure *Activations by Activation Date* implies a second, role-playing relationship on `Activation_Date`.

![Data model](images/data_model.png)

4. **DAX (49 measures in four tables):**

| Table | Measures |
|---|---|
| Merchant_Acquisition_Measures (17) | Activated Merchants · Activation Rate · Activations by Activation Date · Active Merchant Rate · Active Merchants · Active Merchants All Time · Active Merchants Share · Avg Days to Activate · Inactive Merchants · Median Days to Activate · Merchant Acquisition Growth % · Never Activated · New Merchants · New Merchants PM · Onboarded Merchants · Total Merchants · Total Merchants All Time |
| Merchant_Value_&_TPV_Measures (10) | Active TPV · Average TPV per Active Merchant · Average Transaction Value · Median TPV per Active · Top 10 TPV Share % · Total TPV · Total Transactions · TPV at Risk · TPV at Risk % · TPV Contribution % |
| Revenue_&_Profitability_Measures (8) | Average Revenue per Active Merchant · Expansion Candidates · Gross Margin % · Gross Profit · Revenue per TPV · Segment Median TPV · Segment Rev per TPV · Total Revenue |
| Sales_Pipeline_Measures (14) | Average Sales Cycle · Closed Avg Sales Cycle · Expected TPV · Largest Open Deal Share · Lost Opportunities · Open Opportunities · Open Pipeline Expected TPV · Open Pipeline Weighted TPV · Pipeline Risk Gap · Total Opportunities · Weighted TPV · Win Rate · Won Average Sales Cycle · Won Opportunities |

![Measures](images/measures.png)

5. **Report:** five pages that move from *where growth comes from* to *where the next growth is*.

## 7. Report Pages

### Page 1 — Growth Overview
![Overview](images/page1_growth_overview.png)
KPI cards (gross margin 30% · revenue 21M · TPV · active merchants 890 · activation 96% · open pipeline weighted 3M), onboarded vs activated merchants by month, weighted open TPV by stage (Proposal Sent EGP 2.2M of 3.2M), TPV and revenue by segment, and volume versus margin by industry (Retail top-right, E‑Commerce lowest margin).

### Page 2 — Acquisition & Activation
![Acquisition](images/page2_acquisition_activation.png)
Channel scorecard (onboarded, activation rate, days to activate, active rate, revenue per active merchant), active merchants by industry, monthly onboardings vs activations, merchant status.

### Page 3 — Merchant Value & TPV
![Value](images/page3_merchant_value_tpv.png)
TPV by industry (Retail 25% · Services 19% · E‑Commerce 18%), by acquisition channel, top-10 merchants (EGP 11M–19M each, 13% of TPV), and TPV held by segment and status (EGP 74M sits with Churned and Suspended merchants).

### Page 4 — Revenue & Profitability
![Revenue](images/page4_revenue_profitability.png)
Revenue and gross profit by industry (Retail 5.7M / 1.9M … Food & Beverage 2.1M / 0.7M), segment comparison (Enterprise: 523M TPV, 7M revenue, EGP 83K per active merchant; Micro: 127M, 4M, 7K), and the **Expansion Candidates** list (260).

### Page 5 — Sales Pipeline & Future Growth
![Pipeline](images/page5_sales_pipeline_growth.png)
Win rate 26% · 17 open opportunities · expected 17M · largest deal 47% · risk gap 14M · weighted 3M · closed sales cycle 64 days; wins by representative, expected TPV by industry, conversion by industry and segment.

## 8. How to Read the Report

- **Time charts are calendar months pooled across years.** *Onboarded vs Activations* by month (Jan–Dec) shows seasonality, not growth over time; the year-by-year picture is in Section 3.1.
- **"Acquisition by Industry" (page 2) shows Active merchants** (226 / 180 / 162 / 144 / 102 / 76 = 890), not onboarded merchants (312 / 245 / 212 / 194 / 139 / 98).
- **"Which segments lose the most merchants to churn?" (page 2) shows the number of merchants in each segment** (632 / 469 / 99). Churned-status merchants are Micro 152 · SMB 53 · Enterprise 6 (churn rate 24% · 11% · 6%).
- **"Expected TPV by Industry" (page 5) covers all 300 opportunities** (EGP 263M, mostly lost deals); the open pipeline is EGP 16.7M.
- **"TPV at Risk" is the TPV of merchants already Churned or Suspended** (73.5M), not a forward-looking risk.
- **Time-based growth is not in the report:** the model holds lifetime TPV and revenue per merchant, so TPV and revenue growth rates come from the transaction data (Section 3.2).

## 9. Key Findings

1. **Growth is decelerating** (+103% → +76% → +44% like-for-like) and **the merchant pipeline is slowing** (13.7 onboardings a month in 2026 vs 20.8 in 2024).
2. **Existing merchants, not new ones, generate most of the increase**: 72% of the 2026 gain comes from merchants that were already transacting (same-merchant growth +32%). Retention (Project 4) and deepening usage matter more than adding merchants.
3. **Activation is not the bottleneck**: 96% activate, with a median of 10 days. The weak point is what happens afterwards.
4. **Channel quality differs more than channel volume**: Direct Sales keeps 84% of merchants Active; Digital Marketing brings the most merchants but only 69% stay Active, with the lowest revenue each.
5. **E‑Commerce is the fastest-growing industry (+56%) with the lowest margin (24.5%)**; Retail, Services and Healthcare grow 41–48% at 30–33% margins.
6. **The service-expansion prize is real but modest**: 260 candidates hold 45% of active TPV; lifting their revenue per TPV to the segment average adds at most ~EGP 0.86M over 45 months (4% of revenue).
7. **The pipeline is thin and concentrated**: EGP 16.7M expected (3.2M weighted), with **one deal = 47%**. Micro converts best (33.6%) but is the smallest in value; Enterprise converts at 17.9% on only 28 closed deals.
8. **Sales performance varies widely by owner** (15.6% to 37.1% win rate) — more than by city (22%–30%).

## 10. Growth Priorities *(hypotheses to validate)*

| # | Opportunity | Evidence | Next step |
|---|---|---|---|
| 1 | **Deepen existing merchants** — pricing or service bundles for the 260 candidates, starting with Enterprise | 45% of active TPV; ceiling ≈ EGP 0.86M revenue | Test with a pilot group; check contracts before repricing |
| 2 | **Protect the base** — act on retention signals from Project 4 | 72% of growth comes from continuing merchants | Link win-back and early-warning lists |
| 3 | **Re-balance acquisition towards quality channels** | Direct Sales 84% Active vs Digital Marketing 69% | Compare acquisition cost against revenue per active merchant |
| 4 | **Grow where margin and growth coexist** — Retail, Services, Healthcare; manage E‑Commerce for margin | Growth 41–48% at 30–33% margin vs E‑Commerce 24.5% | Review E‑Commerce pricing and decline losses (Project 3) |
| 5 | **De-risk the pipeline** — add deals, move PROSP‑0295, refresh stale close dates | One deal = 47%; 10 of 17 open deals had an expected close date on or before 2026‑09‑30 | Coach the 15.6% win-rate owner with the 37.1% owner's approach |

## 11. Limitations

1. `Revenue` is lifetime per merchant → no revenue growth rate and no margin trend.
2. `Sales` is not linked to `Merchants` → no pipeline-to-merchant conversion and no deal-level "weighted vs actual".
3. Expected and weighted TPV are forecasts; their time horizon is not defined.
4. Small samples in conversion cells (7 of 18 industry × segment cells have fewer than 10 closed deals).
5. Growth figures use approved purchase TPV from `Transaction`; Jan–Sep windows are used to compare like with like.
6. Synthetic data.

## 12. Skills Demonstrated
Growth-source decomposition (new vs existing vs lost) · Cohort and channel-quality analysis · Role-playing date tables · Segment-median and expansion-candidate logic in DAX · Pipeline risk (concentration, weighted vs expected) · Knowing what the data cannot show.
