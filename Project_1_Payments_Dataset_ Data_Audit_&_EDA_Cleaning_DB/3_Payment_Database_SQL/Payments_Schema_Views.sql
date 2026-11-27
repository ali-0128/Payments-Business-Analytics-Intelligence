/* =====================================================
   1) BASE VIEWS
   ===================================================== */

CREATE OR ALTER VIEW dbo.vw_Merchants AS
SELECT
    [Merchant_ID],
    Merchant_Type,
    Industry,
    Segment,
    City,
    TRY_CONVERT(date, Onboarding_Date) AS Onboarding_Date,
    TRY_CONVERT(date, [Activation_Date]) AS Activation_Date,
    Status,
    Primary_Channel,
    Acquisition_Channel,
    Risk_Level_RF AS Risk_Level
FROM dbo.merchants;
GO


CREATE OR ALTER VIEW dbo.vw_Onboarding AS
SELECT
    [Onboarding_ID],
    [Merchant_ID],
    TRY_CONVERT(date, [Start_Date]) AS Start_Date,
    TRY_CONVERT(date, [End_Date]) AS End_Date,
    Status,
    [Documents_Status],
    [Compliance_Status],
    [Days_In_Process],
    Owner,
    [SLA_Status]
FROM dbo.onboarding;
GO


CREATE OR ALTER VIEW dbo.vw_Pricing AS
SELECT
    [Pricing_ID],
    [Merchant_ID],
    Segment,
    [Pricing_Type],
    [MDR],
    [Fixed_Fee_EGP],
    [Refund_Fee_EGP],
    [Chargeback_Fee_EGP],
    TRY_CONVERT(date, [Effective_Date]) AS Effective_Date
FROM dbo.pricing;
GO


CREATE OR ALTER VIEW dbo.vw_Revenue AS
SELECT
    [Merchant_ID],
    TPV,
    [Take_Rate],
    [Transaction_Revenue],
    [Other_Revenue],
    [Total_Revenue],
    [Direct_Cost],
    [Gross_Profit],
    [Gross_Margin]
FROM dbo.revenue;
GO


CREATE OR ALTER VIEW dbo.vw_Sales AS
SELECT
    [Prospect_ID],
    Prospect_Name,
    TRY_CONVERT(date, [Created_Date]) AS Created_Date,
    City,
    Industry,
    Segment,
    Stage,
    [Probability],
    Expected_TPV,
    [Weighted_TPV],
    TRY_CONVERT(date, [Close_Date]) AS Close_Date,
    [Sales_Owner]
FROM dbo.sales;
GO


CREATE OR ALTER VIEW dbo.vw_Terminals AS
SELECT
    [Terminal_ID],
    [Merchant_ID],
    Model,
    Terminal_Type,
    City,
    TRY_CONVERT(date, [Installation_Date]) AS Installation_Date,
    Status,
    [Uptime] AS Uptime_Pct,
    [Technical_Incidents],
    [Failed_Transactions],
    Monthly_TPV
FROM dbo.terminal;
GO


CREATE OR ALTER VIEW dbo.vw_Transactions AS
SELECT
    [Transaction_ID],
    [Merchant_ID],
    TRY_CONVERT(date, [Transaction_Date]) AS Transaction_Date,
    TRY_CONVERT(time(0), [Transaction_Time]) AS Transaction_Time,
    Channel,
    [Payment_Method],
    Amount,
    Status,
    [Decline_Reason],
    Currency,
    [Card_Type],
    [Transaction_Type]
FROM dbo.[transaction];
GO


CREATE OR ALTER VIEW dbo.vw_Budget AS
SELECT
    TRY_CONVERT(date, [Month] + '-01') AS Budget_Month,
    Department,
    Budget,
    Actual,
    Variance,
    [Variance] AS Variance_Pct,
    Status
FROM dbo.budget;
GO


-- Project 1 — Payments Performance & Profitability
CREATE OR ALTER VIEW dbo.vw_Project_Performance_Monthly AS
SELECT
    DATEFROMPARTS(
        YEAR(Transaction_Date),
        MONTH(Transaction_Date),
        1
    ) AS Transaction_Month,

    Channel,
    [Payment_Method],
    Status,

    COUNT(*) AS Transaction_Count,
    SUM(Amount) AS Total_Transaction_Amount,
    AVG(Amount) AS Average_Transaction_Amount

FROM dbo.vw_Transactions
WHERE Transaction_Date IS NOT NULL
GROUP BY
    DATEFROMPARTS(
        YEAR(Transaction_Date),
        MONTH(Transaction_Date),
        1
    ),
    Channel,
    [Payment_Method],
    Status;
GO

-- Project 2 — Transaction Decline Analysis & Revenue Recovery
CREATE OR ALTER VIEW dbo.vw_Project_Declined_Transactions AS
SELECT
    [Transaction_ID],
    [Merchant_ID],
    Transaction_Date,
    Transaction_Time,
    Channel,
    [Payment_Method],
    Amount,
    [Decline_Reason],
    [Card_Type],
    [Transaction_Type]
FROM dbo.vw_Transactions
WHERE Status = 'Declined';
GO

---وView ثانية للتحليل التجميعي:
CREATE OR ALTER VIEW dbo.vw_Project_Decline_Summary AS
SELECT
    DATEFROMPARTS(
        YEAR(Transaction_Date),
        MONTH(Transaction_Date),
        1
    ) AS Transaction_Month,

    Channel,
    [Payment_Method],
    [Decline_Reason],

    COUNT(*) AS Declined_Transactions,
    SUM(Amount) AS Declined_Amount,
    AVG(Amount) AS Average_Declined_Amount

FROM dbo.vw_Project_Declined_Transactions
WHERE Transaction_Date IS NOT NULL
GROUP BY
    DATEFROMPARTS(
        YEAR(Transaction_Date),
        MONTH(Transaction_Date),
        1
    ),
    Channel,
    [Payment_Method],
    [Decline_Reason];
GO

select * from vw_Project_Declined_Transactions;
select * from vw_Project_Decline_Summary; 
select * from vw_Merchants;

-- Project 3 — Merchant Churn & Retention Analytics
CREATE OR ALTER VIEW dbo.vw_Project_Merchant_Churn AS
WITH Transaction_Summary AS(
    SELECT
        [Merchant_ID],
        COUNT(*) AS Total_Transactions,
        SUM(CASE WHEN Status = 'Approved' THEN 1 ELSE 0 END) AS Approved_Transactions,
        SUM(CASE WHEN Status = 'Declined' THEN 1 ELSE 0 END) AS Declined_Transactions,
        SUM(CASE WHEN Status = 'Approved' THEN Amount ELSE 0 END) AS Approved_TPV,
        MAX(Transaction_Date) AS Last_Transaction_Date
    FROM dbo.vw_Transactions
    GROUP BY [Merchant_ID]),

Terminal_Summary AS(
    SELECT
        [Merchant_ID],
        COUNT(*) AS Total_Terminals,
        SUM(CASE WHEN Status = 'Active' THEN 1 ELSE 0 END) AS Active_Terminals,
        AVG(Uptime_Pct) AS Average_Uptime,
        SUM([Technical_Incidents]) AS Total_Technical_Incidents,
        SUM([Failed_Transactions]) AS Total_Failed_Transactions
    FROM dbo.vw_Terminals
    GROUP BY [Merchant_ID])

SELECT
    M.[Merchant_ID],
    M.Merchant_Type,
    M.Industry,
    M.Segment,
    M.City,
    M.Onboarding_Date,
    M.Activation_Date,
    M.Status AS Merchant_Status,
    M.Primary_Channel,
    M.Acquisition_Channel,
    M.Risk_Level,

    R.TPV,
    R.[Total_Revenue],
    R.[Gross_Profit],
    R.[Gross_Margin],

    T.Total_Transactions,
    T.Approved_Transactions,
    T.Declined_Transactions,
    T.Approved_TPV,
    T.Last_Transaction_Date,

    DATEDIFF(DAY, T.Last_Transaction_Date, CAST(GETDATE() AS date)) AS Days_Since_Last_Transaction,

    D.Total_Terminals,
    D.Active_Terminals,
    D.Average_Uptime,
    D.Total_Technical_Incidents,
    D.Total_Failed_Transactions

FROM dbo.vw_Merchants M
LEFT JOIN dbo.vw_Revenue R ON M.[Merchant_ID] = R.[Merchant_ID]
LEFT JOIN Transaction_Summary T ON M.[Merchant_ID] = T.[Merchant_ID]
LEFT JOIN Terminal_Summary D ON M.[Merchant_ID] = D.[Merchant_ID];
GO

SELECT * FROM vw_Project_Merchant_Churn;
SELECT * FROM vw_Onboarding;


-- Project 4 — Merchant Growth & Revenue Expansion
-- Sales Pipeline 
CREATE OR ALTER VIEW dbo.vw_Project_Growth_Sales AS
SELECT
    [Prospect_ID],
    Prospect_Name,
    Created_Date,
    Close_Date,
    City,
    Industry,
    Segment,
    Stage,
    [Probability],
    Expected_TPV,
    [Weighted_TPV],
    [Sales_Owner],
    DATEDIFF(DAY, Created_Date, Close_Date) AS Sales_Cycle_Days,
    CASE Stage WHEN 'Qualification' THEN 1 WHEN 'Proposal Sent' THEN 2
    WHEN 'Negotiation' THEN 3 WHEN 'Closed Won' THEN 4 WHEN 'Closed Lost' THEN 5 END AS Stage_Order
FROM dbo.vw_Sales;
GO


-- Merchant Growth 
CREATE OR ALTER VIEW dbo.vw_Project_Merchant_Growth AS
SELECT
    M.[Merchant_ID],
    M.Merchant_Type,
    M.Industry,
    M.Segment,
    M.City,
    M.Onboarding_Date,
    M.Activation_Date,
    M.Status AS Merchant_Status,
    M.Acquisition_Channel,
    -- Merchant_Growth
    DATEDIFF(DAY, Onboarding_Date, Activation_Date) AS Days_To_Activate,
    CASE WHEN Activation_Date IS NULL THEN 0 ELSE 1 END AS Is_Activated,

    R.TPV,
    R.[Total_Revenue],
    R.[Gross_Profit],
    R.[Gross_Margin],

    COUNT(T.[Transaction_ID]) AS Transaction_Count,
    SUM(CASE WHEN T.Status = 'Approved' THEN T.Amount ELSE 0 END) AS Approved_TPV
FROM dbo.vw_Merchants M
LEFT JOIN dbo.vw_Revenue R ON M.[Merchant_ID] = R.[Merchant_ID]
LEFT JOIN dbo.vw_Transactions T ON M.[Merchant_ID] = T.[Merchant_ID]
GROUP BY
    M.[Merchant_ID],
    M.Merchant_Type,
    M.Industry,
    M.Segment,
    M.City,
    M.Onboarding_Date,
    M.Activation_Date,
    M.Status,
    M.Acquisition_Channel,
    R.TPV,
    R.[Total_Revenue],
    R.[Gross_Profit],
    R.[Gross_Margin];
GO

SELECT * FROM vw_Project_Growth_Sales;
SELECT * FROM vw_Project_Merchant_Growth;


-- Project 5 — TPV Forecasting & Business Planning
CREATE OR ALTER VIEW dbo.vw_Project_TPV_Forecasting AS
SELECT
    DATEFROMPARTS(YEAR(Transaction_Date), MONTH(Transaction_Date), 1) AS Transaction_Month,
    COUNT(*) AS Approved_Transaction_Count,
    SUM(Amount) AS Monthly_TPV,
    AVG(Amount) AS Average_Transaction_Value,
    COUNT(DISTINCT [Merchant_ID]) AS Active_Merchants
FROM dbo.vw_Transactions
WHERE Status = 'Approved' AND Transaction_Date IS NOT NULL
GROUP BY DATEFROMPARTS(YEAR(Transaction_Date), MONTH(Transaction_Date), 1);
GO

select * from vw_Transactions;



-- 1. Check row count
SELECT COUNT(*) AS Total_Rows
FROM dbo.vw_Transactions;


-- 2. Check distinct Transaction IDs
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT [Transaction ID]) AS Distinct_Transaction_IDs
FROM dbo.vw_Transactions;


-- 3. Check invalid transaction dates
SELECT COUNT(*) AS Invalid_Dates
FROM dbo.vw_Transactions
WHERE Transaction_Date IS NULL;


-- 4. Check missing Decline Reason for declined transactions
SELECT COUNT(*) AS Missing_Decline_Reasons
FROM dbo.vw_Transactions
WHERE Status = 'Declined'
  AND [Decline Reason] IS NULL;


-- 5. Check Merchant View grain
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT [Merchant ID]) AS Distinct_Merchants
FROM dbo.vw_Project_Merchant_Churn;


-- 6. Check duplicate Merchant IDs in Merchant View
SELECT
    [Merchant ID],
    COUNT(*) AS ID_Count
FROM dbo.vw_Project_Merchant_Churn
GROUP BY [Merchant ID]
HAVING COUNT(*) > 1;


-- 7. Check monthly Forecasting output
SELECT *
FROM dbo.vw_Project_TPV_Forecasting
ORDER BY Transaction_Month;