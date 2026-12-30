/*
Subquery Exercise 1 — Companies above the salary benchmark.
The objective
Find companies whose average yearly salary for Data Engineer postings in 
2023 is higher than the overall average yearly salary for all 
Data Engineer postings in 2023.

Return these columns:
    1. Company name
    2. Number of postings with a yearly salary
    3. Company's average yearly salary
    4. Overall average yearly salary
Additional requirements:
    - Only include companies with at least 10 postings that have a 
      yearly salary.
    - Sort by company average salary, highest first.

Step 1 — Calculate the overall average
Before writing the main query, let's isolate the benchmark.

Write a query that calculates:

AVG(salary_year_avg)

From job_postings_fact, using these filters:
    - job_title_short = 'Data Engineer'
    - job_posted_date is in 2023.
    - salary_year_avg IS NOT NULL.
*/
SELECT
    AVG(salary_year_avg) overall_salary_average
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Engineer'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
    AND salary_year_avg IS NOT NULL

/*
Step 2 — Calculate each company's average

Now write a query that returns:
    - company_id
    - COUNT(*) AS job_count
    - AVG(salary_year_avg) AS company_average_salary
Use the same three filters.

Group by company_id.
*/

SELECT
    company_id,
    COUNT(*) AS job_count,
    AVG(salary_year_avg) AS company_average_salary
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Engineer'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
    AND salary_year_avg IS NOT NULL
GROUP BY
    company_id

/*
Your query now produces one row per company, with:
    - company_id
    - Number of Data Engineer postings with reported yearly salaries.
    - Average yearly salary for that company.
Notice that because you filtered out NULL salaries in WHERE, 
COUNT(*) counts only postings with a reported yearly salary.

Step 3 — Add the salary benchmark
Now combine what you've written.

Use your company-level query as the main query and add a scalar subquery in 
HAVING to compare each company's average against the overall average 
you calculated in Step 1.

Also add the requirement:

- At least 10 postings with a yearly salary.

Keep the grouping by company_id.

Now finish the query:
    1. Add COUNT(*) >= 10 to HAVING.
    2. Join company_dim to retrieve the company name.
    3. Include the overall average salary as a column in the final output (you can reuse the scalar subquery in SELECT).
    4. Sort by company_average_salary DESC.
*/

SELECT
    company.name,
    COUNT(*) AS job_count,
    AVG(job.salary_year_avg) AS company_average_salary,
    (
        SELECT
            AVG(salary_year_avg) 
        FROM
            job_postings_fact
        WHERE
            job_title_short = 'Data Engineer'
            AND EXTRACT(YEAR FROM job_posted_date) = 2023
            AND salary_year_avg IS NOT NULL
    ) AS overall_salary_average
FROM
    job_postings_fact AS job
INNER JOIN
    company_dim AS company
    ON company.company_id = job.company_id
WHERE
    job_title_short = 'Data Engineer'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
    AND salary_year_avg IS NOT NULL
GROUP BY
    job.company_id,
    company.name
HAVING
    AVG(salary_year_avg) > (
        SELECT
            AVG(salary_year_avg) 
        FROM
            job_postings_fact
        WHERE
            job_title_short = 'Data Engineer'
            AND EXTRACT(YEAR FROM job_posted_date) = 2023
            AND salary_year_avg IS NOT NULL
    )
    AND COUNT(*) >= 10
ORDER BY
    company_average_salary DESC

-- As CTE
WITH overall_salary_average AS (
    SELECT
        AVG(salary_year_avg) AS average_salary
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
    AVG(job.salary_year_avg) AS company_average_salary,
    osa.average_salary
FROM
    job_postings_fact AS job
INNER JOIN
    company_dim AS company
    ON company.company_id = job.company_id
CROSS JOIN
    overall_salary_average AS osa
WHERE
    job_title_short = 'Data Engineer'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
    AND salary_year_avg IS NOT NULL
GROUP BY
    job.company_id,
    company.name,
    osa.average_salary
HAVING
    AVG(salary_year_avg) > osa.average_salary
    AND COUNT(*) >= 10
ORDER BY
    company_average_salary DESC


/*
Subquery Exercise 2
This one is a little different.

We'll identify companies that have job postings in at least 3 different 
job_title_short categories during 2023.

We'll eventually return:
    - Company name
    - Number of distinct job categories
    - Total job postings
    - Most recent posting date
    - Job categories
We'll use a subquery to identify qualifying companies.

Step #1
Let's start by calculating the number of distinct job categories per company. 
No subquery yet.

Your task: Write a query returning:
    - company_id
    - COUNT(DISTINCT job_title_short) as category_count
Filter to 2023 and group by company_id
*/

SELECT
    company_id,
    COUNT(DISTINCT job_title_short) AS category_count
FROM
    job_postings_fact
WHERE
    EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY
    company_id

/*
Step #2 — Identify qualifying companies
Now add a HAVING condition to keep only companies with at least 3 distinct job categories.
*/

SELECT
    company_id,
    COUNT(DISTINCT job_title_short) AS category_count
FROM
    job_postings_fact
WHERE
    EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY
    company_id
HAVING  
    COUNT(DISTINCT job_title_short) >= 3


/*
Step 3 — Turn it into a subquery
We'll use your working query as a subquery to identify qualifying companies.

The outer query will eventually retrieve the company statistics.

For now, write a query that returns:
    - company_id
    - company.name
    - category_count
Use your existing query as a subquery in the FROM clause, then join its result 
to company_dim.

Hint: Give the subquery an alias, such as company_categories.
*/

SELECT
    company_categories.company_id,
    company.name,
    company_categories.category_count
FROM
    (
        SELECT
            company_id,
            COUNT(DISTINCT job_title_short) AS category_count
        FROM
            job_postings_fact
        WHERE
            EXTRACT(YEAR FROM job_posted_date) = 2023
        GROUP BY
            company_id
        HAVING  
            COUNT(DISTINCT job_title_short) >= 3
    ) AS company_categories
INNER JOIN
    company_dim AS company
    ON company.company_id = company_categories.company_id
INNER JOIN
    job_postings_fact AS job
    ON job.company_id = company_categories.company_id
ORDER BY
    company.name

/*
Step 4
Now we'll expand the outer query to calculate:
    1. COUNT(*) — total job postings per company in 2023.
    2. MAX(job_posted_date) — most recent posting date.

We'll need to join job_postings_fact again in the outer query, 
using company_id, and group the outer results by company.

We still need one column: the actual category names (for example, Data Analyst, Data Engineer, Business Analyst).

PostgreSQL has an aggregate function called STRING_AGG() that can combine multiple text values into one string.

Its basic syntax is:
    STRING_AGG(column_name, ', ')
*/
SELECT
    company_categories.company_id,
    company.name,
    company_categories.category_count,
    COUNT(*) AS total_job_postings,
    MAX(job_posted_date) AS recent_posting_date,
    STRING_AGG(DISTINCT job.job_title_short, ', ')
FROM
    (
        SELECT
            company_id,
            COUNT(DISTINCT job_title_short) AS category_count
        FROM
            job_postings_fact
        WHERE
            EXTRACT(YEAR FROM job_posted_date) = 2023
        GROUP BY
            company_id
        HAVING  
            COUNT(DISTINCT job_title_short) >= 3
    ) AS company_categories
INNER JOIN
    company_dim AS company
    ON company.company_id = company_categories.company_id
INNER JOIN
    job_postings_fact AS job
    ON job.company_id = company_categories.company_id
WHERE 
    EXTRACT(YEAR FROM job.job_posted_date) = 2023
GROUP BY
    company_categories.company_id,
    company.name,
    company_categories.category_count
ORDER BY
    total_job_postings DESC

-- Normal form
SELECT
    company.name,
    COUNT(DISTINCT job.job_title_short) AS category_count,
    COUNT(*) AS total_job_postings,
    MAX(job.job_posted_date) AS recent_posting_date,
    STRING_AGG(DISTINCT job.job_title_short, ', ')
FROM
    job_postings_fact AS job
INNER JOIN
    company_dim AS company
    ON company.company_id = job.company_id
WHERE
    EXTRACT(YEAR FROM job.job_posted_date) = 2023
GROUP BY
    job.company_id,
    company.name
HAVING  
    COUNT(DISTINCT job.job_title_short) >= 3
ORDER BY
    total_job_postings DESC