/*
Practice Problem 5
Question:
- Find the average salary and number of job postings for each skill for this:
  - Hint: Use LEFT JOIN to combine skills_dim, skills_job_dim, and
    job_postings_fact tables.
  - Why? Understand the demand and pay for skills

    Solution:
        - Write a query to list each unique skill from the `skills_dim` table.
        - Count how many job postings mention each skill from the `skills_to_job_dim` table.
        - Calculate the average yearly salary for job postings associated with each skill.
        - Group the results by the skill name.
        - Order By the average salary
*/
SELECT 
    skills.skills AS skill_name,
    COUNT(sk_job.job_id) AS number_of_job_postings,
    ROUND(AVG(job.salary_year_avg), 2) AS salary_average_for_skill
FROM 
    skills_dim AS skills
LEFT JOIN
    skills_job_dim AS sk_job
    ON sk_job.skill_id = skills.skill_id
LEFT JOIN
    job_postings_fact AS job
    ON job.job_id = sk_job.job_id
GROUP BY
    skills.skills
ORDER BY
    salary_average_for_skill DESC;