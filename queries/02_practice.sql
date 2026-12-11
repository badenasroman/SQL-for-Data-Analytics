/*
Practice Problem 1
Question:
In the company_dim table find all company names that include 'Tech'
immediately followed by any single character. Return the name column.
*/
SELECT
    name
FROM 
    company_dim
WHERE 
    name LIKE '%Tech_%';

/*
Practice Problem 2
Question:
Find all job postings in the job_postings_fact where the job_title is
exactly "Engineer" and one character followed after the term. Get the job_id,
job_title, and job_posted_date.
*/
SELECT
    job_id,
    job_title,
    job_posted_date
FROM 
    job_postings_fact
WHERE 
    job_title LIKE 'Engineer_%';


/*
Alias
Practice Problem 1
Question:
From the job_postings_fact return the following columns: job_id, job_title_short,
job_location, job_via, job_posted_date, and salary_year_avg. Also, rename the
following: job_via to job_posted_site and salary_year_avg to avg_yearly_salary.
*/
SELECT
    job_id,
    job_title_short,
    job_location,
    job_via AS job_posted_site,
    job_posted_date,
    salary_year_avg AS avg_yearly_salary
FROM 
    job_postings_fact;


/*
Practice Problem 2
Question:
- Only get job titles that include either 'Data' or 'Business'
- Also include those with 'Analyst' in any part of the title
- Don't include any job titles with 'Senior' followed by any character
- Get the job title, location, and average yearly salary
*/
SELECT
    job_title,
    job_location AS location,
    salary_year_avg AS salary
FROM 
    job_postings_fact 
WHERE 
    (job_title LIKE '%Data%' OR job_title LIKE '%Business%') AND
    job_title LIKE '%Analyst%' AND
    job_title NOT LIKE '%Senior%';
