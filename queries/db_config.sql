-- Drop Tables / Create Tables

-- Remove the incorrectly imported tables
DROP TABLE IF EXISTS test;

DROP TABLE IF EXISTS company_dim;
DROP TABLE IF EXISTS skills_dim;
DROP TABLE IF EXISTS job_postings_fact;
DROP TABLE IF EXISTS skills_job_dim;
DROP TABLE IF EXISTS invoices_fact;

-- Change the name of a table
ALTER TABLE invoice_fact
RENAME TO invoices_fact;

-- Company dimension
CREATE TABLE company_dim (
    company_id INTEGER PRIMARY KEY,
    name TEXT,
    link TEXT,	
    link_google	TEXT,
    thumbnail TEXT
);

-- Skills dimension
CREATE TABLE skills_dim (
    skill_id INTEGER PRIMARY KEY,
    skills TEXT,
    type TEXT
);

-- Job postings fact table
CREATE TABLE job_postings_fact (
    job_id INTEGER PRIMARY KEY,
    company_id INTEGER,
    job_title_short TEXT,
    job_title TEXT,
    job_location TEXT,
    job_via TEXT,
    job_schedule_type TEXT,
    job_work_from_home INTEGER,
    search_location TEXT,
    job_posted_date TEXT,
    job_no_degree_mention INTEGER,
    job_health_insurance INTEGER,
    job_country TEXT,
    salary_rate TEXT,
    salary_year_avg REAL,
    salary_hour_avg REAL,
    FOREIGN KEY (company_id) REFERENCES company_dim(company_id)
);

-- Invoices fact table
CREATE TABLE invoices_fact (
    activity_id INTEGER PRIMARY KEY,
    activity_date TEXT,
    project_id INTEGER,
    project_company TEXT,
    project_tool TEXT,
    nerd_id INTEGER,
    nerd_role TEXT,
    hours_spent INTEGER,
    hours_rate REAL
);

-- Job-to-skill relationship table
DROP TABLE skills_job_dim;

CREATE TABLE skills_job_dim (
    job_id INTEGER,
    skill_id INTEGER
);

SELECT COUNT(*) AS total_rows
FROM skills_job_dim;


-- Insert our first record
INSERT INTO test (id, name)
VALUES (1, 'Jose');

INSERT INTO test (id, name)
VALUES (2, 'Luis');

-- Delete all records
DELETE FROM skills_job_dim;

-- Retrieve all records
SELECT *
FROM company_dim;

-- Changing empty salaries to NULL values
UPDATE job_postings_fact
SET salary_year_avg = NULL
WHERE TRIM(salary_year_avg) = '';