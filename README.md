# Payments Analytics Portfolio
### Six projects. One payments business. The questions a payments team actually asks.

> **Instead of six unrelated datasets, I picked one business — electronic payments — and built six projects around its core goals and problems:** can we trust our numbers, how are we performing, why do payments fail, which merchants are we losing, where will growth come from, and how much volume should we plan for.
> All six run on the **same dataset and the same metric definitions**, so the figures tie out from one project to the next — the way they would have to in a real payments company.

| | |
|---|---|
| **Domain** | Fintech · Payments (merchant acquiring), Egypt |
| **Dataset** | 8 tables in SQL Server (`PaymentsDB`) · 1,000,000 transactions · 1,200 merchants · 1,327 terminals · 300 sales opportunities · Jan 2023 → Sep 2026 |
| **Tools** | SQL Server · Power Query · Power BI (DAX) · Excel · Python (pandas, statsmodels) |
| **Delivered** | 6 projects · 16 report and dashboard pages · 121 DAX measures · 1 forecasting notebook · full documentation for each |
| **Author** | Ali — Data Analyst, Cairo · [GitHub](https://github.com/ali-0128) · [Portfolio](https://ali-0128.github.io/Portfolio) · [Fintech-Portfolio](https://ali-0128.github.io/fintech-portfolio/)|

> **A note on the data.** The dataset is **synthetic**, modelled on a payments business in Egypt, so the numbers are illustrative. The methods, definitions, checks and trade-offs are the real work — and each project says plainly where the data limits what can be concluded.

---

## Start here (5 minutes)

1. Read **Findings that matter** below — one result from each project.
2. Open the project that matches your interest: finance and profitability → **2**, risk and operations → **3**, retention → **4**, growth and sales → **5**, planning → **6**.
3. Open **Project 1** if you want to see how the numbers were made trustworthy.

## Findings that matter

| # | The question | One finding | Project |
|---|---|---|---|
| 1 | Can we trust the data? | **2,000 duplicate transactions inflated TPV by EGP 2.17M.** After cleaning, merchant revenue reconciles to transaction data for **1,180 of 1,200 merchants** (581 before). | [Audit & EDA](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_1_Payments_Dataset_%20Data_Audit_%26_EDA_Cleaning_DB) |
| 2 | Where do we make money? | **Enterprise merchants carry 47% of volume but only 26% of gross profit** — their take rate is 1.23% against 2.45% for Micro, while direct cost per EGP is lower. The margin gap is a pricing effect, not a cost problem. | [Performance & Profitability](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_2_Payments_Performance_%26_Profitability) |
| 3 | Why do payments fail? | The decline rate is **7.65% and falling every year** (8.9% → 6.9%). E‑commerce declines at **3× the POS rate**; night‑time declines are driven by fraud rules, not by customers; only **38%** of declines are operationally addressable, and recovering a quarter of them is worth about EGP 0.16M of revenue. | [Decline Analysis](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_3_Transaction_Decline_Analysis_%26_Revenue_Recovery) |
| 4 | Who are we losing? | About **one in five activated merchants churns** (60 days without a transaction) and almost none return — 7 of 1,152. **Onboarding longer than 14 days nearly doubles churn** (29–33% vs 16–17%). 48 recent losses hold EGP 26M of TPV. | [Churn & Retention](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_4_Merchant_Churn_%26_Retention_Analytics) |
| 5 | Where will growth come from? | TPV growth is slowing (**+103% → +76% → +44%**), and **72% of the latest gain comes from merchants already on the platform**. Channel quality matters more than volume: 84% of Direct Sales merchants stay active against 69% for Digital Marketing. | [Growth & Expansion](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_5_Merchant_Growth_%26_Revenue_Expansion) |
| 6 | How much should we plan for? | A Holt‑Winters model cuts forecast error from **18% to about 4%** on months it never saw. Next 12 months: **EGP 635M (+25%)**, with a realistic error of 7–9% over the full year. | [TPV Forecasting](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_6_TPV_Forecasting_%26_Business_Planning) |

## How the six fit together

```mermaid
flowchart LR
    A[(PaymentsDB<br/>8 tables)] --> P1[1 · Audit & EDA<br/>Can we trust it?]
    P1 --> V[Documented SQL views<br/>and metric definitions]
    V --> P2[2 · Performance<br/>Where do we earn?]
    V --> P3[3 · Declines<br/>Why do payments fail?]
    V --> P4[4 · Churn<br/>Who are we losing?]
    V --> P5[5 · Growth<br/>Where is the next growth?]
    V --> P6[6 · Forecast<br/>What should we plan for?]
```

The projects hand findings to each other: the decline analysis (3) shows E‑commerce is the weak channel, and the growth analysis (5) shows it is also the fastest‑growing and lowest‑margin industry; the churn analysis (4) shows what to protect, and the growth analysis (5) shows that 72% of growth depends on it; the merchant plateau seen in the forecast (6) is the same slowdown in onboarding seen in (5).

---

## The Six Projects

### 1 · Payments Dataset — Data Audit & Exploratory Data Analysis
[Open the project](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_1_Payments_Dataset_%20Data_Audit_%26_EDA_Cleaning_DB) · **Python · Power Query · SQL Server**

- **Business problem:** reports built on duplicated or inconsistent data mislead decisions about pricing, expansion and budgets.
- **Data:** all 8 tables (raw, 1,002,000 transactions).
- **What I did:** profiled every table; ran 25+ business‑rule tests (revenue = components, every decline has a reason, dates are consistent, every key joins); cleaned surgically with documented evidence (9 actions in Power Query); built the SQL Server model with relationships, integrity checks and project views; recorded 14 observations that could mislead later analysis and the data's limits.
- **Shows:** data quality discipline, reconciliation across tables, data modelling, SQL.

### 2 · Payments Performance & Profitability Analytics
[Open the project](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_2_Payments_Performance_%26_Profitability) · **SQL Server · Power Query · DAX · Power BI**

- **Business problem:** a payments company can process a large volume and still be unprofitable or operationally unhealthy.
- **Data:** merchants, transactions, revenue, pricing, terminals, onboarding, sales, budget.
- **What I did:** a 7‑page report (overview, financial, operational, merchant portfolio, sales, onboarding, budget) on a model with one calendar per fact table and 56 DAX measures; answered which segments and industries earn, where margin leaks, how approval and decline vary by channel and method, and how concentrated the portfolio is.
- **Shows:** KPI design, financial analysis, DAX, dashboard storytelling.

### 3 · Transaction Decline Analysis & Revenue Recovery
[Open the project](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_3_Transaction_Decline_Analysis_%26_Revenue_Recovery) · **SQL Server · Excel**

- **Business problem:** declines hurt merchant experience, but not every decline should be prevented — some protect against fraud.
- **Data:** 74,968 declined transactions, merchant dimension, monthly summary.
- **What I did:** a formula‑driven Excel model (named ranges, `COUNTIFS`/`SUMIFS`) covering reasons, channels, payment methods, hours, merchants and concentration; grouped reasons into *customer‑side*, *risk control* and *addressable* families; added decline **rates** (the workbook counted declines only), a night‑versus‑day fraud decomposition and recovery scenarios with declared assumptions.
- **Shows:** problem framing, counts versus rates, Excel modelling, scenario analysis.

### 4 · Merchant Churn & Retention Analytics
[Open the project](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_4_Merchant_Churn_%26_Retention_Analytics) · **SQL Server · Power Query · DAX · Power BI**

- **Business problem:** losing a merchant after activation costs volume and revenue and forces a new acquisition; the harder task is spotting merchants who are fading *before* they stop.
- **Data:** a merchant‑level view (26 columns) plus onboarding.
- **What I did:** defined churn from inactivity because the data has no churn date; tested the threshold (30–180 days barely moves the rate); compared churn by segment, industry, channel, risk tier and onboarding experience; looked for early‑warning signals (TPV falls 30% in the 90 days before a merchant stops); built a win‑back list.
- **Shows:** operational definitions, denominator and reference‑date discipline, driver analysis, early‑warning design.

### 5 · Merchant Growth & Revenue Expansion Analytics
[Open the project](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_5_Merchant_Growth_%26_Revenue_Expansion) · **SQL Server · Power Query · DAX · Power BI**

- **Business problem:** a large merchant base does not guarantee growth; the company must find the most viable sources of it.
- **Data:** a merchant growth view, the sales pipeline, transactions.
- **What I did:** a 5‑page report with 49 measures on acquisition, activation, merchant value, revenue and the sales pipeline; decomposed TPV growth into continuing, new and lost merchants; found 260 expansion candidates and sized the prize; analysed channel quality, conversion by segment, industry and owner, and pipeline concentration.
- **Shows:** growth decomposition, cohort and channel analysis, pipeline risk, knowing what the data cannot show.

### 6 · TPV Forecasting & Business Planning
[Open the project](https://github.com/ali-0128/Payments-Business-Analytics-Intelligence/tree/main/Project_6_TPV_Forecasting_%26_Business_Planning) · **SQL Server · Python (pandas, statsmodels, scikit‑learn)**

- **Business problem:** inaccurate volume forecasts lead to poor liquidity, capacity and budget decisions.
- **Data:** 45 months of approved transactions, aggregated by day, week, month and channel.
- **What I did:** a time‑based train/test split; three simple baselines; linear, Holt‑Winters, damped, driver‑based and bottom‑up models; a champion chosen by a stated rule; a rolling backtest; a 12‑month forecast with high/low and merchant‑base scenarios; and a check that showed the stated uncertainty range was too narrow for a year‑ahead plan.
- **Shows:** honest model validation, forecasting, scenario planning, communicating uncertainty.

---

## The Shared Foundation

### Dataset

| Table | Grain | Rows | Relationship |
|---|---|---:|---|
| Merchants | merchant | 1,200 | Hub |
| Onboarding · Pricing · Revenue | one per merchant | 1,200 each | 1 : 1 |
| Terminal | POS terminal | 1,327 | 1 : many |
| Transaction | payment | 1,000,000 | 1 : many |
| Sales | opportunity | 300 | Standalone |
| Budget | department × month | 225 | Standalone |

![Database diagram](Project_1_Payments_Dataset_%20Data_Audit_&_EDA_Cleaning_DB/3_Payment_Database_SQL/database_diagram.png)

### Metric rules used in every project

| Metric | Definition |
|---|---|
| **TPV** | Sum of approved purchases. Refunds (negative) and declines are excluded |
| **Decline Rate** | Declined ÷ (Approved + Declined), purchases only |
| **Take Rate** | Transaction revenue ÷ TPV, weighted — never an average of merchant rates (2.10% simple vs **1.61%** weighted) |
| **Gross Margin** | Sum of gross profit ÷ sum of revenue (30.4%) |
| **Churned merchant** | No transaction for more than 60 days at the data's last date (2026‑09‑30) |
| **Rates in general** | Ratio of sums, never an average of ratios |

### Glossary: merchant counts

| Term | Meaning | Value |
|---|---|---:|
| **Transacting Merchants** | Merchants with at least one approved transaction | 1,151 |
| **Active‑status Merchants** | `Status = Active` | 890 |
| **Retained Merchants** | Activated and not churned (activity‑based) | 908 of 1,152 activated |
| **Monthly Active Merchants** | At least one approved transaction in the month | 891 (Sep 2026) |

### Screens

| | |
|---|---|
| ![Performance](Project_2_Payments_Performance_&_Profitability/images/page1_overview.png) | ![Declines](Project_3_Transaction_Decline_Analysis_&_Revenue_Recovery/Payments_Decline_&_Merchant_Risk_Analytics_dashboard.png) |
| **2 · Performance** — volume, profit and approval health | **3 · Declines** — reasons, channels and merchant risk |
| ![Churn](Project_4_Merchant_Churn_&_Retention_Analytics/Images/page1_executive_overview.png) | ![Growth](Project_5_Merchant_Growth_&_Revenue_Expansion/images/page1_growth_overview.png) |
| **4 · Churn** — who we are losing | **5 · Growth** — where growth comes from |

![Forecast](Project_6_TPV_Forecasting_&_Business_Planning/images/08_final_forecast.png)
*6 · Forecast — the next 12 months with a stated error range*

---

## Skills and Tools

| Skill area | Evidence | Projects |
|---|---|---|
| **Data quality and reconciliation** | Duplicate detection, 25+ rule tests, cross‑table reconciliation, evidence‑based cleaning | 1 |
| **SQL Server** | Relational model, integrity checks, project views, CTEs | 1–6 |
| **Power Query** | Documented cleaning, standardisation, `M` code | 1, 2, 4, 5 |
| **Data modelling** | Hub‑and‑spoke relational model, role‑specific calendars, measure tables, star‑schema design | 1, 2, 4, 5 |
| **DAX and Power BI** | 121 measures, multi‑page storytelling, slicers and drill‑through | 2, 4, 5 |
| **Excel modelling** | Named ranges, formula‑driven analysis, charts, reconciliation sheet | 3 |
| **Python** | pandas, statsmodels, scikit‑learn, matplotlib, rolling backtests | 1, 6 |
| **Business analysis** | KPI design, profitability, decline diagnosis, churn definition, growth decomposition | 2–5 |
| **Forecasting and scenarios** | Baselines, Holt‑Winters, driver‑based and bottom‑up models, scenario design | 6 |
| **Communication** | Plain‑language findings, limits stated, documented decisions | all |

| Tool | P1 | P2 | P3 | P4 | P5 | P6 |
|---|:-:|:-:|:-:|:-:|:-:|:-:|
| SQL Server | ● | ● | ● | ● | ● | ● |
| Power Query | ● | ● | | ● | ● | |
| Power BI / DAX | | ● | | ● | ● | |
| Excel | ● | | ● | | | |
| Python | ● | | | | | ● |

## How I Work

These habits show up in every project:

- **Define before you chart.** Churn, TPV, active merchant and decline rate are defined once and reused. Where the data cannot answer a question, the project says so.
- **Compare rates, not counts.** In the decline analysis, Enterprise looks like the problem by count (39% of declines), but its rate is 8.0% against 7.0% for Micro: the count only reflects volume.
- **Separate findings from hypotheses.** Every project labels what the data shows and what still needs testing.
- **Test the model against something simple.** A forecasting model has to beat a naive baseline on months it has not seen — and the stated error range is checked against a longer backtest.
- **Reconcile across projects.** The same total (EGP 1,119.6M approved TPV, 30.4% gross margin, 7.65% decline rate) appears in every project, and each project documents where it agrees with the others.

## Limitations

- The data is synthetic; patterns such as a March peak or a 45‑day onboarding cap come from how it was generated.
- There is no churn date, no terminal identifier on transactions, no link between sales opportunities and merchants, and revenue is a lifetime summary per merchant. Each project works within these limits and states them.
- Forecasts and scenarios rest on 45 months of history and on declared planning assumptions.

## Repository Map

```
├── README.md                          ← you are here
├── Project1_Payments_Audit_EDA/       EDA report · cleaning (Power Query) · SQL · full documentation
├── Project2_Performance_Profitability/  Power BI — README, screenshots, SQL view
├── Project3_Decline_Analysis/         Excel workbook — README, dashboard
├── Project4_Merchant_Churn/           Power BI — README, screenshots
├── Project5_Merchant_Growth/          Power BI — README, screenshots
└── Project6_TPV_Forecasting/          Python notebook — README, outputs
```
> The raw and cleaned data files are not published (the transaction table is about 100 MB); each project documents its SQL views instead.

## Contact

**Ali** — Data Analyst · Cairo, Egypt
[GitHub](https://github.com/ali-0128) · [Portfolio](https://ali-0128.github.io/Portfolio) · [LinkedIn](https://www.linkedin.com/in/alirabie0128/ ) · [Email](alirabie0128@gmail.com)
