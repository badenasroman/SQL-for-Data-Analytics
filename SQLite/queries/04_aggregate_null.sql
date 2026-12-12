/*
    Aggregation

    Aggregation Functions: These functions compute a single result from input
    values.
    - SUM(): Adds together all values in a specific column.
    - COUNT(): Counts the number of rows that match a specified criterion.
    - AVG(): Calculates the average value of a numeric column.
    - MAX(): Finds the maximum value in a set of values.
    - MIN(): Finds the minimum value in a set of values.
*/

-- SUM: Calculate the total of all non-NULL yearly salaries.
-- COUNT(*): Count all rows, including those with NULL salaries.
SELECT 
    SUM(salary_year_avg) AS salary_sum,
    COUNT(*) AS count_rows
FROM
    job_postings_fact;


-- COUNT(DISTINCT): Count the unique job titles, excluding NULL values.
SELECT 
    COUNT(DISTINCT job_title_short) AS job_type_total
FROM
    job_postings_fact;


-- AVG: Calculate the average yearly salary, excluding NULL values.
-- MIN: Retrieve the lowest specified yearly salary.
-- MAX: Retrieve the highest specified yearly salary.
-- WHERE: Filter the rows to include only Data Analyst job postings.
SELECT 
    AVG(salary_year_avg) AS salary_avg,
    MIN(salary_year_avg) AS salary_min,
    MAX(salary_year_avg) AS salary_max
FROM
    job_postings_fact
WHERE 
    job_title_short = 'Data Analyst';


/*
GROUP BY:
    Group job postings by job title.
    Aggregate functions calculate their results separately
    for each job title.

COUNT:
    Count the non-NULL job_title_short values in each group.

AVG, MIN, MAX:
    Calculate the average, minimum, and maximum yearly salary
    for each job title, excluding NULL salary values.

HAVING:
    Filter the groups created by GROUP BY.
    Keep only job titles with more than 1,000 postings.

ORDER BY DESC:
    Sort the results by average yearly salary,
    from highest to lowest.
*/
SELECT 
    job_title_short AS jobs,
    COUNT(job_title_short) AS job_count,
    AVG(salary_year_avg) AS salary_avg,
    MIN(salary_year_avg) AS salary_min,
    MAX(salary_year_avg) AS salary_max
FROM
    job_postings_fact
GROUP BY 
    job_title_short
HAVING
    job_count > 1000
ORDER BY
    salary_avg DESC;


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
    SUM(hours_spent) AS total_hours,
    hours_rate AS rate_original,
    SUM(hours_rate * hours_spent) AS project_original_cost,
    hours_rate + 5 AS rate_hike,
    SUM(hours_spent * (hours_rate + 5)) AS project_projected_cost
FROM 
    invoices_fact
GROUP BY
    project_id;


/*
IS NOT NULL:
    Exclude rows where salary_year_avg contains NULL.
    NULL represents a missing or unknown value, not zero.
    This ensures that only job postings with a specified yearly salary
    are included in the results.

ORDER BY:
    Sort the results by salary_year_avg in ascending order
    (lowest to highest).
*/
SELECT
    job_title_short,
    job_location,
    job_via,
    salary_year_avg
FROM
    job_postings_fact
WHERE 
    salary_year_avg IS NOT NULL
ORDER BY
    salary_year_avg;