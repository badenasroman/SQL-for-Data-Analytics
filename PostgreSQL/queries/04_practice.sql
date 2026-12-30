/*
Practice Problem 1
Question:
    Identify the top 5 skills that are most frequently mentioned in job postings. 
    Use a subquery to find the skill IDs with the highest counts in the skills_job_dim 
    table and then join this result with the skills_dim table to get the skill names.
*/

SELECT 
    skills.skills,
    top_skills.skill_count
FROM
(
    SELECT
        skill_id,
        COUNT(*) AS skill_count
    FROM    
        skills_job_dim
    GROUP BY
        skill_id
    ORDER BY
        skill_count DESC
    LIMIT 5
) AS top_skills
INNER JOIN
    skills_dim AS skills
    ON skills.skill_id = top_skills.skill_id


SELECT 
    sk.skills,
    skill_counts.skills_count
FROM
    skills_dim AS sk
INNER JOIN (
    SELECT 
        skill_id,
        COUNT(*) AS skills_count
    FROM
        skills_job_dim
    GROUP BY
        skill_id
) AS skill_counts
    ON sk.skill_id = skill_counts.skill_id
ORDER BY
    skill_counts.skills_count DESC
LIMIT 5;
-- SELECT
--     skills.skills AS skill_name,
--     COUNT(sk_job.job_id) AS skill_count
-- FROM
--     skills_job_dim AS sk_job
-- INNER JOIN
--     skills_dim AS skills
--     ON skills.skill_id = sk_job.skill_id
-- GROUP BY
--     skill_name,
--     sk_job.skill_id
-- ORDER BY    
--     skill_count DESC
-- LIMIT 5;
    

/*
Practice Problem 2
Question:
    Determine the size category ('Small', 'Medium', or 'Large') for each company 
    by first identifying the number of job postings they have. Use a subquery 
    to calculate the total job postings per company. A company is considered 'Small' 
    if it has less than 10 job postings, 'Medium' if the number of job postings 
    is between 10 and 50, and 'Large' if it has more than 50 job postings. Implement 
    a subquery to aggregate job counts per company before classifying them based on size.
*/

SELECT
    company.name,
    job_count.job_count,
    CASE
        WHEN job_count.job_count < 10 THEN 'Small'
        WHEN job_count.job_count <= 50 THEN 'Medium'
        ELSE 'Large'
    END AS company_size
FROM (
    SELECT
        COUNT(*) AS job_count,
        company_id
    FROM
        job_postings_fact
    GROUP BY
        company_id
) AS job_count
LEFT JOIN 
    company_dim AS company
    ON company.company_id = job_count.company_id


-- CTE
WITH job_count AS (
    SELECT
        COUNT(*) AS job_count,
        company_id
    FROM
        job_postings_fact
    GROUP BY
        company_id
) 
SELECT
    company.name,
    job_count.job_count,
    CASE
        WHEN job_count.job_count < 10 THEN 'Small'
        WHEN job_count.job_count <= 50 THEN 'Medium'
        ELSE 'Large'
    END AS company_size
FROM 
    job_count 
LEFT JOIN 
    company_dim AS company
    ON company.company_id = job_count.company_id

/*
----------------------------------------------------------------------
1. CTE example — Finding companies with above-average hiring activity
----------------------------------------------------------------------

The problem:
Find companies that posted more jobs than the average company during 2023.

Return:
    - Company name
    - Number of job postings
    - Average yearly salary offered
    - Difference between that company's posting count and the average company 
      posting count

Why use a CTE? Because we need to calculate the average number of postings 
per company and then compare every company against that average. 
Separating those calculations makes the logic easier to follow.
*/

/*
============================================================
CTE — COMPANIES ABOVE AVERAGE HIRING ACTIVITY
============================================================

PURPOSE:
Identify companies with more job postings than the average
company during 2023.

LOGIC:
- First CTE: Calculate job postings and average salary per company.
- Second CTE: Calculate the average posting count across companies.
- Main query: Compare each company's count against that average.
*/
WITH company_statistics AS (
    SELECT
        company_id,
        COUNT(*) AS job_postings,
        AVG(salary_year_avg) AS average_salary
    FROM
        job_postings_fact
    WHERE
        EXTRACT(YEAR FROM job_posted_date) = 2023
    GROUP BY
        company_id
),
overall_average AS (
    SELECT
        AVG(job_postings) AS average_company_postings
    FROM
        company_statistics
)
SELECT
    company.name AS company_name,
    cs.job_postings,
    ROUND(cs.average_salary, 2) AS average_salary,
    ROUND(
        cs.job_postings - oa.average_company_postings,
        2
    ) AS above_average_postings
FROM
    company_statistics AS cs
INNER JOIN
    company_dim AS company
    ON company.company_id = cs.company_id
CROSS JOIN
    overall_average AS oa
WHERE
    cs.job_postings > oa.average_company_postings
ORDER BY
    cs.job_postings DESC;


/*
----------------------------------------------------------------------
2. Subquery example — Finding companies that pay above the market average
The problem:
----------------------------------------------------------------------

Find companies whose average yearly salary for Data Analyst positions in 2023 is 
higher than the overall average yearly salary for all Data Analyst postings in 2023.

Return:
    - Company name
    - Number of Data Analyst postings
    - Company's average yearly salary
    - Overall average yearly salary
Why use a subquery? Because we need one query to calculate the overall salary 
average, and another to calculate each company's average. 
The outer query compares the two.
*/

/*
============================================================
SUBQUERY — COMPANIES PAYING ABOVE THE MARKET AVERAGE
============================================================

PURPOSE:
Find companies whose average Data Analyst salary exceeds
the overall average salary during 2023.

LOGIC:
- Subquery: Calculate the overall average Data Analyst salary.
- Main query: Calculate each company's posting count and
  average salary.
- Compare each company's average against the subquery result.
*/

SELECT
    company.name AS company_name,
    COUNT(*) AS job_postings,
    ROUND(AVG(job.salary_year_avg), 2) AS company_average_salary,
    ROUND(
        (
            SELECT AVG(salary_year_avg)
            FROM job_postings_fact
            WHERE
                job_title_short = 'Data Analyst'
                AND EXTRACT(YEAR FROM job_posted_date) = 2023
        ),
        2
    ) AS overall_average_salary
FROM
    job_postings_fact AS job
INNER JOIN
    company_dim AS company
    ON company.company_id = job.company_id
WHERE
    job.job_title_short = 'Data Analyst'
    AND EXTRACT(YEAR FROM job.job_posted_date) = 2023
    AND job.salary_year_avg IS NOT NULL
GROUP BY
    company.company_id,
    company.name
HAVING
    AVG(job.salary_year_avg) > (
        SELECT AVG(salary_year_avg)
        FROM job_postings_fact
        WHERE
            job_title_short = 'Data Analyst'
            AND EXTRACT(YEAR FROM job_posted_date) = 2023
    )
ORDER BY
    company_average_salary DESC;


/*
Exercise 1 — CTE: Company hiring comparison 🌶️🌶️🌶️
Find the top 10 companies with the highest number of Data Analyst job postings in 2023.

Include:
    - Company name
    - Number of Data Analyst postings
    - Company's average yearly salary
    - Company's highest yearly salary
    - Percentage of that company's postings that include a yearly salary
Requirements:
    - Use a CTE to calculate the statistics per company.
    - Use a second CTE to calculate the overall average number of Data Analyst postings per company.
    - Only include companies with more postings than that overall average.
    - Sort by posting count, highest first.
*/
/*
============================================================
CTE — COMPANY HIRING COMPARISON
============================================================

PURPOSE:
Find the top 10 companies with more Data Analyst postings
than the average company during 2023.

LOGIC:
- First CTE: Calculate job counts and salary statistics per company.
- Second CTE: Calculate the average job count across companies.
- Main query: Retrieve company names and keep companies
  above the overall average.
*/

WITH company_statistics AS (
    SELECT 
        company_id,
        COUNT(*) AS job_count,
        AVG(salary_year_avg) AS average_salary,
        MAX(salary_year_avg) AS max_salary,
        COUNT(salary_year_avg) * 100.0 / COUNT(*) AS salary_percentage
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
    GROUP BY
        company_id
),
overall_average AS (
    SELECT
        AVG(job_count) AS average_job_count
    FROM
        company_statistics
)
SELECT
    company.name AS company_name,
    cs.job_count,
    ROUND(cs.average_salary, 2) AS average_salary,
    cs.max_salary,
    ROUND(cs.salary_percentage, 2) AS salary_percentage,
    oa.average_job_count
FROM
    company_statistics AS cs
INNER JOIN
    company_dim AS company
    ON company.company_id = cs.company_id
CROSS JOIN
    overall_average AS oa
WHERE
    cs.job_count > oa.average_job_count
ORDER BY
    cs.job_count DESC
FETCH FIRST 10 ROWS ONLY;


/*
Exercise 2 — CTE: Skill demand and salary comparison 🌶️🌶️🌶️🌶️
Identify the top 10 skills associated with the highest average yearly salaries for Data Analyst positions in 2023.

Include:
- Skill name
- Number of job postings requiring that skill
- Average yearly salary
- Highest yearly salary
Requirements:
- Use a CTE to retrieve Data Analyst postings from 2023 that have a yearly salary.
- Use another CTE to connect those postings with their associated skills and calculate the statistics.
- Only include skills appearing in at least 50 postings.
- Sort by average yearly salary, highest first.
*/
WITH job_postings AS(
    SELECT
        job_id,
        salary_year_avg
    FROM
        job_postings_fact
    WHERE
        EXTRACT(YEAR FROM job_posted_date) = 2023
        AND 
        job_title_short = 'Data Analyst'
        AND 
        salary_year_avg IS NOT NULL
),
skills_stats AS (
    SELECT
        sk_job.skills,
        AVG(job.salary_year_avg) AS yearly_salary_average
    FROM
        skills_job_dim AS sk_job
    INNER JOIN
        job_postings AS job
        ON job.job_id = 
    GROUP BY
        sk_job.skill_id,
        sk_job.skills
)



/*
Exercise 3 — Subquery: Companies above the salary benchmark 🌶️🌶️🌶️
Find companies whose average yearly salary for Data Engineer positions 
in 2023 is higher than the overall average yearly salary for Data Engineer 
positions in 2023.

Include:
- Company name
- Number of postings with a yearly salary
- Company's average yearly salary
- Overall average yearly salary
Requirements:
- Use a subquery to calculate the overall average salary.
- Use the subquery to filter companies based on their average salary.
- Only include companies with at least 10 postings that have a yearly salary.
- Sort by company average salary, highest first.
*/
-- CTE form: most efficient
WITH overall_average AS (
    SELECT 
        AVG(salary_year_avg) AS overall_average_salary
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Engineer'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
        AND salary_year_avg IS NOT NULL
)
SELECT 
    company.name,
    COUNT(*) AS job_count,
    AVG(job.salary_year_avg) AS yearly_average_salary,
    oa.overall_average_salary
FROM
    job_postings_fact AS job
INNER JOIN
    company_dim AS company
    ON company.company_id = job.company_id
CROSS JOIN
    overall_average AS oa
WHERE
    job.job_title_short = 'Data Engineer'
    AND EXTRACT(YEAR FROM job.job_posted_date) = 2023
    AND job.salary_year_avg IS NOT NULL
GROUP BY
    job.company_id,
    company.name,
    oa.overall_average_salary
HAVING
    AVG(job.salary_year_avg) > oa.overall_average_salary
    AND COUNT(*) >= 10
ORDER BY
    yearly_average_salary DESC

-- CTE industry save; avoids using overall_average_salary in GROUP BY
WITH overall_average AS (
    SELECT
        AVG(salary_year_avg) AS overall_average_salary
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Engineer'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
        AND salary_year_avg IS NOT NULL
)
SELECT
    company.name,
    COUNT(job.salary_year_avg) AS job_count,
    AVG(job.salary_year_avg) AS yearly_average_salary,
    (SELECT overall_average_salary FROM overall_average) AS overall_average_salary
FROM
    job_postings_fact AS job
INNER JOIN
    company_dim AS company
    ON company.company_id = job.company_id
WHERE
    job.job_title_short = 'Data Engineer'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
    AND job.salary_year_avg IS NOT NULL
GROUP BY
    job.company_id,
    company.name
HAVING
    COUNT(job.salary_year_avg) >= 10
    AND AVG(job.salary_year_avg) > (SELECT overall_average_salary FROM overall_average)
ORDER BY
    yearly_average_salary DESC;

/*
Exercise 4 — Subquery: Companies hiring across multiple job categories 🌶️🌶️🌶️🌶️
Find companies that posted jobs in at least three different job categories during 2023.

Include:
- Company name
- Number of distinct job categories
- Total number of job postings
- Most recent posting date
Requirements:
- Use a subquery to identify companies that meet the three-category requirement.
- Use the outer query to retrieve the company statistics.
- Include the job categories represented by job_title_short.
- Sort by total job postings, highest first.
One important distinction to keep in mind:
Technique	What makes it useful
CTE	Gives a name to an intermediate result so you can organize a multi-step query.
Subquery	Embeds one query inside another when its result is needed by the outer query.
Neither is automatically better or faster. The point is to choose the structure that makes the problem easier to solve and the SQL easier to read.
*/

SELECT
    company_id,
    COUNT(DISTINCT job_title_short) AS distinct_job_categories,
    COUNT(*) AS number_of_job_postings,
    MAX(job_posted_date) AS recent_posting_date,
FROM
    job_postings_fact
WHERE
    EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY    
    company_id
HAVING  
    COUNT(DISTINCT job_title_short) >= 3
ORDER BY
    distinct_job_categories