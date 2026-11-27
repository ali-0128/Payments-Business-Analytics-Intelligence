# Payments Business Analytics & Intelligence

# 02 — Data Cleaning & Transformation Documentation
**Payments Dataset — Data Audit & EDA (Project 1 / 6)**

| | |
|---|---|
| **Phase** | Phase 2 — Data Cleaning & Transformation |
| **Tool** | Power Query in Excel |
| **Inputs** | 8 raw CSV files + the decisions from `01_EDA_Data_Quality_Report.md` |
| **Outputs** | 8 clean tables (CSV, UTF‑8) ready to load into SQL Server |


---

## 1. Cleaning Philosophy

The EDA showed the data is clean for the most part, so cleaning is **surgical and limited** — every step has a reason backed by evidence, and there are no "just in case" steps.

| We do | We don't |
|---|---|
| Remove true duplicates (same ID) | Remove outliers (rare real values, not errors) |
| Standardize names that split the same category | Fill legitimate blanks (Activation Date, End Date, Decline Reason) |
| Correct a date using evidence from another table | Modify any number in Revenue / Budget / Sales (all passed the logic tests) |
| Fill `Unknown` when information is missing and can't be inferred | Replace blanks with the column mean |
| Keep the original value in an audit column when we modify something | Remove Inactive terminals or merchants without transactions |

---

## 2. Cleaning Log

| # | Table | Issue | Action | Before → After | Reason |
|---|---|---|---|---|---|
| C1 | Transaction | 2,000 rows with a duplicated ID | Sort (populated Card Type first) → `Table.Distinct` on `Transaction ID` | 1,002,000 → **1,000,000** | True duplicates inflating TPV by 2.17M |
| C2 | Transaction | Blank `Card Type` | → `Unknown` | 2,997 values | Cannot be safely inferred |
| C3 | Merchants | `Industry` with inconsistent casing/spaces | Trim + explicit mapping | 10 → **6** values | Prevent one category from splitting |
| C4 | Merchants | `City` with inconsistent casing/spaces | Trim + Proper | 12 → **8** cities | Same reason |
| C5 | Merchants | 10 merchants with Activation < Onboarding | Replace with `Onboarding.End Date` + `Activation_Date_Original` and `Activation_Corrected` columns | 10 rows | End Date matches Activation for 100% of the other merchants, and the first transaction for all 10 comes after it |
| C6 | Merchants | No activation indicator | Add `Is_Activated` (1/0) | 1,152 = 1 · 48 = 0 | Simplifies funnel/churn analysis |
| C7 | All | Column names with spaces / `%` / `-` | Snake_Case | — | SQL-compatible (e.g., `Risk_Level-RF` → `Risk_Level_RF`) |
| C8 | All | Dates and numbers stored as text | Set data types with `en-US` culture | — | Decimal separator is a period |
| C9 | Budget | `Month` as `YYYY-MM` text | → first day of the month as a date | 225 rows | Enables time intelligence |


---


## 4. Exporting to CSV

| Item | Setting | Reason |
|---|---|---|
| Encoding | **UTF‑8** | Character integrity |
| Decimal separator | Period `.` | SQL Server won't parse a comma |
| Dates | ISO format `yyyy-mm-dd` (convert to text with `Date.ToText(_, "yyyy-MM-dd")` as the last step if Excel exports them in a regional format) | `TRY_CONVERT(date, …)` in the Views expects ISO |
| Delimiter | Comma `,` | Standard |
| First row | Column names | — |
| NULL | Empty cell (not converted to the word "null") | Activation_Date, End_Date and Decline_Reason |

---

## 5. Post-Cleaning Validation Checklist

| Test | Expected |  |
|---|---|---|
| Rows: Merchants / Onboarding / Pricing / Revenue | 1,200 each |  |
| Rows: Sales / Terminal / Budget | 300 / 1,327 / 225 |  |
| Rows: **Transaction** | **1,000,000** |  |
| `Transaction_ID` Distinct = Rows | 1,000,000 |  |
| `Card_Type = 'Unknown'` | 2,997 |  |
| Merchants: Distinct `Industry` / `City` | 6 / 8 |  |
| `Industry = 'E-commerce'` | 194 |  |
| `City = 'Cairo'` | 411 |  |
| Merchants: `Activation_Date < Onboarding_Date` | 0 |  |
| `Activation_Corrected = 1` | 10 |  |
| `Is_Activated = 0` | 48 |  |
| `Activation_Date` null / `End_Date` null | 48 / 48 |  |
| `SUM(Amount)` for Approved | **1,119,599,840** (≈) |  |
| Merchants where `Revenue.TPV` ≠ Approved SUM (> EGP 1) | 20 (not 619) |  |
| Any row changed in Revenue/Budget/Sales | No |  |

---

## 7. Before / After Summary

| Metric | Before | After |
|---|---:|---:|
| Transaction rows | 1,002,000 | 1,000,000 |
| Approved TPV (total) | 1,121,767,486 | 1,119,599,840 |
| Merchants matching `Revenue.TPV` | 581 | 1,180 |
| Distinct industries | 10 | 6 |
| Distinct cities | 12 | 8 |
| Merchants with negative `Days_To_Activate` | 10 | 0 |
| Blank Card Type values | 3,006 | 0 (2,997 = Unknown) |