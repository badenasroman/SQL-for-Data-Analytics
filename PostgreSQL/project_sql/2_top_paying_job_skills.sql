/* ----------------------------------------------------------------------------
Question: What skills are required for the top-paying data analyst jobs?
    - Use the top 10 highest-paying Data Analyst jobs from first query
    - Add the specific skills required for these roles
    - Why? It provides a detailed look at which high-paying jobs demand
    certain skills, helping job seekers understand which skills to develop
    that align with top salaries
---------------------------------------------------------------------------- */
WITH top_paying_jobs AS (
    SELECT
        job_id,
        job_title,
        name AS company_name,
        salary_year_avg 
    FROM
        job_postings_fact
    LEFT JOIN   
        company_dim
        ON company_dim.company_id = job_postings_fact.company_id
    WHERE
        job_title_short = 'Data Analyst'
        AND job_location = 'Anywhere'
        AND salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    FETCH FIRST 10 ROWS ONLY
)

SELECT
    top_paying_jobs.*,
    skills_dim.skills
FROM
    top_paying_jobs
INNER JOIN
    skills_job_dim
    ON skills_job_dim.job_id = top_paying_jobs.job_id
INNER JOIN
    skills_dim
    ON skills_dim.skill_id = skills_job_dim.skill_id
ORDER BY
    top_paying_jobs.salary_year_avg DESC


/*
Top demanded skills using Excercise #2: top paying jobs skills
*/

WITH top_paying_jobs AS (
    SELECT
        job_id,
        job_title,
        name AS company_name,
        salary_year_avg
    FROM
        job_postings_fact
    LEFT JOIN
        company_dim
        ON company_dim.company_id = job_postings_fact.company_id
    WHERE
        job_title_short = 'Data Analyst'
        AND job_location = 'Anywhere'
        AND salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    FETCH FIRST 10 ROWS ONLY
)

SELECT
    skills_dim.skills,
    COUNT(DISTINCT top_paying_jobs.job_id) AS skill_count,
    AVG(top_paying_jobs.salary_year_avg) AS average_salary,
    STRING_AGG(DISTINCT top_paying_jobs.job_title, ', ') AS job_titles
FROM
    top_paying_jobs
INNER JOIN
    skills_job_dim
    ON skills_job_dim.job_id = top_paying_jobs.job_id
INNER JOIN
    skills_dim
    ON skills_dim.skill_id = skills_job_dim.skill_id
GROUP BY
    skills_dim.skill_id,
    skills_dim.skills
ORDER BY
    skill_count DESC,
    average_salary DESC;
