# Payments Business Analytics & Intelligence

# 01 — Data Quality & EDA Report
**Payments Dataset — Data Audit & Exploratory Data Analysis (Project 1 / 6)**

| | |
|---|---|
| **Phase** | Phase 1 — EDA & Data Audit |
| **Tool** | Python (pandas, matplotlib) |
| **Source** | 8 raw CSV files (Merchants, Onboarding, Pricing, Revenue, Sales, Terminal, Transaction, Budget) |
| **Period covered** | Transactions: 2023‑01‑01 → 2026‑09‑30 · Merchants: onboarding from 2021‑06‑04 → 2026‑08‑15 · Budget: 2023‑01 → 2026‑09 |
| **Report status** | Pre-cleaning (raw) |

> **Report principle:** every test that was run has its result recorded, whether or not it found a problem. If the data passed a test, the report says it passed. No issue was invented to make the report look bigger.

---

## 1. Executive Summary

The data is **in very good shape** — no table has nulls in its keys or incorrect financial figures. We found **3 real problems that need fixing**, plus a set of observations that must be documented so they don't turn into analysis errors later:

| # | Issue | Size | Severity | Decision |
|---|---|---|---|---|
| 1 | **Duplicate Transaction IDs** in the transactions table | 2,000 extra rows (0.2%) |  High | Remove duplicates |
| 2 | **Inconsistent industry/city names** (casing + spaces) in Merchants | 8 merchants |  Medium | Standardize names |
| 3 | **Activation Date earlier than Onboarding Date** | 10 merchants |  Medium | Correct using `Onboarding.End Date` |
| 4 | Missing Card Type | 3,006 rows (0.30%) |  Low | Fill with `Unknown` |
| 5 | Formatting (column names with spaces/%/hyphens, text dates, text Budget Month) | All tables |  Technical | Standardize |

**Most important figure in the report:** the duplicates in Transaction inflate Approved TPV by **EGP 2,167,646**. After removing them, `Revenue.TPV` matches the sum of approved transactions for **1,180 of 1,200 merchants** — before removal it matched only **581 merchants**.

**Tests that passed with no issues:** all Primary Keys · all Foreign Keys (no orphans) · all financial formulas in Revenue, Budget and Sales · Decline Reason logic · SLA · transaction dates.

---

## 2. Tables Overview

| Table | Rows | Cols | Grain (one row = ?) | Primary Key | Full Duplicates |
|---|---:|---:|---|---|---:|
| Merchants | 1,200 | 11 | One merchant | `Merchant ID` | 0 |
| Onboarding | 1,200 | 10 | One onboarding process per merchant | `Onboarding ID` | 0 |
| Pricing | 1,200 | 9 | One pricing plan per merchant | `Pricing ID` | 0 |
| Revenue | 1,200 | 9 | One financial summary per merchant | `Merchant ID` | 0 |
| Sales | 300 | 12 | One sales opportunity (prospect) | `Prospect ID` | 0 |
| Terminal | 1,327 | 11 | One POS terminal | `Terminal ID` | 0 |
| **Transaction** | **1,002,000** | 12 | One transaction | `Transaction ID` | **1,991**  |
| Budget | 225 | 7 | Department × month | (`Month`, `Department`) | 0 |

> Note: Transaction has **1,000,000 unique IDs** out of 1,002,000 rows. So the 2,000 extra rows are all duplicates of existing IDs (details in Issue #1).

---

## 3. Primary Keys & Referential Integrity

| Test | Result |
|---|---|
| Nulls in any Primary Key | Zero in all tables |
| Primary Key duplicates | Zero in 6 tables — Transaction (2,000) |
| Onboarding / Pricing / Revenue → Merchants | Clean 1:1 relationship (each merchant appears exactly once, no orphans) |
| Terminal → Merchants | No orphans · 749 merchants have terminals, 451 do not |
| Transaction → Merchants | No orphans · 1,151 merchants have transactions, **49** do not |
| Sales and Budget | No key links them to the other tables (standalone tables — a data design choice, not an error) |

**Explaining the 451 merchants without terminals:** 416 are Online (naturally no POS), and 35 are POS/Omnichannel merchants — all Churned or Suspended, never activated, and with no transactions. So **no active merchant is operating without a terminal**.

**Explaining the 49 merchants without transactions:** 48 were never activated (Onboarding still Pending/In Progress/Rejected), and the 49th is `MERCH-01200` (activated 2026‑09‑21, the last merchant in the data, which hasn't yet had time to transact).

---

## 4. Missing Values

| Table.Column | Missing | % | Explanation | Verdict |
|---|---:|---:|---|---|
| Merchants.`Activation Date` | 48 | 4.0% | Merchants whose onboarding didn't complete (31 Churned + 17 Suspended) | Legitimate blank — **not an error** |
| Onboarding.`End Date` | 48 | 4.0% | Same 48 merchants (Pending 18 / In Progress 17 / Rejected 13) | Legitimate blank |
| Transaction.`Decline Reason` | 926,864 | 92.5% | Blank exactly when Status ≠ Declined (verified: zero exceptions) | Legitimate blank |
| Transaction.`Card Type` | 3,006 | 0.30% | Randomly distributed across all channels and statuses | **Issue #4** |
| All other columns (90+ columns) | 0 | 0% | — |  |

> The difference between a "legitimate blank" and an "error blank" matters: we must not fill the 48 empty Activation Dates with any value, because the blank itself is information (the merchant was never activated).

---

## 5. Detailed Findings

### Issue #1 — Duplicate Transaction IDs 
- **1,002,000** rows against **1,000,000** unique IDs → **2,000 duplicated IDs**, each appearing exactly twice.
- **1,991** pairs are 100% identical across all columns (exact duplicates).
- **9** pairs differ only in that the first copy has a `Card Type` and the second is blank — i.e., the same transaction was recorded twice, once incompletely.
- The duplicate copies are **always adjacent** in the file (the second row immediately follows the first) and are spread across the entire period (2023‑01‑04 → 2026‑09‑30) — the pattern of a system-generated duplication, not scattered human error.
- **Impact:** 1,793 duplicated Approved transactions = **EGP 2,167,646** of excess TPV (0.19%).
- **Evidence that removal is correct:** `Revenue.TPV` matches the sum of approved transactions (±1 EGP) for **581** merchants before removal, and **1,180** after.

**Decision:** remove duplicates by `Transaction ID`, keeping the copy that has a `Card Type` in the 9 differing pairs.

### Issue #2 — Inconsistent Names in Merchants 
Only 8 merchants, but if left as-is they would split Pivot tables / Slicers:

| Column | Raw values | After standardization |
|---|---|---|
| Industry | `E-commerce` (191) + `e-commerce` + `E-commerce␠` + `␠E-commerce` + `FOOD & BEVERAGE␠` | **10 values → 6 values** (E-commerce = 194, Food & Beverage = 245) |
| City | `Cairo` (408) + `CAIRO` + `␠Cairo` + `cairo␠` + `Mansoura␠␠` | **12 values → 8 cities** (Cairo = 411, Mansoura = 100) |

> Trap: `Text.Proper` in Power Query will turn `E-commerce` into `E-Commerce` (it capitalizes the letter after the hyphen). That's why standardization must use an explicit mapping rather than Proper Case.

### Issue #3 — Activation Date Before Onboarding Date 
- **10 merchants** have an activation date **earlier** than their onboarding start date by 1–10 days (so `Days_To_Activate` is negative, down to −10).
- Example: `MERCH-00664` — Onboarding 2024‑01‑15 / Activation (Merchants) 2024‑01‑05 / End Date (Onboarding) 2024‑01‑21.
- In these 10 cases, `Merchants.Activation Date` **differs** from `Onboarding.End Date`. For the **other 1,142 merchants with a valid date, the two dates match 100%**.
- **Independent evidence:** the first transaction of each of these 10 merchants occurred **on or after** `Onboarding.End Date` — not a single one transacted before it. So `End Date` is the date consistent with the rest of the data.

**Decision:** replace `Activation Date` with `Onboarding.End Date` for the 10 merchants, keeping the original value in an audit column.

### Issue #4 — Missing Card Type 
3,006 rows (2,997 after removing duplicates = 0.30%). Spread across all channels (POS 1,665 · E-commerce 805 · Mobile App 366 · Payment Link 170) and all statuses — so it isn't tied to a specific transaction type.
**Decision:** fill with `Unknown` (there's no reliable way to infer the type, and guessing would introduce non-real data). Note that `Meeza` never appeared as Credit and `Mobile Wallet` is always Prepaid — but that isn't enough to guess every case.

### Issue #5 — Formatting 
- Column names with spaces and symbols: `Merchant ID` · `Uptime_%` · `Take Rate %` · `Risk_Level-RF` (the hyphen is invalid in SQL) · mixing `_` and spaces.
- All dates arrive as text (`2021-06-04`) and `Budget.Month` is text in `YYYY-MM` format.
- `Transaction Time` is text in `HH:MM:SS`.
**Decision:** standardize names to `Snake_Case` and set proper data types.

---

## 6. Observations, Not Errors (must be documented so they don't mislead the analysis)

| # | Observation | Why it matters |
|---|---|---|
| N1 | **Negative amounts are exactly the Refunds.** 19,993 negative rows, all with `Transaction Type = Refund` and `Status = Refunded` (no negative amount exists outside these). | Any unfiltered `SUM(Amount)` produces a Net figure, not TPV. **TPV = sum of Approved Purchases only.** |
| N2 | `Revenue.TPV` = sum of **Approved** transactions (after removing duplicates) — it excludes Refunds and Declined. | The TPV definition stays consistent across projects. |
| N3 | **Average Take Rate % ≠ actual Take Rate.** The simple average across merchants = **2.10%**, but actual revenue ÷ TPV = **1.61%**. | Large merchants (Enterprise) are priced lower → we must not average percentages. The correct approach: `SUM(revenue)/SUM(TPV)`. |
| N4 | **Inactive terminals (244):** `Failed_Transactions = 0` and `Monthly_TPV = 0` **for all of them**. | Zero here means "no activity", not "excellent performance". They must be excluded from any performance comparison. |
| N5 | `Terminal.Failed_Transactions` and `Monthly_TPV` **have no time period** (snapshot), and `Transaction` **has no `Terminal ID`**. | It's impossible to link declines to a specific terminal/model at transaction level — the most we can do is link at merchant level. (Important for the Decline Analysis project.) |
| N6 | **Status in Merchants is a current snapshot** with no stop date. | 19 Churned merchants made transactions after 2026‑07‑01, and Suspended ones up to 2026‑09‑15. The Churn project needs an **operational definition** (e.g., last transaction). |
| N7 | `Onboarding.Days In Process` tops out at a **45-day cap**: exactly 42 rows = 45 (while 44 → only 4 rows). | Looks like a cap from data generation — we leave it as is but note it. |
| N8 | `Sales.Close Date` means an **actual date** for closed deals and an **expected date** for open deals. 10 of the 17 open deals have an expected close date already past (≤ 2026‑09‑30). | Two meanings mixed in one column — Sales Cycle should be computed for closed deals only. |
| N9 | The first transaction date = 2023‑01‑01 while merchants start from 2021‑06. 450 merchants registered before 2023 **have no transaction history before 2023**. | The data is "cut off" on the left — any historical retention analysis must start from 2023. |
| N10 | `Currency` has a single value (EGP) and `Chargeback Fee EGP` a single value (250) across all rows. | Constant columns — no analytical value, but we keep them (they're in the schema). |
| N11 | `Pricing.Segment` is a duplicate copy of `Merchants.Segment` (100% identical). | Redundancy — better to rely on Merchants as the single source. |
| N12 | 29 duplicated `Prospect_Name` values in Sales, but with different IDs, cities and stages. | Not true duplicates (different prospects sharing a name) — treated as separate records. |
| N13 | **20 merchants** have `Revenue.TPV` lower than the sum of their approved transactions (total difference EGP 294,956 = 0.026% of TPV, all Active). | A very small difference whose cause isn't clear from the data. We record it and do not modify `Revenue`. |
| N14 | 4 merchants have negative Gross Profit (a loss), and `MERCH-01200` has Other Revenue = 4.93 with TPV = 0 → Gross Margin = 100%. | Real values, not errors, but dashboards must treat the 100% as an outlier case (e.g., when averaging margin). |

---

## 7. Relationship & Logic Tests — What Passed

| Test | Result |
|---|---|
| `Transaction Revenue = TPV × Take Rate` | 1,200/1,200 |
| `Total Revenue = Transaction + Other` | 1,200/1,200 |
| `Gross Profit = Total Revenue − Direct Cost` | 1,200/1,200 |
| `Gross Margin % = GP / Revenue` | 1,200/1,200 |
| `Revenue.Take Rate % = Pricing.MDR %` | 1,200/1,200 |
| `Pricing.Segment = Merchants.Segment` | 1,200/1,200 |
| `Pricing.Effective Date = Merchants.Onboarding_Date` | 1,200/1,200 |
| `Onboarding.Start Date = Merchants.Onboarding_Date` | 1,200/1,200 |
| `Days In Process = End Date − Start Date` | For all 1,152 rows that have an End Date |
| `SLA Status`: Met ≤ 14 days / Breached ≥ 15 days | 100% match |
| Merchant_Type ↔ Primary_Channel (POS→POS, Online→Online) | No conflicts (Omnichannel splits across both channels) |
| Decline Reason present ⇔ Status = Declined | Zero exceptions |
| `Incorrect PIN` appears on POS only |  |
| `Transaction Type = Refund` ⇔ `Status = Refunded` |  |
| Transactions before Onboarding / before Activation |  Zero |
| Terminal.City = Merchants.City (after standardization) |  Zero differences |
| Terminal.Installation Date before the merchant's Onboarding |  Zero |
| Terminal Uptime outside 0–100 |  Zero (range 91.75 → 100) |
| Sales: `Weighted TPV = Expected TPV × Probability` |  300/300 |
| Sales: Stage ↔ Probability (Qualification 10 / Proposal 20 / Negotiation 50 / Won 100 / Lost 0) | Consistent |
| Sales: Close Date before Created Date | Zero |
| Budget: `Variance = Actual − Budget` · `Variance % = Variance / Budget` · `Status` consistent | 225/225 |
| Budget: complete grid of 45 months × 5 departments | No missing month/department |
| Transaction: valid dates and times | Zero invalid · every day from 2023‑01‑01 to 2026‑09‑30 is present (no gaps) |
| Merchants: every Active merchant has a transaction in the last ~30 days | (oldest last transaction = 2026‑08‑29) |

---

## 8. EDA — Understanding the Business (after excluding duplicates)

### 8.1 Merchants (1,200)
| Dimension | Distribution |
|---|---|
| **Status** | Active 890 (74.2%) · Churned 211 (17.6%) · Suspended 99 (8.3%) |
| **Segment** | Micro 632 · SMB 469 · Enterprise 99 |
| **Merchant Type** | POS 572 · Online 416 · Omnichannel 212 |
| **Industry** | Retail 312 · Food & Beverage 245 · Services 212 · E-commerce 194 · Hospitality 139 · Healthcare 98 |
| **City** | Cairo 411 · Giza 204 · Alexandria 194 · Mansoura 100 · Tanta 83 · Assiut 81 · Hurghada 68 · Port Said 59 |
| **Risk Level** | Low 840 · Medium 240 · High 120 |
| **Acquisition** | Digital Marketing 344 · Direct Sales 313 · Inbound 310 · Partner 233 |

![Merchant status by segment](charts/03_merchant_status_by_segment.png)

**Preliminary observation (descriptive, not causal):** the Churned rate in Micro = 24.1% versus SMB 11.3% and Enterprise 6.1%. By acquisition channel: Digital Marketing 23.0% · Partner 21.0% · Inbound 17.4% · Direct Sales 9.3%. These differences deserve analysis in the Churn project.

### 8.2 Transactions (1,000,000 after removing duplicates)
| Metric | Value |
|---|---:|
| Approved / Declined / Refunded | 90.51% / 7.50% / 2.00% |
| **Approved TPV** (2023 → 2026‑09) | **EGP 1,119,599,840** |
| Declined Amount | EGP 115,160,714 |
| Refund value | −EGP 17,651,118 |
| **Decline Rate** (denominator: Purchases only = Approved + Declined) | **7.65%** |
| Median transaction value (Purchases) by Segment | Micro 567 · SMB 824 · Enterprise 1,109 |

**Annual growth:** 2023: 157,121 transactions / 113.1M TPV → 2024: 231,969 / 225.5M → 2025: 321,806 / 386.9M → 2026 (9 months): 289,104 / 394.1M.

![Monthly transactions](charts/01_monthly_transactions.png)

**Seasonality:** March 2025 (30,265) is clearly higher than February (21,345) and April (25,297), and March 2026 (36,744) is higher than February (29,642) and April (30,651). March 2024 jumped but stayed at the same level in April (i.e., a level shift, not a spike). The cause isn't explained by the data — to be examined in the Forecasting project.

**Decline Rate by channel and payment method:**

![Decline by channel](charts/02_decline_by_channel.png)

| Payment Method | Decline Rate | | Decline Reason | % of Declines |
|---|---:|---|---|---:|
| Meeza | 5.38% | | Insufficient Funds | 34.2% |
| Visa | 8.04% | | Suspected Fraud | 27.6% |
| Mastercard | 8.42% | | Issuer Timeout | 17.0% |
| Mobile Wallet | 8.66% | | Expired Card | 15.5% |
| | | | Incorrect PIN (POS only) | 5.7% |

**Outliers in Amount:** the upper IQR fence = EGP 3,302.56 → 6.5% of Purchases lie above it, and the maximum is 44,270.60. The distribution is **naturally right-skewed** (Enterprise median 1,109 vs. Micro 567), and there are no zero or impossible amounts. **Decision: no values were removed** — these are rare values, not wrong ones.

**Time of day:** peak at 20:00–21:59, lowest at 04:00. Day-of-week distribution is nearly even (Friday, 152K, is the highest but by a small margin).

**Concentration:** the top 10 merchants = 12.7% of TPV, and the top 10% of merchants (120) = 58.9% of TPV — moderate concentration, not alarming.

### 8.3 Revenue & Profitability
| Metric | Value |
|---|---:|
| Total TPV | 1,119,304,884 |
| Transaction Revenue | 18,052,427 |
| Other Revenue | 3,006,990 |
| **Total Revenue** | **21,059,417** |
| Direct Cost | 14,657,439 |
| **Gross Profit** | **6,401,978** |
| **Gross Margin (weighted)** | **30.4%** |

![Gross margin by segment](charts/04_gross_margin_by_segment.png)

| Segment | TPV (M) | Revenue (M) | Gross Profit (M) | Gross Margin |
|---|---:|---:|---:|---:|
| Enterprise | 523.4 | 7.39 | 1.65 | **22.4%** |
| SMB | 468.7 | 9.81 | 3.04 | 31.0% |
| Micro | 127.2 | 3.87 | 1.71 | **44.2%** |

> **Analytical note:** Enterprise accounts for **47%** of TPV but generates only **35%** of revenue and **26%** of gross profit. (A hypothesis for the second project: discounted pricing + costs — not a confirmed finding.) By industry, E-commerce has the lowest margin (24.5%) and Retail the highest (33.2%).

### 8.4 Onboarding
Completed 1,152 · Pending 18 · In Progress 17 · Rejected 13. **SLA: Met 763 (63.6%) / Breached 437 (36.4%).** Duration 1–45 days (mean for activated merchants 13.4 days, median 10). Compliance: Cleared 1,024 · Flagged 141 · Pending 35.

### 8.5 Terminals (1,327)
Active 1,034 · Inactive 244 · Maintenance 49. Pax A920 405 · Pax A930 350 · Verifone V200c 315 · Ingenico Move/5000 257. Average uptime 96.66% (91.75 → 100). A moderate inverse relationship between uptime and the number of technical incidents (correlation −0.48).

### 8.6 Sales (300) & Budget (225)
- **Sales:** Won 73 · Lost 210 · Open 17 → **Win Rate = 25.8%** (73/283 closed). Sales cycle 30–138 days (mean 63.9). Open pipeline: Expected TPV 16.74M / Weighted 3.19M.
- **Budget:** 138 of 225 (61.3%) department-months are **Over Budget**. Mean variance +2.30%, range −7.38% → +19.03%. Marketing has the highest overruns (69% of months).

---

## 9. Decisions Summary (feeds into the cleaning phase)

| Decision | Table | Expected impact |
|---|---|---|
| Remove duplicates by `Transaction ID`, preferring the copy with Card Type | Transaction | 1,002,000 → **1,000,000** |
| Blank `Card Type` → `Unknown` | Transaction | 2,997 values |
| Standardize `Industry` and `City` with a mapping | Merchants | 10 → 6 industries · 12 → 8 cities |
| Correct `Activation Date` from `Onboarding.End Date` + audit column | Merchants | 10 merchants |
| Add `Is_Activated` | Merchants | 48 = 0 |
| Standardize column names + data types (dates, numbers, `Budget.Month` → date) | All | — |
| **What we do NOT do:** remove outliers · fill legitimate blanks · modify `Revenue` · remove Inactive terminals | — | — |

## 10. Data Limitations (for upcoming projects)
1. **No Terminal ID in Transaction** → terminal analysis is possible at merchant level only.
2. **No churn date** → Status is a point-in-time snapshot; an operational definition must be set.
3. **Sales isn't linked to Merchants** → no way to know which prospects became merchants.
4. **Revenue is a per-merchant summary, not monthly** → profitability can't be analyzed over time.
5. The data is **synthetic** — so patterns (such as the 45-day cap) reflect generation, not real behavior, and this must be mentioned when presenting results.

