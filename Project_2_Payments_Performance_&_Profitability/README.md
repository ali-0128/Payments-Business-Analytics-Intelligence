# Payments Performance & Profitability Analytics
### Project 2 of 6 — Payments Power BI Dashboard (Fintech / Payments — Egypt)

> **In one sentence:** a payments company can process a large volume and still not be profitable or healthy. This project connects payment volume (TPV), approval quality, revenue, direct cost, merchants, terminals, sales, onboarding and budget in one 7-page Power BI report, and shows where volume turns into profit and where it does not.

| | |
|---|---|
| **Tools** | SQL Server (PaymentsDB) · Power Query (Power BI) · Data Modeling · DAX · Power BI |
| **Data** | 8 tables from `PaymentsDB` — 6 related to `Merchants`, 2 standalone (`Sales`, `Budget`). |
| **Output** | 7-page interactive dashboard · 56 DAX measures across 4 measure tables · 5 role-specific calendar tables |
| **Period** | Transactions 2023‑01‑01 → 2026‑09‑30. Screenshots are captured with the year slicer set to **2026 (Jan–Sep)**  |
| **Currency** | EGP |

---

## 1. Business Problem

A payments company can achieve high processing volume without necessarily achieving sustainable growth or good profitability.

Management needs to understand the relationship between payment volume, transaction success, revenue, direct cost, and the performance of merchants and terminals — together with sales and budget performance.

## 2. Objective

Give management one integrated view of financial and operational performance, and identify the strengths, weaknesses and opportunities that deserve deeper analysis.

## 3. Business Questions and Answers

> Every figure below was reproduced from the raw data (see [Consistency with Project 1](#9-consistency-with-project-1)). Period is stated wherever it matters.

### 3.1 Commercial & financial performance

| Question | Answer | Page |
|---|---|---|
| How is TPV distributed across merchants, industries and channels? | **Industry** (lifetime): Retail 282M · Services 211M · E‑commerce 203M · Hospitality 185M · Healthcare 140M · Food & Beverage 98M. **Segment:** Enterprise 523M (46.8%) · SMB 469M (41.9%) · Micro 127M (11.4%). **Channel** (2026 approved amount): POS 201M · E‑commerce 111M · Mobile App 53M · Payment Link 29M. | 1, 2, 4 |
| Which industries generate the highest revenue? | Retail (total revenue 5.72M, 27.2% of the total), then Services (3.94M), E‑commerce (3.55M). | 1, 2 |
| Do merchants with high TPV earn the highest gross profit? | **Not by segment.** Enterprise has 46.8% of TPV but 25.8% of gross profit; Micro has 11.4% of TPV and 26.7% of gross profit. SMB is the largest profit contributor (47.5%). | 2, 4 |
| Which industries / segments have low margin? | Segment: **Enterprise 22.4%** (SMB 31.0%, Micro 44.2%). Industry: **E‑commerce 24.5%** (Retail highest at 33.2%). | 2 |
| Does Take Rate differ across segments? | Yes — **Enterprise 1.23% · SMB 1.81% · Micro 2.45%** (revenue-weighted, overall 1.61%). Industry range is narrow (1.50%–1.76%). | 2 |

**Why is Enterprise margin low? (evidence from the Revenue table)** Enterprise pays a lower take rate (1.23% vs Micro 2.45%) while its direct cost per EGP of TPV is also lower (1.10% vs 1.70%). The pricing gap is larger than the cost gap, so the margin gap is mainly a **pricing/mix effect**, not a cost-efficiency problem. *Direct cost is a single figure per merchant, so a finer cost breakdown (interchange vs processing vs support) cannot be tested.*

**Why is E‑commerce margin low?** Its take rate (1.61%) is average, but its **other revenue share is the lowest of all industries (8.2% of revenue, vs 29.0% for Food & Beverage)** and its cost per TPV (1.32%) is above Healthcare (1.18%) and Services (1.26%). This is an observation to investigate, not a confirmed cause.

### 3.2 Operational performance

| Question | Answer | Page |
|---|---|---|
| What is the transaction success rate? | **93.11% in 2026** (lifetime 92.35%). Approval Rate = Approved ÷ (Approved + Declined), purchases only. | 1, 3 |
| How does Decline Rate vary by channel and payment method? | **2026:** E‑commerce 12.0% · Payment Link 9.8% · Mobile App 6.1% · POS 4.1%; Mobile Wallet 7.9% · Mastercard 7.6% · Visa 7.3% · **Meeza 4.8%**. Lifetime values (Project 1) are higher in every case. | 3 |
| Is the decline rate improving? | **Yes, every year:** 8.88% (2023) → 8.16% → 7.37% → 6.89% (2026). Within 2026 it stays in a narrow 6.7%–7.2% band. | 1, 3 |
| Why do payments fail? | 2026 declines (19.4K): Insufficient Funds 34.9% · Suspected Fraud 27.6% · Issuer Timeout 17.1% · Expired Card 15.2% · Incorrect PIN 5.1% (POS only). | 3 |
| Do POS technical issues reduce payment volume? | **No evidence of it at terminal level.** Across the 1,034 active terminals, correlation of incidents with Monthly TPV is **0.02** (uptime vs TPV: 0.04). At merchant level the correlation is 0.49, but that reflects merchant size (bigger merchants have more terminals). *Limitation: `Monthly_TPV` is a snapshot and `Transaction` has no `Terminal_ID`, so a causal test is not possible.* | 3 |
| Which terminals have the most incidents? | Wireless/Portable terminals hold 60.5% of incidents (424 of 701) but only 39.7% of the fleet → **0.80 incidents per terminal** vs Countertop 0.40 and Smart POS 0.31. By model: Ingenico Move/5000 0.89 · Pax A930 0.52 · Verifone V200c 0.45 · Pax A920 0.36. | 3 |
| Are there performance differences between merchants or cities? | Cairo (411), Giza (204) and Alexandria (194) hold 67.4% of merchants; Retail is the largest industry in every city. The TPV-vs-profit scatter shows a few large merchants sitting well below the trend line (high volume, little profit). | 4 |

### 3.3 Business efficiency

| Question | Answer | Page |
|---|---|---|
| What share of TPV do the largest merchants contribute? | Top 10 merchants ≈ **12.7%** of TPV (EGP 11M–19M each). The top 10% of merchants (120) contribute 58.9%. | 1, 4 |
| Does the company depend on a few merchants? | **Moderate concentration, not a dependency:** no single merchant exceeds ~1.7% of TPV, though 99 Enterprise merchants carry 46.8% of volume. | 4 |
| Which industries combine high volume and good profit? | **Retail** (largest TPV, highest margin 33.2%, highest take rate 1.76%) and **Services** (2nd largest TPV, 32.3%). E‑commerce is the clear *volume-without-margin* case. | 2 |
| Where are the gaps worth deeper analysis? | See [Section 8](#8-hypotheses-for-the-next-projects). | — |

### 3.4 Acquisition, onboarding and budget

| Question | Answer | Page |
|---|---|---|
| How effective is sales? | **2026:** 60 prospects → 11 won · 32 lost · 17 open → win rate **25.6%** (lifetime 25.8%). Open pipeline: Expected TPV **16.7M**, weighted **3.2M**. | 5 |
| Does performance differ by sales owner? (2026, closed deals) | Karim Nabil 60.0% (3 of 5) · Tarek Ziad 28.6% (4 of 14) · Youssef Ahmed 25.0% (3 of 12) · Dina Mahmoud 8.3% (1 of 12). *Small samples.* | 5 |
| How well do we onboard? | 1,152 of 1,200 completed (48 not completed: 18 Pending, 17 In Progress, 13 Rejected). **SLA met 63.6%** (437 breached; SLA = 14 days). | 6 |
| Does onboarding performance differ by owner? | SLA met: Sara Ali 81.6% · Ahmed Hassan 61.3% · Mona Mahmoud 59.4% · **Omar Khaled 49.6%**. | 6 |
| Are documents and compliance aligned? | 1,161 merchants have approved documents, yet **128 of them are Compliance‑Flagged**; all 13 rejected-document cases are flagged. | 6 |
| Are we spending within budget? | **2026 (Jan–Sep):** budget 106.01M vs actual 107.39M → **+1.38M (+1.30%)**. Sales +3.0% · Risk & Compliance +2.3% · Technology +1.4% · Marketing +1.1% · Operations −0.7% (under). | 7 |
| Is budget discipline getting better? | No. Annual overspend grew from +1.66% (2023) to +2.79% (2024) and +3.19% (2025); 2026 YTD is +1.30%. The share of department‑months over budget: 53% → 58% → 70% → 64%. | 7 |

## 4. KPIs

| KPI | Meaning | Definition used | Headline value |
|---|---|---|---|
| **Total TPV** | Total payment value | `Revenue[TPV]` summed (approved purchases) — *lifetime, not date-filtered* | **EGP 1,119M** |
| **Total Revenue** | Total income | Transaction revenue + other revenue | **EGP 21.06M** |
| **Gross Profit** | Profit after direct cost | Total revenue − direct cost | **EGP 6.40M** |
| **Gross Margin %** | Profitability | `SUM(Gross Profit) ÷ SUM(Total Revenue)` | **30.40%** |
| **Take Rate %** | Revenue relative to volume | `SUM(Transaction Revenue) ÷ SUM(TPV)` (weighted; **not** an average of merchant rates, which would give 2.10%) | **1.61%** |
| **Transaction Success (Approval) Rate** | Share of successful payments | Approved ÷ (Approved + Declined), purchases | 93.11% (2026) · 92.35% (lifetime) |
| **Transaction Decline Rate** | Share of rejected payments | Declined ÷ (Approved + Declined), purchases | 6.89% (2026) · 7.65% (lifetime) |
| **Active Merchants** | Merchants that transacted | Distinct merchants with ≥1 transaction in the selected period *(not the same as `Status = Active`)* | 1,151 (lifetime) · 983 (2026) |
| **TPV per Active Merchant** | Average volume per transacting merchant | Total TPV ÷ Active Merchants | **EGP 972K** |

> The definitions above reproduce the dashboard values from the raw data (see Section 9). The exact DAX for each measure belongs in `docs/DAX_measures.md`.

> **Metric rules inherited from Project 1:** TPV counts approved purchases only (refunds are negative and excluded); percentages are aggregated as ratio of sums; the as-of date is 2026‑09‑30.

## 5. Data

### 5.1 Tables

| Table | Rows | Relationship |
|---|---:|---|
| Merchants | 1,200 | Hub |
| Onboarding | 1,200 | 1 : 1 with Merchants |
| Pricing | 1,200 | 1 : 1 with Merchants |
| Revenue | 1,200 | 1 : 1 with Merchants |
| Terminal | 1,327 | Many : 1 to Merchants |
| Transaction | 1,000,000 (Project 1 clean) | Many : 1 to Merchants |
| Sales | 300 | **Standalone** — no merchant key |
| Budget | 225 | **Standalone** — month × department |

### 5.2 Data on GitHub

The raw/clean CSVs are **not uploaded** (`Transaction.csv` is ≈100 MB). The repository contains the SQL views and scripts instead; a 10K-row sample of `Transaction` can be added if needed.

### 5.3 SQL view prepared for this project

```sql
CREATE OR ALTER VIEW dbo.vw_Project_Performance_Monthly AS
SELECT
    DATEFROMPARTS(YEAR(Transaction_Date), MONTH(Transaction_Date), 1) AS Transaction_Month,
    Channel,
    [Payment_Method],
    Status,
    COUNT(*)    AS Transaction_Count,
    SUM(Amount) AS Total_Transaction_Amount,
    AVG(Amount) AS Average_Transaction_Amount
FROM dbo.vw_Transactions
WHERE Transaction_Date IS NOT NULL
GROUP BY
    DATEFROMPARTS(YEAR(Transaction_Date), MONTH(Transaction_Date), 1),
    Channel,
    [Payment_Method],
    Status;
GO
```

Grain: month × channel × payment method × status. The Power BI model itself imports the eight base tables (see the Power Query screenshot), and the merchant, segment and industry analysis is done with DAX over those tables.

## 6. Reading the Report (time scope)

The report mixes two kinds of measures, and the screenshots are captured with the year slicer on **2026**:

| Measure family | Source | Responds to the year slicer? |
|---|---|---|
| TPV, Revenue, Gross Profit, Gross Margin, Take Rate | `Revenue` (merchant-level, lifetime) | **No** — always 2023 → 2026‑09 |
| Transactions, Approval/Decline Rate, Approved Amount, Declined Value, Active Merchants (Overview donut) | `Transaction` | **Yes** |
| Terminals, Uptime, Incidents | `Terminal` (snapshot) | **No** |
| Prospects, Win Rate, Pipeline | `Sales` | Yes (own calendar) |
| Budget, Actual, Variance | `Budget` | Yes (own calendar) |

So on the Overview page, *Total TPV £1,119M* is lifetime while *Approval Rate 93.11%* and *Declined value £36M* are 2026.

## 7. Methodology and Tools

```mermaid
flowchart LR
    A[PaymentsDB<br/>SQL Server] --> B[Power Query<br/>clean + shape]
    B --> C[Data Model<br/>relationships + 5 calendars]
    C --> D[DAX<br/>measures + date tables]
    D --> E[7-page<br/>Power BI report]
```

### 7.1 SQL Server
Source of all tables (`PaymentsDB`, documented in Project 1).

### 7.2 Power Query
Applied steps on `Transaction` (as shown in the screenshot): `Source → Navigation → Renamed Columns → Trimmed Text → Cleaned Text → Filtered Rows → Filtered Rows1`.
- **Renamed Columns:** `Status` is disambiguated per table (`Transaction_Status`, `Merchant_Status`, `Terminal_Status`), as visible in the data model.
- **Trimmed / Cleaned Text:** removes spaces and non-printing characters from text columns.
- **Filtered Rows:** the last step removes rows where `Card_Type` is null or empty.

![Power Query](images/01_power_query_transaction.png)

### 7.3 Data model

![Data model](images/02_data_model.png)

| Relationship | Cardinality |
|---|---|
| Merchants → Onboarding / Pricing / Revenue | 1 : 1 |
| Merchants → Terminal / Transaction | 1 : many |
| Calendar_Transaction → Transaction (on date) | 1 : many |
| Calendar_Terminal → Terminal (date column to confirm — installation date) | 1 : many |
| Calendar_Merchant → Merchants (date column to confirm — onboarding date) | 1 : many |
| Calendar_Sales → Sales (created date) | 1 : many |
| Calendar_Budget → Budget (month) | 1 : many |

**Design decision — one calendar per fact:** five calendar tables (each: `Date`, `Month`, `Month Number`, `Month Start`, `Year`, `Year Month`; `Calendar_Transaction` also has `Quarter`) so that each page's year slicer filters only its own subject area. `Sales` and `Budget` stay disconnected from `Merchants`, as in the source data.

### 7.4 DAX measures

Organised in four measure tables, plus hidden helper columns.

| Table | Measures |
|---|---|
| **All_Measures** | Active Merchants · Active Terminal Rate · Active Terminals · Approval Rate · Approved Transaction Amount · Approved Transactions · Average Terminal Uptime % · Average Transaction Value · Churned Merchants · Decline Rate · Decline Transaction Value · Declined Transactions · Direct Cost % · Failed Transactions per Terminal · Gross Margin % · Gross Profit · High TPV Low Margin Flag · Merchant Contribution % · Revenue per Merchant · Suspended Merchants · Take Rate % · Technical Incidents · Top 10 Merchants TPV · Top 10 TPV Share % · Total Merchants · Total Revenue · Total Terminals · Total TPV · Total Transactions · TPV per Active Merchant · Transaction Revenue |
| **Sales_Measures** | Average Sales Cycle · Closed Lost · Closed Won · Expected TPV · Lost Deals · Open Opportunities · Qualified Prospects · Sales Conversion Rate · Total Prospects · Weighted TPV · Win Rate % · Won Deals |
| **Onboarding_Measures** | Average Processing Days · Completed Onboarding · In Progress · SLA Breached · SLA Met · SLA Met % · Total Onboarding |
| **Budget_Measures** | Actual Amount · Budget Achievement % · Budget Variance · Budget Variance % · Remaining Budget · Total Budget |

*(List as visible in the field pane; screenshots in `images/03…07`.)*

## 8. Dashboard Pages

| # | Page | Question | Navigation |
|---|---|---|---|
| 1 | Overview | Is our payment volume turning into profit, and how healthy are our approvals? | Overview |
| 2 | Financial Performance | Where do we actually earn our profit, and where does volume fail to become margin? | Financial Performance |
| 3 | Operational Performance | Where and why do payments fail, and do terminal issues hurt volume? | Operational Performance |
| 4 | Merchant Portfolio | How concentrated is our business, and which large merchants earn too little? | Merchant Portfolio |
| 5 | Sales | How effectively do we win new merchants? | Sales |
| 6 | Onboarding | How effectively do we onboard them? | Onboarding |
| 7 | Budget | Are we spending within budget, and where are we overshooting? | Budget |

Slicers: City · Industry · Segment (pages 1–2) · City · Industry · Transaction_Type (3) · City · Industry · Merchant_Type (4) · City · Industry · Sales_Owner (5) · Owner · SLA_Status · Documents_Status (6) · Department · Month (7). A **Remove All Filters** button is on every page.

### Page 1 — Overview
![Overview](images/page1_overview.png)
- Volume converts to profit at **30.4%** gross margin; approval is healthy at 93.11% (2026) with a narrow monthly range (92.8%–93.4%).
- Retail leads TPV, revenue and profit; Food & Beverage is the smallest.
- POS carries most approved volume in 2026 (EGP 201M of 394M).

### Page 2 — Financial Performance
![Financial](images/page2_financial.png)
- Margin falls as segment size rises: **Micro 44.2% → SMB 31.0% → Enterprise 22.4%**.
- Retail (33.2%) and Services (32.3%) are strong; **E‑commerce (24.5%)** turns the third-largest volume into the second-lowest profit.

### Page 3 — Operational Performance
![Operations](images/page3_operational.png)
- **E‑commerce is the weakest channel (12.0% decline) and POS the strongest (4.1%)**; Meeza declines least (4.8%).
- Insufficient funds and suspected fraud explain 62.5% of declines.
- Wireless/Portable terminals have the highest incident rate; incidents show no relationship with terminal TPV.

### Page 4 — Merchant Portfolio
![Merchant portfolio](images/page4_merchant_portfolio.png)
- 1,200 merchants: **890 Active · 211 Churned · 99 Suspended**; 1,151 have transacted at least once (49 never did).
- Top 10 merchants ≈ 12.7% of TPV — concentration is moderate.
- *High TPV Low Margin Flag* lists merchants that bring volume but little margin (candidates for repricing).

### Page 5 — Sales
![Sales](images/page5_sales_acquisition.png)
- 2026 win rate 25.6%; owner performance ranges from 8% to 60%.
- Pipeline is concentrated in early stages (7 Qualification, 7 Proposal, 3 Negotiation).
- Segment/industry conversion cells rest on 1–8 deals — directional only.

### Page 6 — Onboarding
![Onboarding](images/page6_onboarding.png)
- 96% of onboardings complete; **36.4% breach the 14‑day SLA**.
- Processing time is similar across industries (13.6–14.6 days); the spread across owners is much larger (SLA met 50%–82%).

### Page 7 — Budget
![Budget](images/page7_budget.png)
- 2026 YTD overspend is +1.30%, driven by Sales (+0.59M) and Technology (+0.46M).


## 9. Skills Demonstrated
Dashboard design and storytelling · Data modeling (role-specific calendars, measure tables) · DAX measure design · KPI definition and reconciliation · Operational and financial analysis · Cross-project metric consistency.
