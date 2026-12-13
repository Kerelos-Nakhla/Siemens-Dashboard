# SQL practice: Siemens-Dashboard

Status: **written and executed.** 14 queries in [`queries.sql`](queries.sql), every one of them run against the workbooks in [`../Data/`](../Data).

## How to reproduce

```bash
python3 sql/run_queries.py      # loads the workbooks, applies schema.sql, runs every query
```

- **Dialect:** SQLite 3, using window functions and CTEs. The result tables below come from that run, not from estimates.
- **Schema:** [`schema.sql`](schema.sql), one `CREATE TABLE` per workbook, dates stored as ISO text so string comparison and `strftime` work.
- **Loader:** [`run_queries.py`](run_queries.py) reads every `.xlsx` in `../Data/`, creates the tables, inserts the rows, then executes each statement in `queries.sql` in order.
- The same statements run on PostgreSQL and DuckDB; only the quoted identifiers such as `"bank/cash"` need to stay quoted.

## Checklist

- [x] **Q1.** For each department, rank job roles by attrition rate and return the top 3 per department, counting only roles with enough headcount (`HAVING` plus `ROW_NUMBER` over `fact_attrition`, `dim_job` and `dim_department`). — [query](queries.sql#L9) · [result](#q1)
- [x] **Q2.** Attrition rate by years-at-company band, with the difference against the previous band (`LAG` on `years_at_company`). — [query](queries.sql#L30) · [result](#q2)
- [x] **Q3.** Attrition rate by overtime and salary band (`Group_Salary`), with each combination's share of all leavers. — [query](queries.sql#L45) · [result](#q3)
- [x] **Q4.** Data-quality check: `fact_attrition` rows whose `job_key`, `department_key`, `education_key` or `business_travel_key` has no match in the matching dimension. — [query](queries.sql#L60) · [result](#q4)
- [x] **Q5.** Risk concentration: the share of all leavers captured by the top decile of `risk_score` (`NTILE(10)`), compared with the leaver share of the bottom deciles. — [query](queries.sql#L80) · [result](#q5)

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

## Results

<a id="q1"></a>
### Q1. For each department, the top 3 job roles by attrition rate, counting only roles with at least 20 employees.

| department | rank_in_department | job_role | employees | leavers | attrition_rate_pct |
| --- | --- | --- | --- | --- | --- |
| Human Resources | 1 | Human Resources | 52 | 12 | 23.10 |
| Research & Development | 1 | Laboratory Technician | 259 | 62 | 23.90 |
| Research & Development | 2 | Research Scientist | 292 | 47 | 16.10 |
| Research & Development | 3 | Manufacturing Director | 145 | 10 | 6.90 |
| Sales | 1 | Sales Representative | 83 | 33 | 39.80 |
| Sales | 2 | Sales Executive | 326 | 57 | 17.50 |
| Sales | 3 | Manager | 37 | 2 | 5.40 |

<a id="q2"></a>
### Q2. Attrition rate by years-at-company band, and the difference against the previous band.

| years_band | employees | leavers | attrition_rate_pct | change_vs_previous_band_pp |
| --- | --- | --- | --- | --- |
| 0-1 Year | 718 | 121 | 16.90 |  |
| 2-3 Years | 305 | 32 | 10.50 | -6.40 |
| 4-5 Years | 202 | 33 | 16.30 | 5.80 |
| 6-10 Years | 245 | 51 | 20.80 | 4.50 |

<a id="q3"></a>
### Q3. Attrition by overtime and salary band, with each combination's share of all leavers.

| over_time | salary_band | employees | leavers | attrition_rate_pct | share_of_all_leavers_pct |
| --- | --- | --- | --- | --- | --- |
| No | +12K | 136 | 4 | 2.90 | 1.70 |
| No | 3-5K | 263 | 26 | 9.90 | 11.00 |
| No | 5-8K | 239 | 15 | 6.30 | 6.30 |
| No | 8-12K | 135 | 16 | 11.90 | 6.80 |
| No | < 3K | 281 | 49 | 17.40 | 20.70 |
| Yes | +12K | 59 | 7 | 11.90 | 3.00 |
| Yes | 3-5K | 91 | 24 | 26.40 | 10.10 |
| Yes | 5-8K | 101 | 19 | 18.80 | 8.00 |
| Yes | 8-12K | 51 | 13 | 25.50 | 5.50 |
| Yes | < 3K | 114 | 64 | 56.10 | 27.00 |

<a id="q4"></a>
### Q4. Data-quality check: orphan foreign keys, employees missing from dim_employee, duplicates.

| check_name | rows_found |
| --- | --- |
| attrition rows with an unknown job_key | 0 |
| attrition rows with an unknown department_key | 0 |
| attrition rows with an unknown education_key | 0 |
| attrition rows with an unknown business_travel_key | 0 |
| attrition rows with no dim_employee row | 0 |
| rows where attrition and Employee Status disagree | 0 |

<a id="q5"></a>
### Q5. Risk concentration: do the highest risk scores capture the leavers?

| risk_decile | employees | leavers | attrition_rate_pct | share_of_all_leavers_pct |
| --- | --- | --- | --- | --- |
| 1 | 147 | 69 | 46.90 | 29.10 |
| 2 | 147 | 44 | 29.90 | 18.60 |
| 3 | 147 | 26 | 17.70 | 11.00 |
| 4 | 147 | 24 | 16.30 | 10.10 |
| 5 | 147 | 26 | 17.70 | 11.00 |
| 6 | 147 | 12 | 8.20 | 5.10 |
| 7 | 147 | 10 | 6.80 | 4.20 |
| 8 | 147 | 11 | 7.50 | 4.60 |
| 9 | 147 | 6 | 4.10 | 2.50 |
| 10 | 147 | 9 | 6.10 | 3.80 |

<a id="q6"></a>
### Q6. Attrition by job level, with average income.

| job_level | employees | leavers | attrition_rate_pct | avg_monthly_income |
| --- | --- | --- | --- | --- |
| Entry Level | 543 | 143 | 26.30 | 2,787.00 |
| Junior | 534 | 52 | 9.70 | 5,502.00 |
| Mid-Level | 218 | 32 | 14.70 | 9,817.00 |
| Senior | 106 | 5 | 4.70 | 15,504.00 |
| Executive | 69 | 5 | 7.20 | 19,192.00 |

<a id="q7"></a>
### Q7. Does overtime hurt more in some departments than others?

| department | no_overtime_employees | no_overtime_rate_pct | overtime_employees | overtime_rate_pct |
| --- | --- | --- | --- | --- |
| Sales | 318 | 13.80 | 128 | 37.50 |
| Human Resources | 46 | 15.20 | 17 | 29.40 |
| Research & Development | 690 | 8.60 | 271 | 27.30 |

<a id="q8"></a>
### Q8. Attrition by distance from home.

| distance_band | employees | leavers | attrition_rate_pct |
| --- | --- | --- | --- |
| 0-5 km | 632 | 87 | 13.80 |
| 6-10 km | 394 | 57 | 14.50 |
| 11-20 km | 240 | 48 | 20.00 |
| 20+ km | 204 | 45 | 22.10 |

<a id="q9"></a>
### Q9. Promotion recency against attrition.

| years_since_last_promotion_band | employees | leavers | attrition_rate_pct | avg_years_since_promotion |
| --- | --- | --- | --- | --- |
| 0-1 Year | 938 | 159 | 17.00 | 0.38 |
| 2-3 Years | 211 | 36 | 17.10 | 2.25 |
| 4-5 Years | 106 | 7 | 6.60 | 4.42 |
| +6 Years | 215 | 35 | 16.30 | 8.91 |

<a id="q10"></a>
### Q10. Satisfaction scores against attrition.

| measure | score | employees | attrition_rate_pct |
| --- | --- | --- | --- |
| environment_satisfaction | 1 | 284 | 25.40 |
| environment_satisfaction | 2 | 287 | 15.00 |
| environment_satisfaction | 3 | 453 | 13.70 |
| environment_satisfaction | 4 | 446 | 13.50 |
| job_satisfaction | 1 | 289 | 22.80 |
| job_satisfaction | 2 | 280 | 16.40 |
| job_satisfaction | 3 | 442 | 16.50 |
| job_satisfaction | 4 | 459 | 11.30 |
| work_life_balance | 1 | 80 | 31.30 |
| work_life_balance | 2 | 344 | 16.90 |
| work_life_balance | 3 | 893 | 14.20 |
| work_life_balance | 4 | 153 | 17.60 |

<a id="q11"></a>
### Q11. Salary band against attrition, split by gender.

| salary_band | gender | employees | leavers | attrition_rate_pct |
| --- | --- | --- | --- | --- |
| < 3K | Male | 249 | 68 | 27.30 |
| < 3K | Female | 146 | 45 | 30.80 |
| 3-5K | Male | 211 | 34 | 16.10 |
| 3-5K | Female | 143 | 16 | 11.20 |
| 5-8K | Female | 141 | 14 | 9.90 |
| 5-8K | Male | 199 | 20 | 10.10 |
| 8-12K | Female | 70 | 8 | 11.40 |
| 8-12K | Male | 116 | 21 | 18.10 |
| +12K | Female | 88 | 4 | 4.50 |
| +12K | Male | 107 | 7 | 6.50 |

<a id="q12"></a>
### Q12. Do stock options actually retain people?

| stock_option_level | employees | leavers | attrition_rate_pct | avg_monthly_income |
| --- | --- | --- | --- | --- |
| 0 | 631 | 154 | 24.40 | 6,188.00 |
| 1 | 596 | 56 | 9.40 | 7,020.00 |
| 2 | 158 | 12 | 7.60 | 6,173.00 |
| 3 | 85 | 15 | 17.60 | 5,829.00 |

<a id="q13"></a>
### Q13. Training volume against attrition.

| training_band | employees | leavers | attrition_rate_pct |
| --- | --- | --- | --- |
| none | 54 | 15 | 27.80 |
| 1-2 times | 618 | 107 | 17.30 |
| 3-4 times | 614 | 95 | 15.50 |
| 5+ times | 184 | 20 | 10.90 |

<a id="q14"></a>
### Q14. Business travel frequency against attrition.

| business_travel | employees | leavers | attrition_rate_pct | avg_monthly_income |
| --- | --- | --- | --- | --- |
| Travel_Frequently | 277 | 69 | 24.90 | 6,194.00 |
| Travel_Rarely | 1,043 | 156 | 15.00 | 6,620.00 |
| Non-Travel | 150 | 12 | 8.00 | 6,262.00 |
