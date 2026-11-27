# Payments Business Analytics & Intelligence

## Data Dictionary

**Dataset type:** Synthetic / portfolio case-study dataset 

---

## 1. Dataset inventory

| Table | Available file | Rows | Columns | Grain | Primary key / candidate key |
|---|---:|---:|---:|---|---|
| Merchants | Yes | 1,200 | 11 | One row per merchant | `Merchant ID` |
| Onboarding | Yes | 1,200 | 10 | One row per onboarding case | `Onboarding ID` |
| Pricing | Yes | 1,200 | 9 | One row per merchant pricing record | `Pricing ID` |
| Revenue | Yes | 1,200 | 9 | One row per merchant financial summary | `Merchant ID` |
| Sales | Yes | 300 | 12 | One row per sales prospect/opportunity | `Prospect ID` |
| Terminal | Yes | 1,328 | 11 | One row per POS terminal | `Terminal ID` |
| Transaction | Yes | 1,002,000 | 12 | One row per payment transaction | `Transaction ID` |
| Budget | Yes | 225 | 7 | One row per department per month | Composite: `Month` + `Department` |


## 2. Table definitions

### 2.1 Merchants — merchant master

**Business purpose:** Master record describing each merchant using the payment company's services.  
**Grain:** One record per merchant.

| Column | Meaning | type | Key / notes |
|---|---|---|---|
| `Merchant ID` | Unique merchant identifier | Text | PK; referenced by merchant-level tables |
| `Merchant_Type` | Payment operating model, e.g. POS, Online, Omnichannel | Text/category | Standardize labels |
| `Industry` | Merchant's economic sector | Text/category | Standardize case and whitespace |
| `Segment` | Commercial size segment, e.g. Micro, SMB, Enterprise | Text/category | Shared with Pricing and Sales |
| `City` | Merchant operating city | Text/category | Standardize spelling/case |
| `Onboarding_Date` | Date merchant registration began | Date | Must not be after activation |
| `Activation Date` | Date merchant became enabled to use the service | Date, nullable | Blank may be valid for non-activated merchants |
| `Status` | Current merchant state: Active, Churned, Suspended | Text/category | Current-state field, not historical status |
| `Primary_Channel` | Main payment channel used by merchant | Text/category | Distinct from acquisition channel |
| `Acquisition_Channel` | Channel through which company acquired merchant | Text/category | e.g. Digital Marketing, Direct Sales |
| `Risk_Level-RF` | Merchant risk classification | Text/category | Rename to `Risk_Level` in curated layer if desired |

### 2.2 Onboarding — merchant onboarding workflow

**Business purpose:** Tracks registration, document review and compliance before a merchant is ready to transact.  
**Grain:** One onboarding case per row.

| Column | Meaning | type | Key / notes |
|---|---|---|---|
| `Onboarding ID` | Unique onboarding case identifier | Text | PK |
| `Merchant ID` | Merchant associated with the case | Text | FK to Merchants |
| `Start Date` | Date onboarding work began | Date | Required |
| `End Date` | Date onboarding was completed/closed | Date, nullable | Blank is expected for open cases |
| `Status` | Workflow state, e.g. Completed, Pending, In Progress, Rejected | Text/category | Do not infer from other status fields |
| `Documents Status` | Document review state | Text/category | e.g. Approved, Pending, Rejected |
| `Compliance Status` | Compliance review state | Text/category | e.g. Cleared, Flagged, Pending |
| `Days In Process` | Recorded processing duration in days | Whole number | Validate against dates and business definition |
| `Owner` | Employee responsible for the case | Text/category | Operational owner |
| `SLA Status` | Whether target service time was met | Text/category | e.g. Met, Breached |

### 2.3 Pricing — merchant pricing terms

**Business purpose:** Holds fees and commercial pricing terms applied to merchants.  
**Grain:** One pricing record per merchant in the supplied data; effective-dated history is not demonstrated.

| Column | Meaning | type | Key / notes |
|---|---|---|---|
| `Pricing ID` | Unique pricing record identifier | Text | PK |
| `Merchant ID` | Merchant assigned to the pricing record | Text | FK to Merchants |
| `Segment` | Merchant commercial segment | Text/category | Should agree with merchant master at the relevant effective date |
| `Pricing Type` | Pricing model, e.g. Flat Rate, Standard Tier, Custom | Text/category | Standardize labels |
| `MDR %` | Merchant Discount Rate | Decimal percentage | Confirm whether stored as 1.8 meaning 1.8% |
| `Fixed Fee EGP` | Fixed fee in EGP | Decimal/currency | Confirm fee application unit/frequency |
| `Refund Fee EGP` | Fee associated with a refund | Decimal/currency | Confirm fee application rule |
| `Chargeback Fee EGP` | Fee associated with a chargeback | Decimal/currency | Confirm fee application rule |
| `Effective Date` | Date pricing terms become effective | Date | Required for historical pricing logic |

### 2.4 Revenue — merchant financial summary

**Business purpose:** Connects payment volume to revenue, direct costs and gross profitability.  
**Grain:** One financial summary row per merchant; reporting period is not present in the supplied schema.

| Column | Meaning | type | Key / notes |
|---|---|---|---|
| `Merchant ID` | Merchant identifier | Text | PK and FK to Merchants |
| `TPV` | Total Payment Volume | Decimal/currency | Confirm scope and reporting period |
| `Take Rate %` | Transaction revenue divided by TPV, under the observed data definition | Decimal percentage | Zero TPV requires special handling |
| `Transaction Revenue` | Revenue generated from payment transactions | Decimal/currency | Financial component |
| `Other Revenue` | Other merchant-related revenue | Decimal/currency | Financial component |
| `Total Revenue` | Total revenue | Decimal/currency | Expected to equal Transaction Revenue + Other Revenue, subject to rounding |
| `Direct Cost` | Direct cost of providing payment services | Decimal/currency | Used in gross profit |
| `Gross Profit` | Revenue less direct costs | Decimal/currency | Expected = Total Revenue − Direct Cost |
| `Gross Margin %` | Gross profit as a percentage of total revenue | Decimal percentage | Undefined when Total Revenue is zero |

### 2.5 Sales — sales pipeline

**Business purpose:** Tracks prospective merchants and expected payment volume through the sales funnel.  
**Grain:** One row per prospect/opportunity.

| Column | Meaning | type | Key / notes |
|---|---|---|---|
| `Prospect ID` | Unique sales prospect identifier | Text | PK |
| `Prospect_Name` | Prospect business/customer name | Text | Potentially sensitive in real data; synthetic in this case |
| `Created Date` | Date opportunity was created | Date | Required |
| `City` | Prospect city | Text/category | Standardize |
| `Industry` | Prospect sector | Text/category | Standardize against merchant taxonomy |
| `Segment` | Prospect commercial segment | Text/category | Standardize |
| `Stage` | Current sales pipeline stage | Text/category | e.g. Qualification, Proposal Sent, Negotiation, Closed Won, Closed Lost |
| `Probability %` | Estimated probability of winning | Whole number / percentage | Validate 0–100 |
| `Expected_TPV` | Expected payment volume if won | Decimal/currency | Forecast input, not actual TPV |
| `Weighted TPV` | Expected TPV weighted by probability | Decimal/currency | Expected_TPV × Probability % |
| `Close Date` | Actual/expected close date, when populated | Date, nullable by business meaning | Must not precede Created Date |
| `Sales Owner` | Employee responsible for opportunity | Text/category | Sales accountability |

### 2.6 Terminal — POS device and technical performance (specification only)

**Business purpose:** Describes POS devices deployed to merchants and the operational reliability that may affect payment acceptance.  
**Grain:** One row per POS terminal.  

| Column  | Meaning | type | Key / notes |
|---|---|---|---|
| `Terminal ID` | Unique terminal identifier | Text | PK |
| `Merchant ID` | Merchant associated with terminal | Text | FK to Merchants |
| `Model` | Terminal model | Text/category | Standardize model names |
| `Terminal_Type` | Device type, e.g. Smart POS, Countertop | Text/category | Standardize |
| `City` | Terminal installation city | Text/category | Compare with merchant city; may legitimately differ |
| `Installation Date` | Date terminal was installed | Date | Required |
| `Status` | Terminal state, e.g. Active, Inactive | Text/category | Current state |
| `Uptime_%` | Percentage of time terminal was available | Decimal percentage | Validate range and scale |
| `Technical Incidents` | Count of recorded technical incidents | Whole number | Non-negative |
| `Failed_Transactions` | Number of failed transactions attributed to terminal | Whole number | Confirm definition and period |
| `Monthly_TPV` | Monthly payment volume associated with terminal | Decimal/currency | Reporting month is not explicit in listed fields |

### 2.7 Transaction — payment transaction fact

**Business purpose:** Detailed transaction-level record for payment acceptance, declines and refunds.  
**Grain:** One row per transaction event. The supplied file contains repeated transaction identifiers that must be resolved before treating the ID as a valid PK.

| Column | Meaning | type | Key / notes |
|---|---|---|---|
| `Transaction ID` | Unique transaction identifier | Text | Intended PK; currently has 2,000 repeated ID occurrences |
| `Merchant ID` | Merchant that processed the transaction | Text | FK to Merchants |
| `Transaction Date` | Transaction calendar date | Date | Required |
| `Transaction Time` | Transaction time | Time | Required |
| `Channel` | Payment channel, e.g. POS, E-commerce, Mobile App, Payment Link | Text/category | Standardize |
| `Payment Method` | Payment method/network, e.g. Visa, Mastercard, Meeza, Mobile Wallet | Text/category | Standardize |
| `Amount` | Transaction amount | Decimal/currency | Negative values correspond to Refund rows in supplied data |
| `Status` | Transaction result: Approved, Declined, Refunded | Text/category | Define denominators carefully |
| `Decline Reason` | Reason recorded for a declined transaction | Text, nullable | Expected blank for non-declined rows |
| `Currency` | Transaction currency | Text/category | All supplied rows are EGP |
| `Card Type` | Debit, Credit, Prepaid classification | Text/category, nullable | Missing values exist |
| `Transaction Type` | Purchase or Refund | Text/category | Refund amount sign convention must be retained/documented |

### 2.8 Budget — departmental budget versus actual

**Business purpose:** Compares planned and actual financial values by department and month.  
**Grain:** One row per department per month.  
**Candidate key:** (`Month`, `Department`).

| Column | Meaning | type | Key / notes |
|---|---|---|---|
| `Month` | Month the budget/actual belongs to | Month/date | Part of composite key |
| `Department` | Department accountable for the budget | Text/category | Part of composite key |
| `Budget` | Planned/approved amount | Decimal/currency | EGP assumed from case context; confirm source |
| `Actual` | Actual recorded amount | Decimal/currency | Same unit and period as Budget |
| `Variance` | Actual minus Budget in supplied data | Decimal/currency | Positive = over budget |
| `Variance %` | Variance divided by Budget × 100 | Decimal percentage | Supplied values follow this convention |
| `Status` | Budget classification | Text/category | Over Budget / Under Budget; verify zero variance handling |

## 3. Proposed relational structure

- `Merchants` is the merchant master/dimension.
- `Onboarding`, `Pricing`, `Revenue` and `Terminal` relate to `Merchants` through `Merchant ID`.
- `Transaction` relates to `Merchants` through `Merchant ID` and is the high-volume transaction fact.
- `Sales` is an independent prospect pipeline because prospects are not yet necessarily merchants.
- `Budget` is an independent department-month fact and should not be joined directly to merchant or transaction rows without a valid department/date allocation model.


## 4. Shared terminology

- **TPV:** Total Payment Volume — value of payment transactions processed within a defined scope.
- **MDR:** Merchant Discount Rate — merchant fee rate applied under the pricing agreement.
- **Take Rate:** Revenue divided by TPV, with the revenue component and scope explicitly defined.
- **Gross Profit:** Total Revenue − Direct Cost.
- **Gross Margin:** Gross Profit ÷ Total Revenue.
- **SLA:** Service Level Agreement — target time/quality commitment for onboarding or operations.
- **Pipeline:** Sales opportunities not yet necessarily converted into active merchants.
