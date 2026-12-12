-- LIMITS and Columns
SELECT 
    job_title_short,
    job_location
FROM job_postings_fact
LIMIT 5;


-- This like running .unique() in Pandas. It returns only the job titles that 
-- repeat themselves: Data Analyst, Senior Data Engineer, Machine Learning Engineer, etc. 
SELECT DISTINCT
    job_title_short
FROM job_postings_fact;

SELECT DISTINCT
    salary_year_avg
FROM job_postings_fact;

-- Query to see relevant data for Data Analysts
SELECT 
    job_title_short,
    job_location,
    job_via,
    salary_year_avg
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
-- WHERE salary_year_avg > 90000;
ORDER BY salary_year_avg DESC;


-- <> : Not equal to
-- NOT: Negates a condition (logical NOT)
SELECT
    job_title_short,
    job_location,
    job_via,
    salary_year_avg
FROM 
    job_postings_fact
WHERE NOT
    job_via <> 'via Ai-Jobs.net';


-- SELECT: Specify the columns to retrieve.
-- FROM: Specify the table to retrieve data from.
-- WHERE: Filter rows to include only Data Analyst jobs.
-- AND: Filter rows to include only salaries greater than 50,000.
-- ORDER BY: Sort results by salary_year_avg in ascending order (default).
SELECT
    job_id,
    job_title_short,
    job_via,
    salary_year_avg
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
AND    
    salary_year_avg > 50000
ORDER BY
    salary_year_avg;

-- SELECT: Specify the columns to retrieve.
-- FROM: Specify the table to retrieve data from.
-- WHERE: Filter rows to include Data Analyst jobs.
-- OR: Filter rows to include salaries greater than 100,000.
-- ORDER BY: Sort results by salary_year_avg in ascending order (default).
-- Note: If the salary record is not greater than 100,000 and not Data Analyst it won't
-- be included in this call. 
SELECT
    job_id,
    job_title_short,
    job_via,
    salary_year_avg
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
OR    
    salary_year_avg > 100000
ORDER BY
    salary_year_avg;


-- SELECT: Specify the columns to retrieve.
-- FROM: Specify the table to retrieve data from.
-- WHERE: Here we chose to use BETWEEN AND to replace 
-- salary_year_avg >= 100000 AND salary_year_avg <= 200000
SELECT
    job_id,
    job_title_short,
    job_via,
    salary_year_avg
FROM
    job_postings_fact
WHERE
    salary_year_avg BETWEEN 100000 AND 200000
    -- salary_year_avg >= 100000 AND salary_year_avg <= 200000
ORDER BY
    salary_year_avg;


-- SELECT: Specify the columns to retrieve.
-- FROM: Specify the table to retrieve data from.
-- WHERE IN: Here we chose to use IN to replace 
-- job_location = 'Boston, MA' OR job_location = 'Anywhere' or more
-- Note: IN allows for you to enter as many values as you want using a list of values
SELECT
    job_id,
    job_title_short,
    job_via,
    salary_year_avg
FROM
    job_postings_fact
WHERE
    job_title_short IN ('Data Analyst', 'Data Engineer')
    -- job_title_short = 'Data Analyst' OR job_title_short = 'Data Engineer'
ORDER BY
    salary_year_avg;


-- PRACTICE PROBLEM #1
SELECT
    job_id,
    job_title_short,
    job_via,
    job_location,
    salary_year_avg
FROM
    job_postings_fact
WHERE 
    job_location IN ('Boston, MA', 'Anywhere')
AND 
    (    
        (job_title_short = 'Data Analyst' AND salary_year_avg > 100000)
        OR
        (job_title_short = 'Business Analyst' AND salary_year_avg > 70000)
    )
ORDER BY 
    job_title_short ASC,
    salary_year_avg DESC;