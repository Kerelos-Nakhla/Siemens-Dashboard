# 👥 HR Attrition & Workforce Risk Intelligence System

<p align="center">
  <b>Executive People Analytics, Turnover Root-Cause Modeling & Retention Risk Intelligence in Power BI</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black" alt="Power BI" />
  <img src="https://img.shields.io/badge/DAX-People_Analytics-0078D4?style=for-the-badge" alt="DAX" />
  <img src="https://img.shields.io/badge/Domain-Talent_Retention-107C41?style=for-the-badge" alt="Retention" />
  <img src="https://img.shields.io/badge/Risk_Modeling-Predictive_HR-D83B01?style=for-the-badge" alt="Risk Intelligence" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" alt="License" />
</p>

---

## What this answers

- Which departments and job roles lose people fastest, against an overall turnover rate of 16.12%.
- Which factors line up with attrition: overtime (a 20.09% difference), pay bands below 3K, early career tenure, business travel and demographic splits.
- How pay, progression and satisfaction are distributed across roles, so retention risk can be compared rather than assumed.

## Data

> **Data:** the dataset in this repository is a training dataset, not real Siemens data. The figures in this README and in the report are illustrative and do not represent actual Siemens financial or operational performance. This project is not affiliated with, endorsed by, or sponsored by Siemens.

### 🏗️ Data Architecture & Star Schema

The data model connects normalized human resources dimensions to transactional employee status records:

```
                  ┌────────────────────────┐
                  │      dim_employee      │
                  │ (Age, Gender, Marital) │
                  └───────────┬────────────┘
                              │ 1
                              │
                              │ *
┌──────────────────┐   ┌──────┴───────────┐   ┌──────────────────┐
│  dim_department  │──<│  fact_attrition  │>──│     dim_job      │
│ (Dept ID, Name)  │   │  (1,470 records) │   │ (Role, Level)    │
└──────────────────┘   └──────┬───────────┘   └──────────────────┘
                              │ *
                              │
                              │ 1
                  ┌───────────┴────────────┐
                  │  dim_business_travel   │
                  │  dim_education         │
                  └────────────────────────┘
```

- **Fact Table:**
  - `fact_attrition` (1,470 records, 30 columns): Central workforce census table containing monthly income, working years, overtime status, satisfaction scores (environment, relationship, job involvement, work-life balance), performance ratings, and departure records.
- **Dimension Tables:**
  - `dim_employee` (1,470 records): Employee demographic profile (Age, Gender, Marital Status, Age Bracket).
  - `dim_department` (3 records): Operating business divisions (Sales, R&D, Human Resources).
  - `dim_job` (26 records): Job title classifications, roles, and job seniority tiers.
  - `dim_education` (30 records): Academic degrees and educational discipline fields.
  - `dim_business_travel` (3 records): Travel requirements (Non-Travel, Travel Rarely, Travel Frequently).
- **Specialized Table:**
  - `HTML Visuals`: Dynamic SVG and HTML measure library delivering interactive executive layouts directly in Power BI.

### ⚙️ ETL & Power Query Pipeline

1. **Extraction & Transformation:**
   - Raw employee attributes unpivoted and split into modular dimensional entities using Power Query (M).
   - Numeric tenure, age, and compensation variables discretized into logical reporting tiers (`Group_Age`, `Group_Salary`, `Group_Years_At_Company`).
2. **Data Cleansing & Validation:**
   - Attrition flags (`Yes`/`No`) transformed into standardized explicit status dimensions (`Left` / `Stay`).
   - Currency fields validated as `Fixed Decimal Number` / `Currency` to prevent calculation distortion.
3. **Satisfaction Index Consolidation:**
   - Composite satisfaction indicators normalized across Environment, Job, Relationship, and Work-Life balance dimensions.

## Getting Started

1. Open `Siemens.pbix` in Power BI Desktop. The report was built with a recent Power BI Desktop version.
2. The source workbooks are the `.xlsx` files in `Data/`. If Power BI asks for the source location, point it at that folder and refresh the model.
3. `Dashboard Previews/` holds a screenshot of every report page, so the report can be followed without opening the file.

What is in the repository: the `.pbix` report, the `Data/` workbooks (one table per file), the `Dashboard Previews/` screenshots, the `Assets/` images used in the report, and `sql/` with the SQL practice questions.

### 📁 Repository Structure

```
HR-Attrition/
│
├── Assets/                             # Report background graphics & visual styling
│   └── Workforce Hero.jpg
│
├── Dashboard Previews/                 # High-resolution report views
│   ├── Landing Page.png
│   ├── Overview Page.png
│   ├── Drivers Page.png
│   ├── Demographic Page.png
│   ├── Career & Pay Page.png
│   ├── 1- Risk Intelligence Page.png
│   └── Model.png
│
├── Data/                               # Source data workbooks
│   ├── dim_business_travel.xlsx
│   ├── dim_department.xlsx
│   ├── dim_education.xlsx
│   ├── dim_employee.xlsx
│   ├── dim_job.xlsx
│   └── fact_attrition.xlsx
│
├── HR Attrition.pbix                   # Production Power BI Report & Model
├── LICENSE                             # MIT License
└── README.md                           # Comprehensive documentation & analysis
```

### 🛠️ Tools & Technologies

- **Business Intelligence:** Microsoft Power BI Desktop
- **Data Modeling:** Dimensional Star Schema modeling & surrogate key management
- **Analytics Engine:** DAX (Data Analysis Expressions) with custom dynamic ranking (`TOPN`, `MAXX`)
- **UI & Front-End:** Custom HTML5 / CSS3 embedded visuals via HTML Content
- **Data Engineering:** Power Query (M Language)

## Dashboard Preview

### 🖼️ Dashboard Visual Tour & Architecture

The report features 6 dedicated analytical perspectives and risk-scoring modules:

#### 1. Executive Landing & Portal
<p align="center">
  <img src="https://raw.githubusercontent.com/Kerelos-Nakhla/Siemens-Dashboard/main/Dashboard%20Previews/Landing%20Page.png" alt="HR Attrition — Executive Landing & Portal" width="95%">
</p>

#### 2. Overview Page 1
<p align="center">
  <img src="https://raw.githubusercontent.com/Kerelos-Nakhla/Siemens-Dashboard/main/Dashboard%20Previews/1-%20Overview%20Page.png" alt="HR Attrition — Overview Page 1" width="95%">
</p>

#### 3. Overview Page 2
<p align="center">
  <img src="https://raw.githubusercontent.com/Kerelos-Nakhla/Siemens-Dashboard/main/Dashboard%20Previews/2-%20Overview%20Page.png" alt="HR Attrition — Overview Page 2" width="95%">
</p>

#### 4. Turnover Root-Cause Drivers
<p align="center">
  <img src="https://raw.githubusercontent.com/Kerelos-Nakhla/Siemens-Dashboard/main/Dashboard%20Previews/Drivers%20Page.png" alt="HR Attrition — Turnover Root-Cause Drivers" width="95%">
</p>

#### 5. Demographic & Diversity Intelligence
<p align="center">
  <img src="https://raw.githubusercontent.com/Kerelos-Nakhla/Siemens-Dashboard/main/Dashboard%20Previews/Demographics%20Page.png" alt="HR Attrition — Demographic & Diversity Intelligence" width="95%">
</p>

#### 6. Career Progression & Compensation Equity
<p align="center">
  <img src="https://raw.githubusercontent.com/Kerelos-Nakhla/Siemens-Dashboard/main/Dashboard%20Previews/Career%20%26%20Pay%20Page.png" alt="HR Attrition — Career Progression & Compensation Equity" width="95%">
</p>

#### 7. Risk Intelligence Page 1
<p align="center">
  <img src="https://raw.githubusercontent.com/Kerelos-Nakhla/Siemens-Dashboard/main/Dashboard%20Previews/1-%20Risk%20Intelligence%20Page.png" alt="HR Attrition — Risk Intelligence Page 1" width="95%">
</p>

#### 8. Risk Intelligence Page 2
<p align="center">
  <img src="https://raw.githubusercontent.com/Kerelos-Nakhla/Siemens-Dashboard/main/Dashboard%20Previews/2-%20Risk%20Intelligeence%20Page.png" alt="HR Attrition — Risk Intelligence Page 2" width="95%">
</p>

#### 9. Data Model
<p align="center">
  <img src="https://raw.githubusercontent.com/Kerelos-Nakhla/Siemens-Dashboard/main/Dashboard%20Previews/Model.png" alt="HR Attrition — Data Model" width="95%">
</p>

## Analysis

### 📌 Executive Overview

The **HR Attrition & Workforce Risk Intelligence System** is an enterprise people analytics solution built in Power BI. Engineered for Chief Human Resources Officers (CHROs), talent acquisition leaders, and department heads, the system analyzes employee attrition patterns across **1,470 workforce records**, isolating the root causes of voluntary turnover, compensation friction, burnout indicators, and career progression stagnation.

Featuring a modern dark-mode executive interface rendered through dynamic HTML/CSS visual containers and native Power BI visuals, the dashboard transforms raw HR data into strategic talent retention intelligence across **6 specialized analytical views**.

```
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                              WORKFORCE ATTRITION MODEL                                 │
│                 Enterprise People Analytics & Turnover Risk Diagnostics                 │
└───────────────────────────────────┬────────────────────────────────────────────────────┘
                                    │
           ┌────────────────────────┼────────────────────────┐
           ▼                        ▼                        ▼
┌──────────────────────┐ ┌──────────────────────┐ ┌──────────────────────┐
│  Workforce Health    │ │  Flight Risk Drivers │ │  Demographic Profile │
│  • 1,470 Employees   │ │  • +20.09% Overtime  │ │  • 36.92 Yrs Avg Age │
│  • 16.12% Turnover   │ │  • 39.76% Sales Rep  │ │  • 25.53% Single     │
│  • 11.28 Yrs Tenure  │ │  • 28.61% Sub-$3K    │ │  • 35.77% Under 25   │
└──────────────────────┘ └──────────────────────┘ └──────────────────────┘
```

### 📊 Executive Scorecard & Talent KPIs

The baseline organizational metrics established across the enterprise workforce:

| Core Workforce Metric | Enterprise Value | Baseline Context / Benchmark | Strategic HR Implication |
| :--- | :---: | :---: | :--- |
| **Total Headcount** | **1,470** | Full active & historical workforce | Base organizational census |
| **Active Employees (Stayed)** | **1,233** | **83.88%** organizational stability | Retained talent capital |
| **Departed Employees (Left)** | **237** | **16.12%** cumulative attrition | Direct turnover replacement load |
| **Average Monthly Income** | **$6,502.93** | Across all roles & seniority tiers | Median compensation baseline |
| **Average Working Experience** | **11.28 Years** | Total career working experience | Overall workforce maturity |
| **Average Employee Age** | **36.92 Years** | Median generation cohort | Mid-career talent concentration |
| **Overtime Attrition Gap** | **+20.09%** | 30.53% (OT Yes) vs 10.44% (OT No) | Strongest single flight risk driver |
| **Highest Risk Age Bracket** | **18–25 Years** | **35.77%** attrition rate | Early-career talent retention cliff |
| **Highest Risk Tenure Bracket**| **6–10 Years** | **20.82%** attrition rate | Mid-career leadership transition risk |

### 🏢 Departmental Turnover & Compensation Breakdown

Analysis of organizational attrition, compensation levels, and tenure across all operating departments:

| Department | Headcount | Retained (Stayed) | Departures (Left) | Attrition Rate % | Avg Monthly Income | Avg Career Tenure |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Sales** | 446 | 354 | 92 | **20.63%** | $6,959.17 | 11.11 Years |
| **Human Resources** | 63 | 51 | 12 | **19.05%** | $6,654.51 | 11.56 Years |
| **Research & Development** | 961 | 828 | 133 | **13.84%** | $6,281.25 | 11.34 Years |
| **Enterprise Total** | **1,470** | **1,233** | **237** | **16.12%** | **$6,502.93** | **11.28 Years** |

```
Department Attrition Comparison:
Sales             : [█████████████████████] 20.63% (92 departures)
Human Resources   : [███████████████████]   19.05% (12 departures)
R&D               : [██████████████]       13.84% (133 departures)
Enterprise Avg    : [████████████████]     16.12%
```

### 🎯 High-Risk Job Roles & Career Progression

Granular breakdown of job roles ranked from highest to lowest attrition risk:

| Job Role | Total Count | Departed | Retained | Attrition Rate % | Avg Monthly Salary | Avg Working Years | Risk Tier |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Sales Representative** | 83 | 33 | 50 | **39.76%** | $2,626.00 | 4.67 | 🚨 Critical |
| **Laboratory Technician** | 259 | 62 | 197 | **23.94%** | $3,237.17 | 7.66 | ⚠️ Severe |
| **Human Resources** | 52 | 12 | 40 | **23.08%** | $4,235.75 | 8.17 | ⚠️ Severe |
| **Sales Executive** | 326 | 57 | 269 | **17.48%** | $6,924.28 | 11.10 | 🟡 Moderate |
| **Research Scientist** | 292 | 47 | 245 | **16.10%** | $3,239.97 | 7.72 | 🟡 Moderate |
| **Manufacturing Director** | 145 | 10 | 135 | **6.90%** | $7,295.14 | 12.79 | 🟢 Low |
| **Healthcare Representative** | 131 | 9 | 122 | **6.87%** | $7,528.76 | 14.07 | 🟢 Low |
| **Manager** | 102 | 5 | 97 | **4.90%** | $17,181.68 | 24.55 | 🟢 Resilient |
| **Research Director** | 80 | 2 | 78 | **2.50%** | $16,033.55 | 21.40 | 🟢 Highly Stable |

### 🔍 Critical Flight Risk Catalysts (Root-Cause Discovery)

#### 1. Overtime Burnout Multiplier
- Employees working regular **Overtime** exhibit an alarming **30.53% attrition rate** (127 departures out of 416 employees).
- In contrast, employees **without overtime** have an attrition rate of only **10.44%** (110 departures out of 1,054 employees).
- **Overtime introduces a +20.09% net flight risk penalty**, making sustained extra hours the primary operational hazard for voluntary departures.

#### 2. Compensation Compression & Salary Brackets
| Monthly Salary Group | Headcount | Departures | Attrition Rate % | Risk Profile |
| :--- | :---: | :---: | :---: | :--- |
| **Under $3,000 (< 3K)** | 395 | 113 | **28.61%** | 🚨 Entry-level wage vulnerability |
| **$8,000 – $12,000 (8–12K)** | 186 | 29 | **15.59%** | 🟡 Senior individual contributor plateau |
| **$3,000 – $5,000 (3–5K)** | 354 | 50 | **14.12%** | 🟡 Mid-tier market competition |
| **$5,000 – $8,000 (5–8K)** | 340 | 34 | **10.00%** | 🟢 Competitive professional compensation |
| **Above $12,000 (+12K)** | 195 | 11 | **5.64%** | 🟢 Executive retention golden handcuffs |

#### 3. Early Career & Generation Cohorts
| Age Group | Total Employees | Departures | Attrition Rate % | Strategic Insight |
| :--- | :---: | :---: | :---: | :--- |
| **18–25 Years** | 123 | 44 | **35.77%** | Extreme early-tenure flight risk; high onboarding cost |
| **26–35 Years** | 606 | 116 | **19.14%** | Primary talent builder core; career mobility pressure |
| **56+ Years** | 47 | 8 | **17.02%** | Pre-retirement transitions |
| **46–55 Years** | 226 | 26 | **11.50%** | Established senior tenure |
| **36–45 Years** | 468 | 43 | **9.19%** | Most stable career lifecycle phase |

#### 4. Business Travel Stress
- **Travel Frequently:** **24.91% attrition** (69 left out of 277).
- **Travel Rarely:** **14.96% attrition** (156 left out of 1,043).
- **Non-Travel:** **8.00% attrition** (12 left out of 150).
- Frequent travel triples employee departure likelihood compared to non-traveling peers.

#### 5. Marital & Demographic Disparities
- **Single Employees:** **25.53% attrition** (120 departures out of 470) — significantly higher mobility than **Married** (12.48%) and **Divorced** (10.09%) personnel.
- **Gender Balance:** Males experience **17.01% attrition** ($6,380.51 avg salary) versus Females at **14.80% attrition** ($6,686.57 avg salary).

### 📐 Core DAX Measures & Formulas Reference

All business calculations are centralized within the `DAX Measures` semantic table, paired with dynamic UI renderers in `HTML Visuals`:

#### 1. People Analytics Core Measures (`DAX Measures`)

```dax
// --- Census & Headcount Aggregations ---
total_employees = COUNTROWS(fact_attrition)

total_left_employees = 
CALCULATE(
    [total_employees],
    fact_attrition[Employee Status] = "Left"
)

total_stayed_employees = 
CALCULATE(
    [total_employees],
    fact_attrition[Employee Status] = "Stay"
)

// --- Attrition & Stability Ratios ---
rate_left_employees = 
DIVIDE(
    [total_left_employees],
    [total_employees]
)

rate_stayed_employees = 
DIVIDE(
    [total_stayed_employees],
    [total_employees]
)

// --- Compensation & Tenure Averages ---
average_monthly_income = AVERAGE(fact_attrition[Monthly Income])

average_tenure = AVERAGE(fact_attrition[Total Working Years])

average_age = AVERAGE(dim_employee[Age])

// --- Root Cause & Risk Diagnostics ---
attrition_rate_over_time_difference = 
VAR Rate_Yes = CALCULATE([rate_left_employees], fact_attrition[Over Time] = "Yes")
VAR Rate_No = CALCULATE([rate_left_employees], fact_attrition[Over Time] = "No")
RETURN Rate_Yes - Rate_No

highest_attrition_age_group = 
VAR Age_Groups = VALUES(dim_employee[Group_Age])
VAR Rate_By_Age = ADDCOLUMNS(Age_Groups, "Attrition_Rate", CALCULATE([rate_left_employees]))
VAR Top_Group = TOPN(1, Rate_By_Age, [Attrition_Rate], DESC)
VAR First_Group_Name = MAXX(Top_Group, dim_employee[Group_Age])
VAR First_Group_Rate = MAXX(Top_Group, [Attrition_Rate])
RETURN First_Group_Name & " - " & FORMAT(First_Group_Rate, "0.0%")

highes_risk_tenure_group = 
VAR Tenure_Group = VALUES(fact_attrition[Group_Years_At_Company])
VAR Tenure_Group_And_Rate = ADDCOLUMNS(Tenure_Group, "Attrition Rate", [rate_left_employees])
VAR First_Group_Name_And_Rate = TOPN(1, Tenure_Group_And_Rate, [Attrition Rate], DESC)
VAR First_Group_Name = MAXX(First_Group_Name_And_Rate, fact_attrition[Group_Years_At_Company])
VAR First_Group_Rate = MAXX(First_Group_Name_And_Rate, [Attrition Rate])
RETURN First_Group_Name & " - " & FORMAT(First_Group_Rate, "0.0%")
```

## SQL

The SQL side of this project is being added. `sql/README.md` tracks the five questions below as a checklist and `sql/queries.sql` will hold the queries. Nothing has been written there yet, so no query results are published for these questions.

The schema is the set of workbooks in `Data/`, one table per file. Load them into any SQL engine (DuckDB, SQLite, SQL Server, PostgreSQL) to run the queries.

1. For each department, rank job roles by attrition rate and return the top 3 per department, counting only roles with enough headcount (`HAVING` plus `ROW_NUMBER` over `fact_attrition`, `dim_job` and `dim_department`).
2. Attrition rate by years-at-company band, with the difference against the previous band (`LAG` on `years_at_company`).
3. Attrition rate by overtime and salary band (`Group_Salary`), with each combination's share of all leavers.
4. Data-quality check: `fact_attrition` rows whose `job_key`, `department_key`, `education_key` or `business_travel_key` has no match in the matching dimension.
5. Risk concentration: the share of all leavers captured by the top decile of `risk_score` (`NTILE(10)`), compared with the leaver share of the bottom deciles.

## Notes and limitations

- Every figure in this README is computed from the training dataset in `Data/`. Treat the numbers as an illustration of the analysis, not as a report on the real organisation.
- The screenshots in `Dashboard Previews/` are static. Interactivity (slicers, drill-through, tooltips) needs the `.pbix` file opened in Power BI Desktop.
- The SQL section is a plan, not a result. The five questions are listed so the queries can be reviewed as they are written.
- Bands, tiers and segments used in the report are fields defined in the dataset, not external industry benchmarks.

### 📜 License & Author

- **Author:** Kerelos Nakhla ([GitHub Profile](https://github.com/Kerelos-Nakhla) • [Portfolio](https://kerelos-nakhla.github.io/Portfolio/))
- **License:** Licensed under the [MIT License](LICENSE)
