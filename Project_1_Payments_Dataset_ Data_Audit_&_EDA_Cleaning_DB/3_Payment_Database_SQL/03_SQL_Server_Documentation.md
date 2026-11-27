# Payments Business Analytics & Intelligence

# 03 — SQL Server Phase Documentation
**Payments Dataset — Data Audit & EDA (Project 1 / 6)**

| | |
|---|---|
| **Phase** | Phase 3 — Database build + project Views |
| **Tool** | SQL Server (Express) + SSMS |
| **Database** | `PaymentsDB` (Diagram: `dbo.Payment_Diagram`) |
| **Inputs** | 8 clean CSV files (Power Query output) |
| **Outputs** | 8 tables + 8 Base Views + Views dedicated to each project |



---

## 1. Loading the Data

**Steps:**
1. Create `PaymentsDB`.
2. Import each clean CSV into a table of the same name under `dbo` (Import Flat File / Import Wizard).
3. Define the Primary Keys, then the Foreign Keys (the Diagram is in Section 2).
4. Create Base Views that convert types with `TRY_CONVERT` (Section 5).
5. Run the integrity checks (Section 4) and confirm the expected numbers.



---

## 2. Relationship Diagram (ERD)

![SSMS Database Diagram](charts/ssms_database_diagram.png)

```mermaid
erDiagram
    MERCHANTS ||--|| ONBOARDING : "Merchant_ID (1:1)"
    MERCHANTS ||--|| PRICING     : "Merchant_ID (1:1)"
    MERCHANTS ||--|| REVENUE     : "Merchant_ID (1:1)"
    MERCHANTS ||--o{ TERMINAL    : "Merchant_ID (1:0..N)"
    MERCHANTS ||--o{ TRANSACTION : "Merchant_ID (1:0..N)"

    MERCHANTS {
        varchar Merchant_ID PK
        varchar Merchant_Type
        varchar Industry
        varchar Segment
        varchar City
        date Onboarding_Date
        date Activation_Date
        varchar Status
        varchar Primary_Channel
        varchar Acquisition_Channel
        varchar Risk_Level_RF
    }
    TRANSACTION {
        varchar Transaction_ID PK
        varchar Merchant_ID FK
        date Transaction_Date
        time Transaction_Time
        varchar Channel
        varchar Payment_Method
        decimal Amount
        varchar Status
        varchar Decline_Reason
        varchar Currency
        varchar Card_Type
        varchar Transaction_Type
    }
    SALES  { varchar Prospect_ID PK }
    BUDGET { date Month PK "Month + Department" }
```

### Relationships Table (verified against the data)

| Child table | Column | Parent table | Cardinality | How we verified |
|---|---|---|---|---|
| Onboarding | `Merchant_ID` | Merchants | **1 : 1** | 1,200 rows / 1,200 unique merchants / 0 orphans |
| Pricing | `Merchant_ID` | Merchants | **1 : 1** | 1,200 / 1,200 / 0 |
| Revenue | `Merchant_ID` (PK) | Merchants | **1 : 1** | 1,200 / 1,200 / 0 |
| Terminal | `Merchant_ID` | Merchants | **1 : 0..N** | 1,327 terminals across 749 merchants / 0 orphans |
| Transaction | `Merchant_ID` | Merchants | **1 : 0..N** | 1,000,000 transactions across 1,151 merchants / 0 orphans |
| **Sales** | — | — |  No relationship | No `Merchant_ID` or shared key |
| **Budget** | — | — |  No relationship | Standalone table (Month × Department) |

> **Merchants is the hub** — every table revolves around it. Sales and Budget are **intentionally outside the Diagram** because the data itself has no key linking them.

**Linking limits you need to understand:**
- `Terminal ↔ Transaction`: **no direct relationship** (Transaction has no `Terminal_ID`) — the only link is through the merchant.
- `Sales ↔ Merchants`: impossible to know which prospect became a merchant.

---

## 3. Target Schema (Reference DDL)

> 
---

## 4. Post-Load Integrity Checks

> 

## 5. The Views

### 5.1 Base Views (8) — Staging Layer
`vw_Merchants` · `vw_Onboarding` · `vw_Pricing` · `vw_Revenue` · `vw_Sales` · `vw_Terminals` · `vw_Transactions` · `vw_Budget`
(All of them convert dates with `TRY_CONVERT` and standardize column names.)

### 5.2 Project Views — The Map (after renumbering the series to 6 projects)

| Project | Tool | Current View | Grain | Sufficient? |
|---|---|---|---|---|
| **P2** Performance & Profitability | Power BI | `vw_Project_Performance_Monthly` | Month × channel × payment method × Status | Partially — no merchant/industry/segment/revenue |
| **P3** Decline Analysis | Excel | `vw_Project_Declined_Transactions` · `vw_Project_Decline_Summary` | Declined transaction / decline summary | No — no denominator to compute Decline Rate |
| **P4** Merchant Churn | Power BI | `vw_Project_Merchant_Churn` | Merchant | Needs corrections + merchant-month |
| **P5** Growth & Expansion | Power BI | `vw_Project_Growth_Sales` · `vw_Project_Merchant_Growth` | Sales opportunity / merchant | With notes |
| **P6** TPV Forecasting | Python | `vw_Project_TPV_Forecasting` | Month | + add Daily |

> **Numbering note:** the comments in the current code name the projects (Project 1…5). Now that there are 6 projects, the first is this Audit/EDA, so the numbering becomes P2…P6. Update the comments in the script.

---

## 6. Unified Metric Definitions for Upcoming Projects

| Metric | Definition |
|---|---|
| **TPV** | `SUM(Amount)` where `Status = 'Approved'` and `Transaction_Type = 'Purchase'` |
| **Decline Rate** | `Declined ÷ (Approved + Declined)` on Purchases |
| **Net TPV** | TPV + Refunds (negative) |
| **Take Rate (weighted)** | `Transaction_Revenue ÷ TPV` (≈1.61% overall) |
| **Gross Margin (weighted)** | `SUM(Gross_Profit) ÷ SUM(Total_Revenue)` (≈30.4%) |
| **Active Merchant** | A merchant with an Approved transaction in the period (defined precisely in P4) |
| **As-of Date** | `2026-09-30` (the last day in the data) |