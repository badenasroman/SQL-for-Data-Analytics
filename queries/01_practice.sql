-- **Practice Problem 1**
-- **Question:**
-- Get the unique (distinct) job locations in the `job_postings_fact` table. 
-- Order in alphabetical order (ascending order).
SELECT DISTINCT 
    job_location
FROM
    job_postings_fact
ORDER BY job_location ASC;

-- **Practice Problem 2**
-- **Question:**
-- In the `job_postings_fact` table get the columns `job_id`, `job_title_short`, 
-- `job_location`, and `job_via` columns. 
-- And order it in ascending order by `job_location`.
SELECT 
    job_id, 
    job_title_short, 
    job_location, 
    job_via
FROM
    job_postings_fact
ORDER BY job_location ASC;

-- **Practice Problem 3**
-- **Question:**
-- In the `job_postings_fact` table get the columns `job_id`, `job_title_short`, 
-- `job_location`, `job_via`, and `salary_year_avg` columns. 
-- And only look at rows where `job_title_short` is `'Data Engineer'`.
SELECT 
    job_id, 
    job_title_short, 
    job_location, 
    job_via,
    salary_year_avg
FROM
    job_postings_fact
WHERE job_title_short = 'Data Engineer';


/*
Practice Problem 5
Question:
In the job_postings_fact table only get jobs that have an average yearly salary
of $65,000 or greater. Also get the job_id, job_title_short, job_location,
job_via, and salary_year_avg columns.
*/
SELECT
    job_id,
    job_title_short,
    job_location,
    job_via,
    salary_year_avg
FROM
    job_postings_fact
WHERE  
    salary_year_avg >= 65000


/*
Practice Problem 6
Question:
In the job_postings_fact table only get jobs that have an average yearly salary
greater than $55,000. Also get the job_id, job_title_short, job_location,
job_via, and salary_year_avg columns.
*/
SELECT
    job_id,
    job_title_short,
    job_location,
    job_via,
    salary_year_avg
FROM
    job_postings_fact
WHERE  
    salary_year_avg > 55000


/*
Practice Problem 7
Question:
In the job_postings_fact table only get jobs that have an average yearly salary
less than $110000. Also return the job_id, job_title_short, job_location,
job_via, and salary_year_avg columns.
*/
SELECT
    job_id,
    job_title_short,
    job_location,
    job_via,
    salary_year_avg
FROM
    job_postings_fact
WHERE  
    salary_year_avg < 110000