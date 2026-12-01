# TPV Forecasting & Business Planning
### Project 6 of 6 — Python (Fintech / Payments — Egypt)

> **In one sentence:** the first five projects explain the past and the present; this one estimates how much payment volume to expect over the next 12 months, tests the forecast on months the model never saw, and turns it into planning scenarios — with an honest view of how wrong it can be.

| | |
|---|---|
| **Tools** | Python (pandas, statsmodels, scikit-learn, matplotlib) · SQL Server |
| **Data** | Transaction extract `TPV_Forecasting.csv` (1,000,009 rows → 1,000,000 after de-duplication) aggregated to 45 monthly points, Jan 2023 → Sep 2026 |
| **Output** | Notebook (`TPV_Forecasting_Project.ipynb`, 53 cells) · `monthly_tpv_history.csv` · `tpv_forecast_next_12_months.csv` · `model_comparison.csv` |
| **Forecast** | Oct 2026 → Sep 2027: **EGP 635M** (+25% on the last 12 months, EGP 507M) |
| **Currency** | EGP (nominal) |

> **Source tags:** **[N]** = result in the notebook. **[S]** = supplementary check I ran while documenting, by re-running the notebook's logic on the raw data (Section 9).

---

## 1. Business Problem

A payments company needs to estimate expected payment volume so it can plan liquidity, operating capacity, costs, revenue and resources. If TPV forecasts are inaccurate, planning, budgeting and resource allocation become less efficient.

## 2. Objective

Build a model that forecasts payment volume for future periods, compare the forecast with actual results, and measure the model's accuracy — then express the forecast as scenarios that serve planning.

Two rules guide the work:
- The split is **by time, not random**, so no future information leaks into training.
- A complex model is not chosen because it looks professional: **it must beat a simple baseline on test data.**

## 3. Business Questions and Answers

| Question | Answer | Source |
|---|---|---|
| **What is the overall TPV trend?** | Up and to the right, but slowing. Monthly TPV grew from EGP 7.0M (Jan 2023) to 47.0M (Sep 2026), 6.7×. Average year-over-year growth: **100.5% (2024) → 72.8% (2025) → 44.8% (2026)**. | [N] |
| **Are there seasonal or cyclical patterns?** | Yes. The seasonal index (1.00 = trend) shows a **March peak of 1.19**, a mild bump in June (1.06) and dips in **February, July and August (0.94)**. Day-of-week differences are small (average daily TPV EGP 807K–850K). The March cause cannot be proven: only three Marches, and the data is synthetic. | [N] |
| **How accurate are forecasts on unseen data?** | On the 12 held-out months (Oct 2025 → Sep 2026): **Holt-Winters WAPE ≈ 4%** against **18.3%** for the best simple baseline (−78% error). In 19 rolling 3-month backtests: 5.7% vs 9.4% for naive. For the **full 12-month horizon, expect 7–9%** (Section 9). | [N] + [S] |
| **Do TPV patterns differ by sector or channel?** | **By channel / card scheme, yes in size and speed, not in direction** (table below). Sector is not in the notebook. | [N] |
| **How does the forecast change in high- and low-growth scenarios?** | Base **635M** · Low **600M (−5.6%)** · High **670M (+5.6%)**: a gradual ±10% tilt reaching its full size in month 12 — a planning assumption, not a model output. | [N] |
| **What is the effect of a change in active merchants?** | A 5% change in the merchant base moves 12-month TPV by about **2.8%** (the change builds up over the year): flat 613M · −5% 596M · +5% 630M · +10% 647M. | [N] |

### Channel and card scheme (last 12 months) [N]

| Channel | TPV (M) | Share | YoY | | Card scheme | TPV (M) | Share | YoY |
|---|---:|---:|---:|---|---|---:|---:|---:|
| POS | 260.9 | 51.4% | +41.7% | | Visa | 171.9 | 33.9% | +41.2% |
| E‑commerce | 142.0 | 28.0% | +50.9% | | Meeza | 124.9 | 24.6% | +58.2% |
| Mobile App | 67.1 | 13.2% | +61.8% | | Mastercard | 122.9 | 24.2% | +40.1% |
| Payment Link | 37.1 | 7.3% | +53.8% | | Mobile Wallet | 87.4 | 17.2% | +57.7% |

*The notebook's `Card_Scheme` column is `Payment_Method` in Projects 1–5 (it includes Mobile Wallet, which is not a card scheme).*

![Channel and scheme](images/05_channel_and_scheme.png)

## 4. Data

### 4.1 From SQL Server
The TPV definition comes from the SQL view below: **approved transactions only, aggregated by month**. The notebook loads the transaction-level extract (`TPV_Forecasting.csv`, no header row) and recomputes the same aggregation, so it can also build daily, weekly and per-channel series.

```sql
CREATE OR ALTER VIEW dbo.vw_Project_TPV_Forecasting AS
SELECT
    DATEFROMPARTS(YEAR(Transaction_Date), MONTH(Transaction_Date), 1) AS Transaction_Month,
    COUNT(*)                       AS Approved_Transaction_Count,
    SUM(Amount)                    AS Monthly_TPV,
    AVG(Amount)                    AS Average_Transaction_Value,
    COUNT(DISTINCT [Merchant_ID])  AS Active_Merchants
FROM dbo.vw_Transactions
WHERE Status = 'Approved' AND Transaction_Date IS NOT NULL
GROUP BY DATEFROMPARTS(YEAR(Transaction_Date), MONTH(Transaction_Date), 1);
GO
```

### 4.2 Quality checks and cleaning [N]

| Check | Result | Action |
|---|---|---|
| Rows loaded | 1,000,009 | — |
| Duplicate `Transaction_ID` | 9 (same transaction; `Card_Type` missing in one copy) | Keep the copy that has `Card_Type` → 1,000,000 |
| Currency | EGP only | None |
| Negative amounts | Only on `Refunded` rows | Excluded (TPV = approved) |
| Missing `Amount` | 226 | All on refunded rows (19,954 refunded vs 19,728 negative amounts); no effect on TPV |
| Status mix | Approved 905,078 · Declined 74,968 · Refunded 19,954 | — |
| Missing days / months | 0 / 0 (1,369 days, 45 months) | — |
| Abnormal days (±3σ of 30-day rolling mean) | 3 of 1,369 | Kept |
| Top 0.1% of transactions | 1.2% of TPV (99.9th percentile EGP 12,102) | Kept (real payments) |

### 4.3 Monthly series
`TPV`, `Txn_Count`, `Avg_Txn_Value`, `Active_Merchants` (merchants with ≥1 approved transaction in the month) and `TPV_per_Merchant`. Total TPV = **EGP 1,120M**.

![Trend](images/01_monthly_tpv_trend.png)

## 5. Methodology

```mermaid
flowchart LR
    A[SQL Server<br/>transactions] --> B[Clean<br/>de-duplicate, approved only]
    B --> C[Aggregate<br/>day / week / month]
    C --> D[Explore<br/>trend, seasonality, segments]
    D --> E[Time split<br/>train 33m / test 12m]
    E --> F[Baselines + models<br/>8 compared]
    F --> G[Rolling backtest]
    G --> H[Forecast + scenarios]
```

1. **Explore:** trend and year-over-year growth, seasonal index (ratio to a 12-month centred average), additive decomposition, weekday pattern, merchants vs ticket size vs TPV per merchant.
2. **Split by time:** train Jan 2023 → Sep 2025 (33 months), test Oct 2025 → Sep 2026 (12 months).
3. **Baselines:** naive (last month), seasonal naive (same month last year), seasonal naive × last year's growth.
4. **Models:** linear trend + month dummies · Holt-Winters (additive) · Holt-Winters (damped trend) · driver-based (**TPV = active merchants × TPV per merchant**) · bottom-up (sum of one Holt-Winters model per channel). Deep learning and complex models were deliberately not tried: 33 training months would overfit.
5. **Metrics:** MAE, RMSE and **WAPE** (total absolute error ÷ total actual TPV: "we are off by X% of volume").
6. **Champion rule:** prefer the simpler model unless a more complex one is better by more than 1 percentage point of WAPE.
7. **Rolling backtest:** 19 re-fits, 3-month horizon, at least two years of history each time.
8. **Final forecast:** re-fit on all 45 months, forecast 12 months, with an approximate 80% range of **±1.28 × test RMSE**.
9. **Scenarios:** growth tilt (±10% by month 12) and merchant-base paths using the driver model.

![Seasonality](images/02_seasonal_index.png)

## 6. Model Comparison on the Test Period [N]

| Model | MAE (M) | RMSE (M) | WAPE |
|---|---:|---:|---:|
| Bottom-up by channel (HW) | 1.55 | 2.01 | **3.7%** |
| **Holt-Winters (champion)** | 1.71 | 2.16 | **4.1%** |
| Driver-based (merchants × TPV per merchant) | 1.99 | 2.30 | 4.7% |
| Holt-Winters (damped) | 2.10 | 2.71 | 5.0% |
| Linear trend + month | 3.19 | 3.66 | 7.5% |
| Naive (last value) | 7.73 | 8.62 | 18.3% |
| Seasonal naive × growth | 9.00 | 10.05 | 21.3% |
| Seasonal naive | 13.61 | 13.72 | 32.2% |

- Every time-series model beats all three baselines by a wide margin.
- The linear model is clearly worse: it assumes a straight line while growth is slowing.
- Bottom-up scores slightly better (<0.5 pp) but needs four models instead of one; with 12 test months the gap is within noise, so the **simpler Holt-Winters on total TPV is the champion**.

![Forecast vs actual](images/06_forecast_vs_actual_test.png)

**Month by month (champion):** errors range from −10.5% (March 2026, under-forecast: the peak is larger than the model expects) to +5.3% (June 2026); 8 of 12 months are within ±4%.

![Error by month](images/07_error_by_month.png)

## 7. Forecast: Oct 2026 – Sep 2027 [N]

| Month | Forecast (M) | Lower 80% | Upper 80% |
|---|---:|---:|---:|
| Oct 2026 | 47.5 | 44.7 | 50.3 |
| Nov 2026 | 48.8 | 46.0 | 51.5 |
| Dec 2026 | 50.1 | 47.4 | 52.9 |
| Jan 2027 | 51.0 | 48.3 | 53.8 |
| Feb 2027 | 50.1 | 47.3 | 52.9 |
| **Mar 2027** | **56.5** | 53.7 | 59.2 |
| Apr 2027 | 54.0 | 51.3 | 56.8 |
| May 2027 | 55.4 | 52.6 | 58.1 |
| Jun 2027 | 55.3 | 52.5 | 58.0 |
| Jul 2027 | 54.2 | 51.4 | 56.9 |
| Aug 2027 | 55.3 | 52.5 | 58.0 |
| Sep 2027 | 56.9 | 54.1 | 59.6 |
| **12 months** | **635** | | |

> The 80% range is a constant ±EGP 2.8M, taken from the model's error on the test set. It is **too narrow for a 12-month horizon** (Section 9).

![Final forecast](images/08_final_forecast.png)

### Scenarios [N]

| Growth scenario | 12M TPV (M) | vs base |
|---|---:|---:|
| Low (−10% by month 12) | 600 | −5.6% |
| **Base** | **635** | — |
| High (+10% by month 12) | 670 | +5.6% |

| Merchant-base scenario | Merchants at Sep 2027 | 12M TPV (M) | vs flat |
|---|---:|---:|---:|
| Flat | 891 | 613 | — |
| −5% | 846 | 596 | −2.8% |
| +5% | 936 | 630 | +2.8% |
| +10% | 980 | 647 | +5.5% |

*Net merchant additions in the last 12 months: 31. The merchant scenarios use the driver model, so their "flat" case (613M) is a different baseline from the headline base (635M).*

![Scenarios](images/09_growth_scenarios.png)

## 8. Key Findings

1. **TPV has grown 6.7× in 45 months, but the growth rate falls every year** (100% → 73% → 45%). The forecast reflects that: +25% for the next 12 months.
2. **A simple, explainable model is enough.** Holt-Winters beats the best baseline by 78% on unseen months; forecasting each channel separately gives no clear gain.
3. **Seasonality is real in the data but short:** a March peak (+19%) and dips in February, July and August, from three years of history.
4. **The merchant base has levelled off at about 900** (437 → 891; last six months 896, 902, 904, 904, 905, 891). Growth now comes mainly from higher TPV per merchant (EGP 16.0K → 52.8K a month). A forecast that extrapolates the past may overstate growth if the base stays flat.
5. **Plan with a range:** about 5–7% average error one to three months ahead, and 7–9% over the full year.

## 9. Reliability Checks (supplementary) [S]

I re-ran the notebook's models on the raw transaction data (statsmodels 0.15).

| Check | Result |
|---|---|
| Baselines and linear model | **Identical** to the notebook (WAPE 18.30 / 32.20 / 21.30 / 7.54) |
| Holt-Winters variants | Close, not identical: HW 3.7% (notebook 4.1%) · damped 3.5% (5.0%) · driver 4.6% (4.7%) · bottom-up 4.2% (3.7%). Forecast total 625M (635M). The fitted smoothing parameters vary with the library version, so **differences below about 1 pp between these models are noise**. |
| Rolling 3-month backtest | HW 5.7% · damped 5.5% · naive 9.4% — matches the notebook |
| **Rolling 12-month backtest** (10 re-fits) | **HW 8.1% · damped 7.0% · multiplicative HW 5.4%** · seasonal naive × growth 18.7% · naive 21.2% |
| **Error by horizon** | Mean absolute error 6.4% at month 1, 8–10% for months 4–10 |
| **Coverage of the ±EGP 2.8M band** | **56%** of 12-month backtest errors (nominal 80%) |
| 80th percentile of absolute % error | 12.1% (months 1–3: 10.9%; months 4–12: 12.7%) |
| Anomalous day 2025‑09‑26 | EGP 1.53M vs 1.1–1.3M on neighbouring days, with no single large payment (the largest is EGP 27K); it moves September 2025 by about 1% |

![Error by horizon](images/supp_01_error_by_horizon.png)

**What this means.** The ranking against the baselines is robust (Holt-Winters is far better than any baseline on every test I ran), but **the ±5.5% range is too tight for a year-ahead plan**; a range of roughly **±11–13%** is closer to what the model's history supports. The champion choice between additive, damped and multiplicative Holt-Winters is **not settled**: the single 12-month test favours additive, the 12-month rolling test favours multiplicative (the additive model under-forecasts the March peak as volume grows). Reasonable next steps: compare these three on rolling origins and report a horizon-dependent range.

## 10. Recommendations *(from the notebook, with the range refinement)*

1. **Budget on the base forecast (635M); commit liquidity and costs against the low case (600M).** Plan for the downside, aim for the base.
2. **Re-fit every month and track WAPE;** investigate if it exceeds about 8% (rolling 3-month WAPE is 5.7%).
3. **Show a horizon-dependent range** — about ±11% for the next quarter and ±13% beyond (Section 9), instead of a constant ±5.5%.
4. **Add known events** (campaigns, holidays, price changes) as inputs once real data is available.
5. **Track merchant onboarding and churn separately** — the biggest lever the business controls (Projects 4 and 5): the merchant scenarios show ±2.8% of TPV for ±5% of merchants.

## 11. Limitations

1. **Synthetic data** — patterns such as the March peak cannot be confirmed as real-world effects (e.g., Ramadan).
2. **Only 45 months and three occurrences of each calendar month:** seasonal estimates are uncertain.
3. Several models were compared on the same 12-month test set, so the winning score is slightly optimistic; the rolling backtests are the more cautious estimate.
4. **Nominal EGP:** inflation and currency changes inflate growth; part of the TPV-per-merchant growth may be price.
5. The scenario adjustments (±10%, merchant paths) are planning assumptions, not model outputs.
6. External events (pricing changes, products, regulation, macro shocks) are not modelled.
7. The uncertainty range is constant over the horizon (Section 9).

## 12. Skills Demonstrated
Time-series forecasting with honest validation (time split, baselines, rolling backtest) · Model selection by a stated rule · Driver-based and bottom-up forecasting · Scenario design with declared assumptions · Communicating uncertainty and limits.
