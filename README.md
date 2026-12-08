# IKEA Customer Analytics: RFM Segmentation & Churn Dashboard

> **Understand customers. Drive revenue.**
> An end-to-end data analytics project: raw transaction data → SQL cleaning → Python RFM segmentation → interactive Power BI dashboard.

![Home](https://github.com/user-attachments/assets/a3a9addb-edb2-4e81-bf9f-2f1cc5078346)

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Business Problem](#business-problem)
3. [Objectives](#objectives)
4. [Dataset](#dataset)
5. [Tools & Technologies](#tools--technologies)
6. [Project Workflow](#project-workflow)
7. [Step-by-Step Implementation](#step-by-step-implementation)
8. [Dashboard Walkthrough](#dashboard-walkthrough)
9. [Key Metrics Glossary](#key-metrics-glossary)
10. [Key Insights](#key-insights)
11. [Business Recommendations](#business-recommendations)
12. [Repository Structure](#repository-structure)
13. [How to Run This Project](#how-to-run-this-project)
14. [Challenges & Learnings](#challenges--learnings)
15. [Future Improvements](#future-improvements)
16. [Acknowledgements](#acknowledgements)
17. [Author](#author)

---

## Project Overview

This project analyzes retail customer transactions to answer a simple question: **who are our best customers, who is slipping away, and where should the business act?**

Raw transactions were cleaned in **SQL Server**, enriched with **RFM (Recency, Frequency, Monetary)** scores and customer segments in **Python**, and visualized in a **3-page interactive Power BI dashboard** with navigation, slicers, bookmarks and conditional formatting.

| Metric | Value |
|---|---|
| Total Customers | 5,881 |
| Total Revenue | $17.4M |
| Churned % | 50.86% |
| Avg Customer Value | 2,954 |

---

## Business Problem

The business has a large base of customers but limited visibility into their behavior. Leadership needs to know:

- Which customers generate the most revenue?
- Which customers are at risk of leaving?
- How do revenue and churn change over time and across countries?
- Where should marketing and retention effort be focused?

Without segmentation, every customer is treated the same, so retention budgets are spread thin and high-value customers are not protected.

---

## Objectives

- Clean and combine raw transaction data into one reliable, analysis-ready dataset.
- Segment customers using **RFM analysis**.
- Measure **churn** and track it by month, quarter and year.
- Identify top segments and countries by revenue and customer value.
- Build an interactive dashboard that business users can explore without technical help.

---

## Dataset

- **Source:** [IKEA Gifting Dataset]
- **Size:** [add raw row count] rows before cleaning, [add cleaned row count] rows after cleaning
- **Period covered:** 2009 – 2011
- **Key columns:** `Invoice`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `Price`, `Customer_ID`, `Country`, `SourceSheet`

The data was supplied in more than one sheet or file, so the files were combined into a single table (tracked with the `SourceSheet` column) before cleaning.

---

## Tools & Technologies

| Stage | Tool |
|---|---|
| Database & cleaning | SQL Server Express, SQL Server Management Studio (SSMS) |
| Feature engineering | Python (Pandas, NumPy), Jupyter Notebook / Anaconda |
| Visualization | Power BI Desktop (DAX, Power Query) |
| Supporting | Microsoft Excel, Git & GitHub |

---

## Project Workflow

```
Raw Data (online)
      │
      ▼
SQL Server ── import, combine, clean
      │
      ▼
Python ────── RFM scores, segments, churn flag
      │
      ▼
Final dataset (CSV / Excel)
      │
      ▼
Power BI ──── data model, DAX measures, 3-page dashboard
      │
      ▼
Insights & recommendations
```

---

## Step-by-Step Implementation

### Step 1: Data Collection
- Downloaded the transaction dataset from [source].
- Reviewed the structure, column types and date range.
- Defined the business requirement (see [Business Problem](#business-problem)) before touching the data.

### Step 2: Database Setup and Import (SQL Server)
- Created a database in SQL Server and imported the raw files into staging tables.
- Checked row counts after import to confirm nothing was lost.
- Combined the 2009-2010 and 2010-2011 tables with `UNION ALL`, adding a `SourceSheet` column to track the origin.
- Standardized `InvoiceDate` using `TRY_CONVERT` with `COALESCE` to handle two date formats, and converted `Price` to `DECIMAL(10,2)`.
- Validated the conversion by counting total rows and rows where dates or prices failed to parse.
- Profiled the data for missing `Customer_ID`, zero or negative `Quantity`, missing descriptions and duplicate rows.
- Removed exact duplicates using `ROW_NUMBER() OVER (PARTITION BY ...)` and saved the result as `dbo.RetailedCleaned`.

### Step 3: Combining and Cleaning the Data (SQL)
Typical cleaning steps applied (edit to match your scripts):
- Combined the separate source tables into one table using `UNION ALL`, adding a `SourceSheet` column to track the origin.
- Removed rows with missing `Customer_ID`, since they cannot be tied to a customer.
- Removed duplicate rows.
- Removed cancelled invoices and invalid values (zero or negative `Quantity` or `Price`).
- Standardized data types for dates and numbers.
- Created a `Revenue` column (`Quantity × Price`).
- Validated the result with row counts and summary checks.

> Scripts: [`sql/`](sql/)

### Step 4: RFM Segmentation (Python)

- Filtered out rows with missing `Customer_ID` and non-positive `Quantity` (returns and cancellations).
- Set a snapshot date of 2011-12-10 to calculate Recency in days.
- Calculated Frequency as the number of distinct invoices and Monetary as the sum of `Quantity × Price`.
- Scored each measure from 1 to 5 using `pd.qcut` (Frequency is ranked first to handle ties).
- Defined **churn** as no purchase in the 90 days before the snapshot date (`Recency > 90`).
- Merged the RFM results back onto the transaction rows, added `Revenue` and `InvoiceMonth`, and exported the final dataset for Power BI.
  
- Connected Python to the cleaned data and loaded it with Pandas.
- Calculated per customer:
  - **Recency:** days since the last purchase (relative to a reference date)
  - **Frequency:** number of purchases
  - **Monetary:** total spend
- Converted each measure into a **score from 1 to 5** (5 is best; for recency, more recent means a higher score).
- Combined the scores to assign each customer to a segment:

| Segment | Meaning (edit to match your rules) |
|---|---|
| Champions | Bought recently, buy often, spend the most |
| Loyal | Buy regularly with good spend |
| At Risk | Used to buy often but have not bought recently |
| Needs Attention | Average recency and spend, low frequency |
| New | Recent first purchases, low frequency so far |
| Lost | Long inactive, low frequency and spend |

| Segment | Rule |
|---|---|
| Champions | R ≥ 4, F ≥ 4, M ≥ 4 |
| Loyal | R ≥ 3, F ≥ 3 (not Champions) |
| At Risk | R ≤ 2, F ≥ 3 |
| New | R ≥ 4, F ≤ 2 |
| Needs Attention | R = 3, F ≤ 2 |
| Lost | All remaining customers |

- Created the **`IsChurned`** flag: [add your definition, for example "no purchase in the last X days"].
- Exported the final dataset with R, F, M scores, segment and churn flag for Power BI.

> Notebook: [`python/rfm_analysis.ipynb`](python/rfm_analysis.ipynb)

### Step 5: Data Preparation for Power BI
- Loaded the final dataset into Power BI.
- Checked data types and created date fields (`Year`, `Quarter`, `Month`, `MonthShort`).
- Sorted month names correctly using a month-number column.

### Step 6: DAX Measures
Core measures used in the dashboard (edit to match your model):

```DAX
Total Customers = DISTINCTCOUNT(Sheet1[Customer_ID])

Total Revenue = SUM(Sheet1[Revenue])

Churned % =
DIVIDE(
    CALCULATE(DISTINCTCOUNT(Sheet1[Customer_ID]), Sheet1[IsChurned] = TRUE()),
    [Total Customers]
)

Avg Customer Value = DIVIDE([Total Revenue], [Total Customers])
```

### Step 7: Building the Dashboard (Power BI)
- Designed custom page backgrounds with white card panels in a consistent navy and yellow IKEA theme.
- Built KPI cards, bar, column, stacked column and line charts, and a matrix table.
- Added conditional formatting (background colors) on the R and F score columns.
- Added slicers for Month, Quarter, Year, Country, Segment and Is Churned.
- Set up **bookmarks and a bookmark navigator** to switch views (Revenue ↔ Customer, Segment ↔ Country).
- Created a **Home page** with clickable cards using **page navigation** buttons, plus back arrows and **Clear all slicers** buttons on each page.

---

## Dashboard Walkthrough

### 1. Home Page
Landing page with navigation to the two analysis pages and a glossary of the key metrics.

![Home](https://github.com/user-attachments/assets/a3a9addb-edb2-4e81-bf9f-2f1cc5078346)

### 2. Business Overview
Tracks customers and revenue performance.
- KPI cards: Total Customers, Total Revenue, Churned %, Avg Customer Value
- Total Revenue by Segment, Month, Quarter and Year
- Revenue Retention by Segment
- Toggle between **Revenue** and **Customer** views

![Business Overview](https://github.com/user-attachments/assets/bd20b46f-7cf0-4493-b46b-0ed66fa6e91c)

### 3. RFM Analysis
A deeper look at customer behavior: Recency, Frequency and Monetary.
- Segment Performance Summary table (customers, revenue, average R, F and M scores)
- Segment by Avg Customer Value
- Churned % by Month, Quarter and Year
- Toggle between **Segment** and **Country** views

![RFM Analysis](https://github.com/user-attachments/assets/5e945912-ca2b-40a8-851b-e50b1fdd681a)

---

## Key Metrics Glossary

| Metric | Definition |
|---|---|
| **Churned %** | Percentage of customers who have stopped purchasing |
| **Recency (R)** | How recently a customer made a purchase |
| **Frequency (F)** | How often a customer makes purchases |
| **Monetary (M)** | How much value a customer generates |
| **Customer Value** | Average revenue generated per customer |

---

## Key Insights

> Verify these against your final dashboard before publishing.

1. **Revenue is concentrated in a small group.** Champions (1,291 customers) generate about **$11.8M of the $17.4M** total revenue, roughly 68%.
2. **Churn is high.** About **50.9%** of customers have stopped purchasing.
3. **Churn varies by year.** It rose from about 40.2% in 2009 to **56.3% in 2010**, then fell to about 31.5% in 2011.
4. **Churn varies by season.** It is highest in Q1 (about 48%) and lowest in Q4 (about 34%).
5. **Champions are far more valuable per customer.** Average customer value for Champions is about **9,169**, versus roughly 1,900 for At Risk and Loyal customers.
6. **Lost customers are numerous but low value.** There are 1,524 Lost customers contributing only about $0.65M.
7. **Revenue is strongly seasonal.** Revenue climbs through the year and peaks in the final quarter.

---

## Business Recommendations

- **Protect Champions** with loyalty rewards, early access and personal communication.
- **Win back At Risk customers** (821 customers, about $1.6M revenue) with targeted offers before they become Lost.
- **Nurture New customers** with onboarding offers to build a second purchase.
- **Re-engage Needs Attention customers** with reminders and cross-sell campaigns.
- **Run low-cost reactivation tests** on Lost customers instead of heavy spending.
- **Plan campaigns around seasonality,** strengthening retention in the high-churn first quarter.

---

## Repository Structure

```
IKEA-Customer-Analytics/
│
├── data/
│   └── final_dataset.csv          # (or link, if the file is too large)
├── sql/
│   ├── 01_database_setup.sql
│   ├── 02_import_data.sql
│   └── 03_cleaning.sql
├── python/
│   └── rfm_analysis.ipynb
├── powerbi/
│   └── IKEA_Customer_Analytics.pbix
├── images/
│   ├── home.png
│   ├── overview.png
│   └── rfm.png
├── docs/
│   └── Ikea_Dashboard.pdf
└── README.md
```

---

## How to Run This Project

**Prerequisites:** SQL Server Express, SSMS, Anaconda / Jupyter Notebook, Power BI Desktop.

1. **Clone the repository**
   ```bash
   git clone https://github.com/dhanush-20045/<your-repo-name>.git
   ```
2. **Set up the database:** run the scripts in `sql/` in order (setup, import, clean).
3. **Run the Python notebook:** open `python/rfm_analysis.ipynb`, update the connection or file path, and run all cells to produce the final dataset.
4. **Open the dashboard:** open `powerbi/IKEA_Customer_Analytics.pbix` in Power BI Desktop. If prompted, update the data source path and click **Refresh**.
5. **Navigate:** in Power BI Desktop, **Ctrl+click** buttons to use them. In Reading view or after publishing, a normal click works.

---

## Challenges & Learnings

- Handling messy transaction data (duplicates, missing customer IDs, cancelled orders) before any analysis.
- Translating RFM scores into business-friendly segments.
- Designing a dashboard that stays clean with multiple views using bookmarks and navigation.
- Understanding that how churn is defined directly changes the story the data tells.

---

## Future Improvements

- Add a customer lifetime value (CLV) measure.
- Build a churn prediction model.
- Publish to Power BI Service with scheduled refresh.
- Add product-level analysis (top products per segment).
- Automate the pipeline end to end.

---

## Acknowledgements

This project was built by following and extending the tutorial **"Complete Data Analyst Project: SQL, Python & Power BI"** by **Mansi Goel**. Dataset and design inspiration credit to the original author. Page layouts and customizations were recreated and implemented by me.

---

## Author

**Dhanush Raju**
Technical Consultant – Data | Aspiring Data Analyst / Power BI Developer

- LinkedIn: [linkedin.com/in/dhanushrajuu](https://linkedin.com/in/dhanushrajuu)
- GitHub: [github.com/dhanush-20045](https://github.com/dhanush-20045)

*If you found this project useful, feel free to star the repository.*
