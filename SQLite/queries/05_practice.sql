/*
JOINs

Practice Problem 1
Question:
Retrieve the list of job titles (job_title) and the corresponding company
names (name) for all job postings that mention "Data Scientist" in the job
title. Use the job_postings_fact and company_dim tables for this query.
*/
SELECT 
    job.job_title,
    co.name AS company_name
FROM 
    job_postings_fact AS job
INNER JOIN 
    company_dim AS co   
ON
    job.company_id = co.company_id
WHERE 
    job.job_title LIKE '%Data Scientist%';


/*
Practice Problem 2
Question:
Fetch all job postings, including their job titles (job_title) and the names
of the skills required (skills), even if no skills are listed for a job.
Ensure that the job is located in "New York" and offers "Health Insurance".
Use the job_postings_fact, skills_job_dim, and skills_dim tables.
*/
SELECT 
    job.job_title,
    skills.skills,
    job.job_location AS location,
    CASE
        WHEN job.job_health_insurance = TRUE THEN 'YES'
        ELSE 'NO'
    END AS health_insurance
FROM 
    job_postings_fact AS job
LEFT JOIN
    skills_job_dim AS sk_job
    ON job.job_id = sk_job.job_id
LEFT JOIN
    skills_dim AS skills
    ON skills.skill_id = sk_job.skill_id
WHERE
    job.job_location = 'New York'
    AND job_health_insurance = true;


/** 
    Practice Problem 3 — The Hidden Skills
    Question:
    Retrieve all job postings located in the United States that have no associated 
    skills listed.

    Return the following columns:
        - job_id
        - job_title
        - company_id
        - job_location

    Use the job_postings_fact and skills_job_dim tables.

    Your results should include job postings even when no matching record exists 
    in skills_job_dim.
*/
SELECT 
    job.job_id,
    job.job_title,
    job.company_id,
    job.job_country,
    CASE
        WHEN skills.skill_id = sk_job.skill_id THEN 'X'
        ELSE 'N/A'
    END AS skill_present
FROM  
    job_postings_fact AS job
LEFT JOIN 
    skills_job_dim AS sk_job
    ON sk_job.job_id = job.job_id
LEFT JOIN 
    skills_dim AS skills
    ON skills.skill_id = sk_job.skill_id
WHERE
    job.job_country = 'United States'
    AND sk_job.job_id IS NULL;



/** 
    Practice Problem 4 — The Data Scientist Skill Hunt
    Question:

    Retrieve the full job titles (job_title) and the names of the required skills (skills) for all job postings that mention "Data Scientist" in their job title and are located in the United States.

    Return the following columns:
        - job_title
        - skills
        - job_location
        - salary_year_avg
    Use the job_postings_fact, skills_job_dim, and skills_dim tables.

    Only include postings that have an associated skill.
*/
SELECT 
    job.job_id,
    job.job_title,
    job.company_id,
    job.job_country,
    CASE
        WHEN skills.skill_id = sk_job.skill_id THEN 'X'
        ELSE 'N/A'
    END AS skill_present
FROM  
    job_postings_fact AS job
LEFT JOIN 
    skills_job_dim AS sk_job
    ON sk_job.job_id = job.job_id
LEFT JOIN 
    skills_dim AS skills
    ON skills.skill_id = sk_job.skill_id
WHERE
    job.job_country = 'United States'
    AND sk_job.job_id IS NULL;

/** 
    Practice Problem 5 — The Skill Gap Investigation
    Question:

    Retrieve all job postings classified as "Data Analyst" that mention SQL as a required skill.

    Return the following columns:
        - job_id
        - job_title
        - company_id
        - skills
    Use the job_postings_fact, skills_job_dim, and skills_dim tables.

    The results should contain only job postings that match both the job-title category and the specified skill.
*/
SELECT 
    job.job_title,
    skills.skills AS "Skill Name",
    job_location AS Location,
    salary_year_avg AS Salary
FROM  
    job_postings_fact AS job
LEFT JOIN 
    skills_job_dim AS sk_job
    ON sk_job.job_id = job.job_id
INNER JOIN 
    skills_dim AS skills
    ON skills.skill_id = sk_job.skill_id
WHERE
    job.job_country = 'United States'
    AND job.job_title LIKE '%Data Scientist%';

/** 
    Practice Problem 6 — The Remote Opportunity
    Question:

    Retrieve all job postings that are fully remote and offer health insurance, 
    including postings that have no associated skills.

    Return the following columns:
        - job_title
        - job_country
        - skills
        - job_work_from_home
        - job_health_insurance
        - salary_year_avg
    Use the job_postings_fact, skills_job_dim, and skills_dim tables.

    Ensure that job postings with no matching skill records are still included.
*/
SELECT 
    job.job_title,
    job.job_country AS Country,
    CASE
        WHEN job.job_work_from_home = True THEN 'REMOTE'
        ELSE 'OFFICE'
    END AS "Work From Home",
    CASE
        WHEN job.job_health_insurance = True THEN 'INSURED'
        ELSE 'UNINSURED'
    END AS "Health Insurance",
    salary_year_avg AS Salary,
    CASE
        WHEN skills.skill_id IS NOT NULL THEN skills.skills
        ELSE 'N/A'
    END AS "Skill Name"
FROM  
    job_postings_fact AS job
LEFT JOIN 
    skills_job_dim AS sk_job
    ON sk_job.job_id = job.job_id
LEFT JOIN 
    skills_dim AS skills
    ON skills.skill_id = sk_job.skill_id
WHERE
    job.job_work_from_home = true
    AND job.job_health_insurance = true;