/*
============================================================
JOIN — COMBINING DATA FROM MULTIPLE TABLES
============================================================

JOIN:
    Combine data from related tables using a shared column.

TABLE ALIASES:
    jpf: job_postings_fact (left table).
    cd:  company_dim (right table).
    Aliases simplify table references.

LEFT JOIN:
    Return all rows from the left table and matching data
    from the right table.
    If no match exists, right-table columns return NULL.

ON:
    Specify the matching condition:
    jpf.company_id = cd.company_id

SELECT:
    Retrieve job posting and related company information.

============================================================
*/
-- LEFT JOIN
SELECT 
    jpf.job_id,
    jpf.job_title_short AS title,
    cd.name AS company
FROM 
    job_postings_fact AS jpf
LEFT JOIN
    company_dim AS cd
    ON jpf.company_id = cd.company_id;


/*
============================================================
RIGHT JOIN — KEEP ALL ROWS FROM THE RIGHT TABLE
============================================================

RIGHT JOIN:
    Return all rows from the right table (company_dim)
    and matching data from the left table (job_postings_fact).

    If a company has no matching job postings, the job
    posting columns return NULL.

TABLE ALIASES:
    jpf: job_postings_fact (left table).
    cd:  company_dim (right table).

ON:
    Specify the matching condition:
    jpf.company_id = cd.company_id

SELECT:
    Retrieve job ID, job title, and company name.

============================================================
*/
-- RIGHT JOIN
SELECT 
    jpf.job_id,
    jpf.job_title_short AS title,
    cd.name AS company
FROM 
    job_postings_fact AS jpf
RIGHT JOIN
    company_dim AS cd
ON 
    jpf.company_id = cd.company_id;



/*
============================================================
INNER JOIN — COMBINING JOB POSTINGS AND SKILLS
============================================================

INNER JOIN:
    Return rows where job_id exists in both tables.
    Each job posting appears once for every matching
    record in skills_job_dim.

ON:
    Match records using the shared job_id column.

TABLE ALIASES:
    jpf: job_postings_fact.
    sk_job: skills_job_dim.

SELECT:
    Retrieve the job ID and job title.

ORDER BY:
    Sort results by job_id in ascending order.
    Without ORDER BY, SQLite does not guarantee row order.

============================================================
*/
-- Inner Join
SELECT 
    job.job_id,
    job.job_title_short AS title
FROM 
    job_postings_fact AS job
INNER JOIN
    skills_job_dim AS sk_job
ON 
    job.job_id = sk_job.job_id
ORDER BY
    job.job_id;


/*
============================================================
MULTIPLE INNER JOINs — COMBINING THREE TABLES
============================================================

INNER JOIN:
    Combine records from three related tables, returning
    only records with matching values across the joins.

TABLES:
    job_postings_fact: Job posting information.
    skills_job_dim:    Links job postings to their skills.
    skills_dim:        Contains skill names and descriptions.

JOIN 1:
    Match job_postings_fact with skills_job_dim using job_id.

JOIN 2:
    Match skills_job_dim with skills_dim using skill_id.

    Two INNER JOIN operations connect all three tables.

SELECT:
    Retrieve four columns:
        job_id:          Job ID.
        job_title_short: Job title.
        skill_id:        Skill ID.
        skills:          Skill name.

RESULT:
    Each row represents a job posting and one associated skill.
    A job posting can appear multiple times because it can
    have multiple associated skills.

============================================================
*/
-- INNER INNER JOIN:
SELECT
    job_postings.job_id AS "Job Id",
    job_postings.job_title_short AS "Title",
    skills_to_job.skill_id AS "Skill Id",
    skills.skills AS Skill
FROM
    job_postings_fact AS job_postings
INNER JOIN 
    skills_job_dim AS skills_to_job 
ON 
    job_postings.job_id = skills_to_job.job_id
INNER JOIN 
    skills_dim AS skills 
ON 
    skills_to_job.skill_id = skills.skill_id
ORDER BY
    job_postings.job_id;


SELECT COUNT(*) FROM job_postings_fact;
SELECT COUNT(*) FROM company_dim;
SELECT COUNT(*) FROM skills_dim;
SELECT COUNT(*) FROM skills_job_dim;

SELECT *
FROM job_postings_fact AS jpf
INNER JOIN company_dim AS cd
    ON jpf.company_id = cd.company_id;



