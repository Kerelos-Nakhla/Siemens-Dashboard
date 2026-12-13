-- Siemens-Dashboard: schema
-- One table per workbook in ../Data/. Column names follow the workbooks exactly,
-- including "CC Education", "CC Job Level" and "Employee Status".
-- Dialect: SQLite (also valid on PostgreSQL/DuckDB with the quoted identifiers kept).

CREATE TABLE IF NOT EXISTS dim_business_travel (
    business_travel     TEXT,
    business_travel_key INTEGER PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS dim_department (
    department     TEXT,
    department_key INTEGER PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS dim_education (
    education       TEXT,
    education_field TEXT,
    "CC Education"  TEXT,
    education_key   INTEGER PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS dim_employee (
    employee_number INTEGER PRIMARY KEY,
    age             INTEGER,
    gender          TEXT,
    marital_status  TEXT,
    "Group_Age"     TEXT
);

CREATE TABLE IF NOT EXISTS dim_job (
    job_level     INTEGER,
    job_role      TEXT,
    "CC Job Level" TEXT,
    job_key       INTEGER PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS fact_attrition (
    employee_number             INTEGER PRIMARY KEY REFERENCES dim_employee(employee_number),
    distance_from_home          INTEGER,
    monthly_income              INTEGER,
    percent_salary_hike         INTEGER,
    total_working_years         INTEGER,
    num_companies_worked        INTEGER,
    years_at_company            INTEGER,
    years_in_current_role       INTEGER,
    years_since_last_promotion  INTEGER,
    years_with_curr_manager     INTEGER,
    training_times_last_year    INTEGER,
    attrition                   TEXT,
    environment_satisfaction    INTEGER,
    job_involvement             INTEGER,
    job_satisfaction            INTEGER,
    over_time                   TEXT,
    performance_rating          INTEGER,
    relationship_satisfaction   INTEGER,
    stock_option_level          INTEGER,
    work_life_balance           INTEGER,
    "Overall_Satisfaction"      REAL,
    "Employee Status"           TEXT,
    "Group_Years_At_Company"    TEXT,
    "Group_Salary"              TEXT,
    "Group_Last_Promotion"      TEXT,
    risk_score                  INTEGER,
    business_travel_key         INTEGER REFERENCES dim_business_travel(business_travel_key),
    department_key              INTEGER REFERENCES dim_department(department_key),
    education_key               INTEGER REFERENCES dim_education(education_key),
    job_key                     INTEGER REFERENCES dim_job(job_key)
);
