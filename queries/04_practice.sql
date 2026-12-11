/*
Practice Problem 1
Question:
In the job_postings_fact table calculate the total sum of the average yearly
salary (salary_year_avg) for all job postings that are marked as fully remote
(job_work_from_home = TRUE) and divide it by the total count of
salary_year_avg. To get the total average yearly salary for fully remote jobs.
Ensure to only include job postings where a yearly salary is specified (i.e.,
salary_year_avg is not NULL).
*/
/*
SUM:
    Calculate the total of all specified yearly salaries.

COUNT:
    Count the number of job postings with a specified yearly salary.
    NULL values are excluded.

Division:
    Divide the total salary by the number of specified salaries
    to calculate the average yearly salary.

WHERE:
    Filter job postings to include only fully remote positions
    with a specified yearly salary.
*/
SELECT 
    SUM(salary_year_avg) AS salary_sum,
    COUNT(salary_year_avg) AS salary_count,
    (SUM(salary_year_avg) / COUNT(salary_year_avg)) AS salary_average
FROM 
    job_postings_fact
WHERE
    job_work_from_home = true
AND 
    salary_year_avg IS NOT NULL;


/*
Practice Problem 2
Question:
In the job_postings_fact table count the total number of job postings that
offer health insurance. Use the job_health_insurance column to determine if a
job posting offers health insurance (TRUE means it does offer health
insurance).
*/
-- WHERE: Filter job postings that offer health insurance.
-- COUNT(*): Count all rows that meet the filter condition.
SELECT 
    COUNT(*) AS health_insurance_count
FROM 
    job_postings_fact
WHERE
    job_health_insurance = TRUE;


/*
Practice Problem 3
Question:
- Calculates the current month's total earnings per project
- Calculate a scenario where the hourly rate increases by $5
- Why?
  - See the difference if we raised the hourly rate
  - Figure out what's a reasonable raise
*/
SELECT 
    project_id,
    hours_spent,
    SUM(hours_spent) AS total_hours,
    hours_rate AS rate_original,
    SUM(hours_rate * hours_spent) AS project_original_cost,
    hours_rate + 5 AS rate_hike,
    SUM(hours_rate * (hours_spent + 5)) AS project_projected_cost
FROM 
    invoices_fact
GROUP BY
    project_id;


/*
NULL values

Practice Problem 1
Question:
We're going to check that all skills that do not have a category assigned to it.
This can be used for validating data. So, get all skills from the skills_dim
table that don't have a type classification assigned to them. Return the
skill_id and skills.
*/
SELECT 
    skill_id, 
    skills,
    type
FROM
    skills_dim
WHERE 
    type IS NULL;

/*
Practice Problem 2
Question:
Identify all job postings that have neither an annual average salary
(salary_year_avg) nor an hourly average salary (salary_hour_avg) in the
job_postings_fact table. Return the job_id, job_title, salary_year_avg,
salary_hour_avg. This can be useful to look at postings where there's no
compensation.
*/
SELECT
    job_id, 
    job_title, 
    salary_year_avg,
    salary_hour_avg
FROM 
    job_postings_fact
WHERE
    salary_year_avg IS NULL
AND
    salary_hour_avg IS NULL;