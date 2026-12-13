-- Siemens-Dashboard: analyst queries
-- ============================================================
-- Dialect: SQLite 3 (window functions, CTEs). Attrition is stored as
-- 'Yes'/'No'; the queries turn it into a rate with CASE rather than a filter,
-- so the headcount stays visible next to it.
-- Load the workbooks and run everything with:
--   python3 sql/run_queries.py

-- Q1. For each department, the top 3 job roles by attrition rate, counting only roles with at least 20 employees.
WITH role_rates AS (
    SELECT d.department,
           j.job_role,
           COUNT(*) AS employees,
           SUM(CASE WHEN f.attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
           ROUND(100.0 * SUM(CASE WHEN f.attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct
    FROM fact_attrition f
    JOIN dim_department d ON d.department_key = f.department_key
    JOIN dim_job        j ON j.job_key        = f.job_key
    GROUP BY d.department, j.job_role
    HAVING COUNT(*) >= 20
), ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY department ORDER BY attrition_rate_pct DESC, employees DESC) AS rn
    FROM role_rates
)
SELECT department, rn AS rank_in_department, job_role, employees, leavers, attrition_rate_pct
FROM ranked
WHERE rn <= 3
ORDER BY department, rn;

-- Q2. Attrition rate by years-at-company band, and the difference against the previous band.
WITH bands AS (
    SELECT "Group_Years_At_Company" AS years_band,
           COUNT(*) AS employees,
           SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
           ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct,
           MIN(years_at_company) AS band_start
    FROM fact_attrition
    GROUP BY "Group_Years_At_Company"
)
SELECT years_band, employees, leavers, attrition_rate_pct,
       ROUND(attrition_rate_pct - LAG(attrition_rate_pct) OVER (ORDER BY band_start), 1) AS change_vs_previous_band_pp
FROM bands
ORDER BY band_start;

-- Q3. Attrition by overtime and salary band, with each combination's share of all leavers.
WITH cells AS (
    SELECT over_time,
           "Group_Salary" AS salary_band,
           COUNT(*) AS employees,
           SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers
    FROM fact_attrition
    GROUP BY over_time, "Group_Salary"
)
SELECT over_time, salary_band, employees, leavers,
       ROUND(100.0 * leavers / employees, 1) AS attrition_rate_pct,
       ROUND(100.0 * leavers / (SELECT SUM(leavers) FROM cells), 1) AS share_of_all_leavers_pct
FROM cells
ORDER BY over_time, salary_band;

-- Q4. Data-quality check: orphan foreign keys, employees missing from dim_employee, duplicates.
SELECT 'attrition rows with an unknown job_key' AS check_name, COUNT(*) AS rows_found
FROM fact_attrition f LEFT JOIN dim_job j ON j.job_key = f.job_key WHERE j.job_key IS NULL
UNION ALL
SELECT 'attrition rows with an unknown department_key', COUNT(*)
FROM fact_attrition f LEFT JOIN dim_department d ON d.department_key = f.department_key WHERE d.department_key IS NULL
UNION ALL
SELECT 'attrition rows with an unknown education_key', COUNT(*)
FROM fact_attrition f LEFT JOIN dim_education e ON e.education_key = f.education_key WHERE e.education_key IS NULL
UNION ALL
SELECT 'attrition rows with an unknown business_travel_key', COUNT(*)
FROM fact_attrition f LEFT JOIN dim_business_travel b ON b.business_travel_key = f.business_travel_key WHERE b.business_travel_key IS NULL
UNION ALL
SELECT 'attrition rows with no dim_employee row', COUNT(*)
FROM fact_attrition f LEFT JOIN dim_employee e ON e.employee_number = f.employee_number WHERE e.employee_number IS NULL
UNION ALL
SELECT 'rows where attrition and Employee Status disagree', COUNT(*)
FROM fact_attrition
WHERE (attrition = 'Yes' AND "Employee Status" <> 'Left') OR (attrition = 'No' AND "Employee Status" <> 'Stay');

-- Q5. Risk concentration: do the highest risk scores capture the leavers?
WITH deciles AS (
    SELECT NTILE(10) OVER (ORDER BY risk_score DESC) AS risk_decile,
           attrition
    FROM fact_attrition
)
SELECT risk_decile,
       COUNT(*) AS employees,
       SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct,
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END)
             / (SELECT SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) FROM fact_attrition), 1) AS share_of_all_leavers_pct
FROM deciles
GROUP BY risk_decile
ORDER BY risk_decile;

-- Q6. Attrition by job level, with average income.
SELECT j."CC Job Level" AS job_level,
       COUNT(*) AS employees,
       SUM(CASE WHEN f.attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
       ROUND(100.0 * SUM(CASE WHEN f.attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct,
       ROUND(AVG(f.monthly_income), 0) AS avg_monthly_income
FROM fact_attrition f
JOIN dim_job j ON j.job_key = f.job_key
GROUP BY j."CC Job Level", j.job_level
ORDER BY j.job_level;

-- Q7. Does overtime hurt more in some departments than others?
SELECT d.department,
       SUM(CASE WHEN f.over_time = 'No' THEN 1 ELSE 0 END) AS no_overtime_employees,
       ROUND(100.0 * SUM(CASE WHEN f.over_time = 'No' AND f.attrition = 'Yes' THEN 1 ELSE 0 END)
             / NULLIF(SUM(CASE WHEN f.over_time = 'No' THEN 1 ELSE 0 END), 0), 1) AS no_overtime_rate_pct,
       SUM(CASE WHEN f.over_time = 'Yes' THEN 1 ELSE 0 END) AS overtime_employees,
       ROUND(100.0 * SUM(CASE WHEN f.over_time = 'Yes' AND f.attrition = 'Yes' THEN 1 ELSE 0 END)
             / NULLIF(SUM(CASE WHEN f.over_time = 'Yes' THEN 1 ELSE 0 END), 0), 1) AS overtime_rate_pct
FROM fact_attrition f
JOIN dim_department d ON d.department_key = f.department_key
GROUP BY d.department
ORDER BY overtime_rate_pct DESC;

-- Q8. Attrition by distance from home.
SELECT CASE WHEN distance_from_home <= 5 THEN '0-5 km'
            WHEN distance_from_home <= 10 THEN '6-10 km'
            WHEN distance_from_home <= 20 THEN '11-20 km'
            ELSE '20+ km' END AS distance_band,
       COUNT(*) AS employees,
       SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct
FROM fact_attrition
GROUP BY distance_band
ORDER BY MIN(distance_from_home);

-- Q9. Promotion recency against attrition.
SELECT "Group_Last_Promotion" AS years_since_last_promotion_band,
       COUNT(*) AS employees,
       SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct,
       ROUND(AVG(years_since_last_promotion), 2) AS avg_years_since_promotion
FROM fact_attrition
GROUP BY "Group_Last_Promotion"
ORDER BY MIN(years_since_last_promotion);

-- Q10. Satisfaction scores against attrition.
SELECT 'job_satisfaction' AS measure, job_satisfaction AS score,
       COUNT(*) AS employees,
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct
FROM fact_attrition GROUP BY job_satisfaction
UNION ALL
SELECT 'environment_satisfaction', environment_satisfaction, COUNT(*),
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
FROM fact_attrition GROUP BY environment_satisfaction
UNION ALL
SELECT 'work_life_balance', work_life_balance, COUNT(*),
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
FROM fact_attrition GROUP BY work_life_balance
ORDER BY measure, score;

-- Q11. Salary band against attrition, split by gender.
SELECT "Group_Salary" AS salary_band,
       gender,
       COUNT(*) AS employees,
       SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct
FROM fact_attrition f
JOIN dim_employee e ON e.employee_number = f.employee_number
GROUP BY "Group_Salary", gender
ORDER BY MIN(monthly_income), gender;

-- Q12. Do stock options actually retain people?
SELECT stock_option_level,
       COUNT(*) AS employees,
       SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct,
       ROUND(AVG(monthly_income), 0) AS avg_monthly_income
FROM fact_attrition
GROUP BY stock_option_level
ORDER BY stock_option_level;

-- Q13. Training volume against attrition.
SELECT CASE WHEN training_times_last_year = 0 THEN 'none'
            WHEN training_times_last_year <= 2 THEN '1-2 times'
            WHEN training_times_last_year <= 4 THEN '3-4 times'
            ELSE '5+ times' END AS training_band,
       COUNT(*) AS employees,
       SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
       ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct
FROM fact_attrition
GROUP BY training_band
ORDER BY MIN(training_times_last_year);

-- Q14. Business travel frequency against attrition.
SELECT b.business_travel,
       COUNT(*) AS employees,
       SUM(CASE WHEN f.attrition = 'Yes' THEN 1 ELSE 0 END) AS leavers,
       ROUND(100.0 * SUM(CASE WHEN f.attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct,
       ROUND(AVG(f.monthly_income), 0) AS avg_monthly_income
FROM fact_attrition f
JOIN dim_business_travel b ON b.business_travel_key = f.business_travel_key
GROUP BY b.business_travel
ORDER BY attrition_rate_pct DESC;
