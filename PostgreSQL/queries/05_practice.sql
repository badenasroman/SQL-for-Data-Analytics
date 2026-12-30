/* ============================================================================
UNION Operators
    - UNION
    - UNION ALL

Practice Problem 1
Question:
    - Get the corresponding skill and skill type for each job posting in q1
    - Includes those without any skills, too
    - Why? Look at the skills and the type for each job in the first quarter
    that has a salary > $70,000
============================================================================ */

SELECT
    job.job_id,
    STRING_AGG(DISTINCT skills.skills, ', ') AS skill_name_list,
    STRING_AGG(DISTINCT skills.type, ', ') AS skill_type_list
FROM
    job_postings_fact AS job
INNER JOIN
    skills_job_dim AS sk_job
    ON  sk_job.job_id = job.job_id
INNER JOIN
    skills_dim AS skills
    ON  skills.skill_id = sk_job.skill_id
WHERE
    EXTRACT(MONTH FROM job.job_posted_date) BETWEEN 1 AND 3
    AND EXTRACT(YEAR FROM job.job_posted_date) = 2023
    AND job.salary_year_avg > 70000
GROUP BY
    job.job_id

UNION ALL

SELECT
    job.job_id,
    STRING_AGG(DISTINCT skills.skills, ', ') AS skill_name_list,
    STRING_AGG(DISTINCT skills.type, ', ') AS skill_type_list
FROM
    job_postings_fact AS job
LEFT JOIN
    skills_job_dim AS sk_job
    ON  sk_job.job_id = job.job_id
LEFT JOIN
    skills_dim AS skills
    ON  skills.skill_id = sk_job.skill_id
WHERE
    EXTRACT(MONTH FROM job.job_posted_date) BETWEEN 1 AND 3
    AND EXTRACT(YEAR FROM job.job_posted_date) = 2023
    AND job.salary_year_avg > 70000
    AND sk_job.skill_id IS NULL
GROUP BY
    job.job_id


-- Instructor's version
WITH january_jobs AS ( 
    SELECT 
        *
    FROM 
        job_postings_fact
    WHERE 
        EXTRACT(MONTH FROM job_posted_date) = 1
),
february_jobs AS ( 
    SELECT 
        *
    FROM 
        job_postings_fact
    WHERE 
        EXTRACT(MONTH FROM job_posted_date) = 2
), 
march_jobs AS ( 
    SELECT 
        *
    FROM 
        job_postings_fact
    WHERE 
        EXTRACT(MONTH FROM job_posted_date) = 3
)
SELECT 
    job_location,
    job_via,
    job_posted_date::DATE,
    salary_year_avg,
    TO_CHAR(job_posted_date, 'FMMonth') AS month_name
FROM
(
    SELECT * FROM january_jobs
    UNION ALL
    SELECT * FROM february_jobs
    UNION ALL
    SELECT * FROM march_jobs
) AS quarter1_job_postings
WHERE
    salary_year_avg > 70000
    AND job_title_short = 'Data Analyst'
ORDER BY
    salary_year_avg DESC