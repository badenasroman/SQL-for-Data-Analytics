/*
Practice Problem 1
Question:
Write a query to find the average salary both yearly (salary_year_avg) and
hourly (salary_hour_avg) for job postings that were posted after June 1, 2023.
Group the results by job schedule type.
*/
SELECT 
    AVG(salary_year_avg) AS yearly_salary_average,
    AVG(salary_hour_avg) AS hourly_salary_average,
    job_schedule_type
FROM 
    job_postings_fact
WHERE
    job_posted_date > '2023-06-01'
GROUP BY
    job_schedule_type;


/*
Practice Problem 2
Question:
Write a query to count the number of job postings for each month in 2023,
adjusting the job_posted_date to be in 'America/New_York' time zone before
extracting (hint) the month. Assume the job_posted_date is stored in UTC.
Group by and order by the month.
*/
SELECT 
    COUNT(job_id) AS job_count,
    EXTRACT(MONTH FROM (
        job_posted_date 
        AT TIME ZONE 'UTC' 
        AT TIME ZONE 'America/New_York'
    )) AS month_no
FROM 
    job_postings_fact
WHERE
    EXTRACT(YEAR FROM (
        job_posted_date 
        AT TIME ZONE 'UTC' 
        AT TIME ZONE 'America/New_York'
    )) = 2023
GROUP BY
    month_no
ORDER BY
    month_no;

/*
Practice Problem 3
Question:
Write a query to find companies (include company name) that have posted jobs
offering health insurance, where these postings were made in the second
quarter of 2023. Use date extraction to filter by quarter.
*/

SELECT 
    co.name,
    job.job_title_short,
    job.job_posted_date
FROM 
    job_postings_fact AS job
LEFT JOIN
    company_dim AS co
    ON co.company_id = job.company_id
WHERE 
    EXTRACT(QUARTER FROM job.job_posted_date) = 2
    AND EXTRACT(YEAR FROM job.job_posted_date) = 2023
    AND job.job_health_insurance = true;


/*
============================================================
Practice Problem 4 — Monthly Salary Analysis 🌶️🌶️🌶️
============================================================

Question:
For Data Analysts and Data Engineers, calculate the average
yearly salary for each month in 2023.

Include:
    - job_title_short
    - Month number
    - Month name
    - Average yearly salary
    - Number of job postings with a yearly salary

Requirements:
    - Use EXTRACT() and TO_CHAR().
    - Group by job title and month.
    - Order chronologically by month, then by average salary
      descending.
*/
SELECT 
    job_title_short,
    EXTRACT(MONTH FROM job_posted_date) AS month_no,
    TO_CHAR(job_posted_date, 'FMMonth') AS month_name,
    ROUND(AVG(salary_year_avg), 2) AS yearly_salary_average,
    COUNT(salary_year_avg) AS postings_with_yearly_salary
FROM job_postings_fact
WHERE 
    (job_title_short = 'Data Analyst'
    OR job_title_short = 'Data Engineer')
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY
    job_title_short,
    month_no
ORDER BY
    month_no,
    yearly_salary_average DESC;


/*
============================================================
Practice Problem 5 — The Quarter Showdown 🌶️🌶️🌶️🌶️
============================================================

Question:
Find the job schedule type with the highest number of postings
offering health insurance in each quarter of 2023.

Include:
    - Quarter
    - job_schedule_type
    - Job count

Requirements:
    - Filter for postings offering health insurance.
    - Extract the quarter from job_posted_date.
    - Group by quarter and job schedule type.
    - Return only the highest-count schedule type per quarter.
    - Include ties.
*/
WITH quarterly_counts AS (
    SELECT 
        EXTRACT(QUARTER FROM job_posted_date) AS quarter,
        job_schedule_type,
        COUNT(job_schedule_type) AS job_postings_count
    FROM
        job_postings_fact
    WHERE 
        job_health_insurance = true
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
        AND job_schedule_type IS NOT NULL
    GROUP BY
        quarter,
        job_schedule_type
)
SELECT
    quarter,
    RANK() OVER (
        PARTITION BY quarter
        ORDER BY job_postings_count DESC
    ) AS schedule_rank,
    job_postings_count,
    job_schedule_type
FROM
    quarterly_counts
ORDER BY
    quarter,
    schedule_rank;


/*
============================================================
Practice Problem 6 — New York Time Zone Challenge 🌶️🌶️🌶️🌶️
============================================================

Question:
Count Data Analyst job postings by day of the week in 2023,
using 'America/New_York' time.

Assume job_posted_date is stored in UTC as
TIMESTAMP WITHOUT TIME ZONE.

Include:
    - Day number
    - Day name
    - Job count

Requirements:
    - Convert the timestamp to New York time before extracting
      the day of the week.
    - Group by day.
    - Order from Sunday through Saturday.
*/
-- 52 Weeks 
WITH weekly_calendar AS (
    SELECT
        week_start::date AS week_start_date,
        (week_start::date + 6) AS week_end_date,
        ROW_NUMBER() OVER (ORDER BY week_start) AS week_number
    FROM
        GENERATE_SERIES(
            DATE '2023-01-02',
            DATE '2023-12-25',
            INTERVAL '1 week'
        ) AS week_start
),
weekly_job_counts AS (
    SELECT
        DATE_TRUNC(
            'week',
            job_posted_date 
            AT TIME ZONE 'UTC'
            AT TIME ZONE 'America/New_York'
        )::date AS week_start_date,
        COUNT(*) AS job_postings_count
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(
            YEAR FROM (
                job_posted_date AT TIME ZONE 'UTC'
                    AT TIME ZONE 'America/New_York'
            )
        ) = 2023
    GROUP BY
        week_start_date
)
SELECT
    wc.week_number,
    TO_CHAR(wc.week_start_date, 'FMMonth DD, YYYY') AS earliest_post_date,
    TO_CHAR(wc.week_end_date, 'FMMonth DD, YYYY') AS latest_post_date,
    COALESCE(wjc.job_postings_count, 0) AS job_postings_count
FROM
    weekly_calendar AS wc
LEFT JOIN
    weekly_job_counts AS wjc
    ON wc.week_start_date = wjc.week_start_date
ORDER BY
    wc.week_number;


/*
============================================================
Practice Problem 7 — Company Posting Patterns 🌶️🌶️🌶️🌶️🌶️
============================================================

Question:
Find the top 5 companies with the most job postings during
the second half of 2023 (July through December).

Include:
    - Company name
    - Number of job postings
    - Average yearly salary
    - Earliest posting date
    - Latest posting date

Requirements:
    - Join job_postings_fact with company_dim.
    - Use date filtering.
    - Group by company.
    - Only include companies with at least 10 postings.
    - Order by job count descending.
    - Return the top 5 companies.
*/
SELECT 
    co.name,
    STRING_AGG(DISTINCT job_country, ', ') AS countries,
    COUNT(*) AS job_postings_count,
    AVG(job.salary_year_avg) AS yearly_salary_average,
    MIN(job.job_posted_date) AS earliest_posted_date,
    MAX(job.job_posted_date) AS latest_posted_date
FROM 
    job_postings_fact AS job
LEFT JOIN
    company_dim AS co
    ON co.company_id = job.company_id
WHERE
    EXTRACT(YEAR FROM job.job_posted_date) = 2023
    AND
    EXTRACT(MONTH FROM job.job_posted_date) >= 7
GROUP BY
    co.company_id,
    co.name
HAVING 
    COUNT(*) >= 10
ORDER BY
    job_postings_count DESC
FETCH FIRST 5 ROWS ONLY;