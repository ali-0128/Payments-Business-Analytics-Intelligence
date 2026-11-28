# Transaction Decline Analysis & Revenue Recovery
### Project 3 of 6 — Excel workbook: "Payments Decline & Merchant Risk Analytics" (Fintech / Payments — Egypt)

> **In one sentence:** not every declined payment is a mistake to fix — some declines protect the company and the merchant from fraud. This project measures how big the decline problem is, diagnoses why payments fail, finds where the problem concentrates (channels, payment methods, merchants, hours), and separates the declines that operations can address from the ones that are customer-side or risk controls.

| | |
|---|---|
| **Tool** | Excel — named ranges, `COUNTIFS` / `SUMIFS` / `INDEX-MATCH` formulas, charts (no PivotTables) |
| **Data** | 3 SQL Server views from `PaymentsDB`: `vw_Project_Declined_Transactions`, `vw_Project_Decline_Summary`, `vw_Merchants`. Built on the cleaned data from [Project 1](../Project1_Payments_Audit_EDA/04_Project_Documentation.md) |
| **Output** | 7-sheet workbook (74,968 declined transactions · 1,200 merchants) · 1-page dashboard (5 KPIs + 5 charts) |
| **Period** | 2023‑01‑01 → 2026‑09‑30 |
| **Currency** | EGP |

> **Source tags used below:** **[W]** = figure taken from the workbook; **[S]** = supplementary figure computed from the raw data while documenting (it adds the denominators the workbook does not contain). Every [W] figure was reproduced from the raw data and matched exactly.

---

## 1. Business Problem

Every declined transaction is a payment attempt that did not complete. Repeated declines can mean a poor payment experience, lost sales for the merchant, and a loss of the merchant's trust in the payment service.

But **not every decline is an error to prevent** — some are necessary to protect the company and the merchant from fraud and risk. The goal is therefore **not to minimise declines at any cost**, but to reduce the *addressable* declines while keeping risk and security controls in place.

Two wording rules govern the whole project:
- The value of declined transactions is **not** called "lost revenue" (declined value is payment volume, not income).
- Not all declines are treated as recoverable.

## 2. Objective

An integrated study of transaction declines — not just a dashboard of counts:
1. Size the problem (rate, value, timing, channels, payment methods).
2. Diagnose the causes (reasons, reasons by channel and method, merchants, timing).
3. Identify and prioritise improvement opportunities, with stated assumptions.
4. Define how success of any corrective action will be measured.

## 3. Business Questions and Answers

### 3.1 Size of the problem

| Question | Answer | Source |
|---|---|---|
| What is the decline rate? | **7.65%** of purchases over the period (74,968 of 980,046). Falling every year: **8.88% (2023) → 8.16% → 7.37% → 6.89% (2026 YTD)**. | [S] |
| What is the value of declined transactions? | **EGP 115,160,714** (avg ticket **EGP 1,536**). Declined tickets are 24% larger than approved ones (EGP 1,237), so the *value* decline rate (9.33%) is higher than the *count* rate (7.65%). | [W] + [S] |
| Does declining rise at specific times? | Declines **count** rises from 915 (Jan 2023) to 2,232 (Sep 2026), but only because volume tripled (×3.0 vs ×2.4 for declines) — the **rate** fell from 8.6% to 6.9%. By time of day, the night window (00:00–05:59) carries **11.1% of purchases but 16.6% of declines** (decline rate 11.5% vs 7.2% by day). | [W] + [S] |
| Which channels and payment methods are most affected? | **Channel:** E‑commerce 13.52% · Payment Link 10.80% · Mobile App 6.99% · POS 4.57%. E‑commerce produces 48.2% of declines from 27.3% of volume. **Method:** Mobile Wallet 8.66% · Mastercard 8.42% · Visa 8.04% · Meeza 5.38%. **Card type:** Prepaid 10.24% · Credit 8.03% · Debit 5.97%. | [S] (counts [W]) |


### 3.2 Diagnosing the causes

| Question | Answer | Source |
|---|---|---|
| What are the most common decline reasons? | Insufficient Funds **25,632 (34.2%)** · Suspected Fraud **20,660 (27.6%)** · Issuer Timeout 12,743 (17.0%) · Expired Card 11,649 (15.5%) · Incorrect PIN 4,284 (5.7%). By value: 36.5% · 28.4% · 15.6% · 15.0% · 4.5%. | [W] |
| Do reasons differ by channel? | **Yes.** Suspected fraud is **34%** of E‑commerce and Payment Link declines but **17%** of POS declines. Insufficient funds is highest on Mobile App (41%). Incorrect PIN exists **only on POS** (17.5% of POS declines). Mobile Wallet has **zero** Expired Card and Incorrect PIN declines (logical: wallets have neither). | [W] |
| Do decline rates differ between merchants? | **Yes — and the counts hide it.** Merchant *rates* range widely: for the 486 merchants with ≥500 purchases the median is 6.2% and the 75th percentile 9.0%; **37 merchants exceed 15%** (31 are Online, 12 are High-risk tier) and account for **20.3% of all declines**. The top merchant by declines (MERCH‑00535, Enterprise) has a **38.4%** rate. | [S] |
| Does risk tier explain declines? | Yes: High-risk tier **16.04%** vs Medium 8.74% vs Low 6.64%. Suspended merchants 11.69%, Churned 8.52%, Active 7.45%. | [S] |
| Is declining concentrated in a few merchants? | The top 20% of merchants (by declines) hold **72.9%** of declines, but also **63.1%** of purchase volume — so most of the concentration is volume, with a ~10-point over-representation. Top 1% (12 merchants) = 17.1% of declines; top 10 = 15.5%. | [W] + [S] |
| Does night-time declining reflect fraud rules? | **Yes.** Fraud share of declines is 48.6% at night vs 23.4% by day. Measured against purchases, **non-fraud declines are flat (5.9% night vs 5.5% day) while fraud declines triple (5.6% vs 1.7%)** — the night effect is entirely fraud-rule driven. | [W] + [S] |
| Do some POS terminal models cause technical declines? | **Cannot be tested at transaction level**: `Transaction` has no `Terminal_ID`. At terminal level (Project 2), incidents and uptime show **no relationship** with terminal TPV (correlation 0.02 and 0.04). | Limitation |


> The hard edge at 06:00 (fraud-decline rate drops from 4.7% to 1.7% in one hour) is unusual for real fraud behaviour and looks like a rule window or a data-generation boundary. Treat it as such.

### 3.3 Improvement opportunities

| Question | Answer | Source |
|---|---|---|
| Which declines can be addressed operationally? | Using the analyst grouping (Section 5.3): **Technical/retryable (Issuer Timeout) 12,743 · Card hygiene (Expired Card) 11,649 · Customer input (Incorrect PIN) 4,284** = **28,676 declines (38.3%), EGP 40.4M (35.1% of declined value)**. *Customer funds* (34.2%) is customer-side, and *Risk rule* (27.6%) is a control to calibrate, not to remove. | [W] + [S] |
| Can payment experience be improved through technical or procedural fixes? | Candidates: retry/fallback for Issuer Timeout (E‑commerce 5,387 · POS 4,442); expired-card prompts (E‑commerce holds 58.9% of Expired Card declines); PIN-retry guidance on POS. | [W] |
| How large is the opportunity? | See the scenario table in Section 9.5. Even recovering 25% of the addressable declines is worth ≈ EGP 10.1M of TPV and **≈ EGP 0.16M of revenue** over 45 months (at the 1.61% weighted take rate) — less than 1% of total revenue. The value of fixing declines is mainly merchant experience and retention, not direct revenue. | [S] |
| How is success measured? | See Section 10.2. | — |

## 4. KPIs

| KPI | Definition | Value | Source |
|---|---|---|---|
| **Declined Transactions** | Count of declined purchases | **74,968** | [W] (dashboard) |
| **Declined Transaction Amount** | Sum of declined purchase amounts | **EGP 115,160,714** | [W] (dashboard) |
| **Average Ticket (declined)** | Declined amount ÷ declined count | **EGP 1,536** | [W] (dashboard) |
| **Merchants Affected** | Merchants with ≥1 decline | **1,129** of 1,200 (71 have none) | [W] (dashboard) |
| **Top 20% Merchants Share** | Share of *declines (count)* from the 240 merchants with most declines | **72.9%** | [W] (dashboard) |
| **Decline Rate** | Declined ÷ (Approved + Declined), purchases only — *the metric rule from Project 1* | **7.65%** (6.89% in 2026) | [S] — not in workbook |
| **Decline Rate by Reason / Channel** | Declines of the segment ÷ purchases of the same segment | See Section 9.1 | [S] |
| **Fraud-decline share** | Suspected-fraud declines ÷ all declines | **27.6%** | [W] |
| **Potentially Recoverable TPV** | Declined value of *addressable* families × an explicit recovery assumption | Scenarios in Section 9.5 | [S] — not in workbook |

## 5. Data

### 5.1 Source views and workbook sheets

| Source view | Workbook sheet | Rows | Content |
|---|---|---:|---|
| `vw_Project_Declined_Transactions` | `Data_Declines` | 74,968 | One row per declined purchase |
| `vw_Merchants` | `Dim_Merchants` | 1,200 | One row per merchant + decline metrics |
| `vw_Project_Decline_Summary` | `Decline_Summary` | — | Monthly summary used as a reconciliation target |
| — (formulas) | `Reasons` · `Trend` · `Merchant_Risk` | 96 · 51 · 85 | Analysis sheets |
| — | `Dashboard` | — | 5 KPI cards + 5 charts |



### 5.2 `Data_Declines` schema

| Column | Meaning |
|---|---|
| `TXN_ID`, `Merchant_ID` | Keys (`Merchant_ID` → `Dim_Merchants`, many : 1) |
| `Date`, `Time`, `Hour`, `Month` | Timing (`Month` = first day of month) |
| `Channel`, `Payment_Method`, `Card_Type` | Where / how (`Card_Type = Unknown` for 239 declines — Project 1 rule) |
| `Amount`, `Decline_Reason` | Value and reason |
| `Decline_Family` | **Analyst grouping** of the reason (5.3) |
| `Night_Flag` | 1 if hour is 00–05 |
| `Txn_Seq` | Numeric part of `TXN_ID` (the IDs are chronological, so the monthly maximum sequence difference gives monthly total volume — verified exact against actual monthly counts) |

### 5.3 Decline families (analyst grouping)

| Reason | Family | Nature |
|---|---|---|
| Insufficient Funds | Customer funds | Customer-side |
| Suspected Fraud | Risk rule | Control — calibrate, do not remove |
| Issuer Timeout | Technical / retryable | **Addressable** |
| Expired Card | Card hygiene | **Addressable** |
| Incorrect PIN | Customer input | **Addressable** (guidance / retry) |

### 5.4 Named ranges

`d_amt` · `d_card` · `d_ch` · `d_family` · `d_hour` · `d_merch` · `d_method` · `d_month` · `d_night` · `d_reason` · `d_seq` — each points to one column of `Data_Declines` (rows 2–74,969), so every analysis formula reads like `=COUNTIFS(d_reason, A5)`.

## 6. Methodology (Excel)

```mermaid
flowchart LR
    A[SQL views<br/>PaymentsDB] --> B[Data_Declines<br/>+ derived columns]
    A --> C[Dim_Merchants]
    B --> D[Named ranges d_*]
    D --> E[Analysis sheets<br/>Reasons · Trend · Merchant_Risk]
    C --> E
    E --> F[Dashboard<br/>5 KPIs + 5 charts]
    A --> G[Decline_Summary<br/>reconciliation]
```

1. **Load** the three views into Excel.
2. **Prepare** `Data_Declines`: remove duplicate transactions by ID, derive `Hour`, `Month`, `Decline_Family`, `Night_Flag`, `Txn_Seq`.
3. **Model** `Dim_Merchants`: per-merchant `Declines`, `Declined_Value`, `Fraud_Declines`, `Fraud_Share`, a tie-safe `Decline_Rank` (`RANK + COUNTIF`), and a `DQ_Flag` (*Never activated* = 48, *Activated before onboarding* = 10).
4. **Analyse** with named-range formulas: reasons × channel × method, hourly and night/day, families, card types, monthly trend, merchant concentration (Pareto 1/5/10/20/50%), and breakdowns by segment, sector, risk tier, acquisition channel, city, business model and merchant status.
5. **Control** the numbers: every breakdown ties back to **74,968** declines and **EGP 115,160,714.43**; the workbook contains **0 error cells**.
6. **Present** on one dashboard.

## 7. Dashboard

![Dashboard](Payments_Decline_&_Merchant_Risk_Analytics_dashboard.png)

| Element | Shows |
|---|---|
| 5 KPI cards | Declined txns · Declined value · Avg ticket · Merchants affected · Top 20% merchants share |
| Decline Trend | Monthly declines, **Jul 2024 → Sep 2026** (27 of the 45 months; count, not rate) |
| Reason by Channel | Clustered bars of the five reasons in each channel |
| Decline per Merchant Sector | E‑Commerce 20,242 · Retail 15,882 · F&B 12,887 · Services 12,578 · Hospitality 8,034 · Healthcare 5,345 |
| Decline per Merchant Segment | SMB 33,790 · Enterprise 29,133 · Micro 12,045 |
| Decline by Reason | The five reasons, descending |

**How to read it:** all charts are **counts**, so they follow volume. Use the rate tables in Section 9 to compare channels, sectors or segments fairly.

## 8. Key Findings

1. **The decline rate is 7.65% and falling** (8.88% → 6.89%), and it improves **in every channel** (E‑commerce 15.7% → 12.0%, Payment Link 13.1% → 9.8%, Mobile App 8.1% → 6.1%, POS 5.4% → 4.1%), so the improvement is not a mix effect. The rising monthly *count* is a volume effect.
2. **E‑commerce is the problem channel:** 13.5% decline rate, **3.0× POS**, and nearly half of all declines. Online merchants (11.8%) and the E‑Commerce sector (11.4%) show the same pattern.
3. **Declines are costlier than they look in count:** declined tickets are 24% larger than approved ones, and the value decline rate is 9.3%.
4. **Fraud rules, not customers, drive night declines:** non-fraud declines are flat around the clock; fraud declines triple at night.
5. **High-risk tier merchants decline 2.4× more** than Low (16.0% vs 6.6%), and suspended merchants decline 1.6× more than active ones (11.7% vs 7.5%) — a link to Project 4 (churn).
6. **Merchant concentration is mostly volume**; the real outliers are the 37 high-rate merchants (≥500 purchases, >15% rate) — about 9,800 declines above what the overall rate would predict.
7. **38% of declines are addressable** (timeouts, expired cards, PIN), worth EGP 40.4M of declined TPV — but the revenue attached to recovering them is small.

## 9. Supplementary Analysis (denominators added in documentation — [S])

*Computed from the raw data (duplicates removed by `Transaction ID`, `Unknown` card type kept). Population: 980,046 purchases.*

### 9.1 Decline rate by dimension

| Dimension | Value | Purchases | Declines | **Decline rate** | Share of declines | Share of volume |
|---|---|---:|---:|---:|---:|---:|
| Channel | E‑commerce | 267,160 | 36,108 | **13.52%** | 48.2% | 27.3% |
| | Payment Link | 53,050 | 5,732 | **10.80%** | 7.6% | 5.4% |
| | Mobile App | 123,011 | 8,599 | **6.99%** | 11.5% | 12.6% |
| | POS | 536,825 | 24,529 | **4.57%** | 32.7% | 54.8% |
| Payment method | Mobile Wallet | 160,065 | 13,863 | **8.66%** | 18.5% | 16.3% |
| | Mastercard | 251,677 | 21,184 | **8.42%** | 28.3% | 25.7% |
| | Visa | 351,373 | 28,256 | **8.04%** | 37.7% | 35.9% |
| | Meeza | 216,931 | 11,665 | **5.38%** | 15.6% | 22.1% |
| Card type | Prepaid | 282,267 | 28,900 | **10.24%** | 38.5% | 28.8% |
| | Credit | 210,442 | 16,899 | **8.03%** | 22.5% | 21.5% |
| | Debit | 484,395 | 28,930 | **5.97%** | 38.6% | 49.4% |
| Business model | Online | 338,454 | 39,836 | **11.77%** | 53.1% | 34.5% |
| | Omnichannel | 218,759 | 16,029 | **7.33%** | 21.4% | 22.3% |
| | POS | 422,833 | 19,103 | **4.52%** | 25.5% | 43.1% |
| Sector | E‑Commerce | 176,998 | 20,242 | **11.44%** | 27.0% | 18.1% |
| | Healthcare | 65,532 | 5,345 | **8.16%** | 7.1% | 6.7% |
| | Retail | 208,500 | 15,882 | **7.62%** | 21.2% | 21.3% |
| | Hospitality | 112,690 | 8,034 | **7.13%** | 10.7% | 11.5% |
| | Services | 189,642 | 12,578 | **6.63%** | 16.8% | 19.4% |
| | Food & Beverage | 226,684 | 12,887 | **5.69%** | 17.2% | 23.1% |
| Segment | Enterprise | 362,848 | 29,133 | **8.03%** | 38.9% | 37.0% |
| | SMB | 444,317 | 33,790 | **7.60%** | 45.1% | 45.3% |
| | Micro | 172,881 | 12,045 | **6.97%** | 16.1% | 17.6% |
| Risk tier | High | 70,464 | 11,303 | **16.04%** | 15.1% | 7.2% |
| | Medium | 154,385 | 13,486 | **8.74%** | 18.0% | 15.8% |
| | Low | 755,197 | 50,179 | **6.64%** | 66.9% | 77.1% |
| Merchant status | Suspended | 31,734 | 3,709 | **11.69%** | 4.9% | 3.2% |
| | Churned | 53,573 | 4,564 | **8.52%** | 6.1% | 5.5% |
| | Active | 894,739 | 66,695 | **7.45%** | 89.0% | 91.3% |
| Acquisition | Direct Sales | 295,821 | 24,842 | **8.40%** | 33.1% | 30.2% |
| | Digital Marketing | 224,757 | 16,847 | **7.50%** | 22.5% | 22.9% |
| | Inbound | 285,809 | 20,887 | **7.31%** | 27.9% | 29.2% |
| | Partner | 173,659 | 12,392 | **7.14%** | 16.5% | 17.7% |

> Segment *counts* make Enterprise look like the problem (38.9% of declines), but its *rate* (8.0%) is close to Micro's (7.0%): the count reflects volume.

### 9.2 Decline rate by channel and year

| Year | E‑commerce | Payment Link | Mobile App | POS |
|---|---:|---:|---:|---:|
| 2023 | 15.68% | 13.13% | 8.08% | 5.36% |
| 2024 | 14.70% | 11.69% | 7.73% | 4.84% |
| 2025 | 12.96% | 10.04% | 6.91% | 4.39% |
| 2026 (YTD) | 12.04% | 9.81% | 6.14% | 4.08% |

### 9.3 Night vs day (purchases)

| Window | Purchases | Decline rate | Fraud-decline rate | Non-fraud decline rate |
|---|---:|---:|---:|---:|
| Night 00:00–05:59 | 108,530 | **11.50%** | **5.59%** | 5.91% |
| Day 06:00–23:59 | 871,516 | 7.17% | 1.67% | 5.50% |

### 9.4 High-rate merchants

37 merchants with ≥500 purchases and a decline rate above 15%: 15,190 declines (20.3% of all); segments SMB 24 · Enterprise 9 · Micro 4; business model Online 31 · Omnichannel 5 · POS 1; risk tier Low 17 · High 12 · Medium 8. Largest outliers: MERCH‑00535 (Enterprise, 5,748 purchases, 38.4%), MERCH‑00368 (Micro, 38.4%), MERCH‑00148 (SMB, 35.1%).

### 9.5 Recovery scenarios (illustrative)

*Addressable declined value = Issuer Timeout + Expired Card + Incorrect PIN = **EGP 40.4M**. The recovery rates below are **assumptions to be tested, not estimates from the data**. Revenue = recovered TPV × weighted take rate (1.61%, Project 1).*

| Assumed recovery of addressable declines | Recovered TPV (45 months) | Revenue at 1.61% | Per year (÷3.75) | Share of total revenue (21.06M) |
|---:|---:|---:|---:|---:|
| 10% | EGP 4.04M | EGP 65K | EGP 17K | 0.31% |
| 25% | EGP 10.10M | EGP 163K | EGP 43K | 0.77% |
| 50% | EGP 20.21M | EGP 325K | EGP 87K | 1.54% |

## 10. Recommendations and Measurement

### 10.1 Priorities *(hypotheses to validate — each rests on the data limits in Section 11)*

| # | Action | Evidence | Why |
|---|---|---|---|
| 1 | **Review fraud-rule calibration on E‑commerce and Payment Link, especially overnight** | Fraud = 34% of declines on both channels; fraud-decline rate 5.6% at night vs 1.7% by day | Largest controllable lever *if* a meaningful share are false positives — which needs confirmed-fraud outcomes the data does not hold |
| 2 | **Retry / fallback handling for Issuer Timeout** | 12,743 declines, EGP 18.0M; E‑commerce 5,387, POS 4,442 | Technical and retryable by nature |
| 3 | **Expired-card prompts and card-updater style flows** | 11,649 declines, EGP 17.2M; 58.9% on E‑commerce | Preventable at checkout |
| 4 | **Merchant-level review of the 37 high-rate merchants** (start with MERCH‑00535) | 20.3% of declines; ~9,800 excess declines | Targets integration or risk issues at specific merchants |
| 5 | **PIN-entry guidance and retry limits on POS** | 4,284 declines (17.5% of POS declines) | Customer-input family |
| 6 | **Prepaid-card insufficient-funds messaging** | Prepaid 10.2% rate; 41.9% of its declines are insufficient funds | Reduces avoidable attempts |

### 10.2 Measuring success

| Metric | Definition | Baseline (period) |
|---|---|---|
| Decline rate | Declines ÷ purchases | 7.65% lifetime · **6.89% (2026 YTD)** |
| Decline rate by channel | Same, per channel | E‑commerce 12.04% · Payment Link 9.81% · Mobile 6.14% · POS 4.08% (2026) |
| **Controllable decline rate** | (Timeout + Expired + PIN) ÷ purchases | 2.93% lifetime |
| Fraud-decline rate | Suspected-fraud declines ÷ purchases | 2.11% lifetime · night 5.59% |
| High-rate merchants | Count with ≥500 purchases and rate >15% | 37 |

**Design rules:** compare **rates, not counts**; compare like-for-like channels and months to avoid mix and seasonality effects; and use a pilot group against a control group wherever an action is rolled out.

## 11. Limitations

1. `Transaction` has no `Terminal_ID` → POS model effects cannot be tested at transaction level.
2. No confirmed-fraud or chargeback labels → the share of *false* fraud declines is unknown.
3. No customer or card identifier and no retry linkage → recovery by retry cannot be measured; the recovery rates in 9.5 are assumptions.
4. Declined amount is payment volume, not lost income.
5. The workbook counts declines; denominators come from the raw data (Section 9).
6. Synthetic data — e.g., the abrupt 06:00 change in the fraud-decline rate.


## 12. Skills Demonstrated
Problem framing (controllable vs. protective declines) · Formula-driven Excel modelling (named ranges, `COUNTIFS`/`SUMIFS`/`INDEX-MATCH`) · Reconciliation against a SQL summary · Concentration (Pareto) analysis · Distinguishing counts from rates · Scenario analysis with declared assumptions.