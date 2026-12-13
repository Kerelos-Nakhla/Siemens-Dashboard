# SQL practice: Siemens-Dashboard

Status: **not written yet.** This folder holds the SQL side of the project: one query per question below, run against the same schema the Power BI report uses.

## Checklist

- [ ] **Q1.** For each department, rank job roles by attrition rate and return the top 3 per department, counting only roles with enough headcount (`HAVING` plus `ROW_NUMBER` over `fact_attrition`, `dim_job` and `dim_department`).
- [ ] **Q2.** Attrition rate by years-at-company band, with the difference against the previous band (`LAG` on `years_at_company`).
- [ ] **Q3.** Attrition rate by overtime and salary band (`Group_Salary`), with each combination's share of all leavers.
- [ ] **Q4.** Data-quality check: `fact_attrition` rows whose `job_key`, `department_key`, `education_key` or `business_travel_key` has no match in the matching dimension.
- [ ] **Q5.** Risk concentration: the share of all leavers captured by the top decile of `risk_score` (`NTILE(10)`), compared with the leaver share of the bottom deciles.

## Where the schema lives

The tables are the workbooks in [`../Data/`](../Data), one table per file. Load them as-is into any SQL engine (DuckDB, SQLite, SQL Server, PostgreSQL) so the questions can be answered without reshaping anything.

| Table | Columns |
| :--- | :--- |
| `dim_business_travel` | `business_travel`, `business_travel_key` |
| `dim_department` | `department`, `department_key` |
| `dim_education` | `education`, `education_field`, `CC Education`, `education_key` |
| `dim_employee` | `employee_number`, `age`, `gender`, `marital_status`, `Group_Age` |
| `dim_job` | `job_level`, `job_role`, `CC Job Level`, `job_key` |
| `fact_attrition` | `employee_number`, `distance_from_home`, `monthly_income`, `percent_salary_hike`, `total_working_years`, `num_companies_worked`, `years_at_company`, `years_in_current_role`, `years_since_last_promotion`, `years_with_curr_manager`, `training_times_last_year`, `attrition`, `environment_satisfaction`, `job_involvement`, `job_satisfaction`, `over_time`, `performance_rating`, `relationship_satisfaction`, `stock_option_level`, `work_life_balance`, `Overall_Satisfaction`, `Employee Status`, `Group_Years_At_Company`, `Group_Salary`, `Group_Last_Promotion`, `risk_score`, `business_travel_key`, `department_key`, `education_key`, `job_key` |

## Conventions for the queries

- One query per question, numbered to match this checklist.
- Each query starts with a comment naming the question and what the result should show.
- Join the fact tables to the dimensions on their `*_key` columns; do not hard-code dimension values.
- Include at least one query that checks data quality (a fact row with no matching dimension row), not only reporting queries.
