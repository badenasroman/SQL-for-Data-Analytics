
/*
============================================================
DATE AND TIME — CASTING AND TIME ZONE CONVERSION
============================================================

1. CASTING TIMESTAMPS TO DATES (::DATE)

    Converts a timestamp into a DATE value, removing the
    time portion (hours, minutes, and seconds).

    WHY USE IT?
        - Extract only the calendar date.
        - Group records by day, month, or year.
        - Compare dates without considering time.
        - Simplify date-based reports and analysis.

    SYNTAX:
        column_name::DATE

    ALTERNATIVE SYNTAX:
        CAST(column_name AS DATE)

    EXAMPLE:
        2026-12-12 14:30:00
        becomes
        2026-12-12

    IMPORTANT:
        - The original table column is not modified.
        - The conversion only affects the query result.
        - Compatible text values can also be cast to DATE.


2. TIME ZONE CONVERSION (AT TIME ZONE)

    Converts or interprets a timestamp according to
    a specified time zone.

    WHY USE IT?
        - Work with timestamps from different time zones.
        - Standardize dates and times for analysis.
        - Analyze events across geographical locations.
        - Display timestamps in a specific local time zone.

    SYNTAX:
        timestamp_column AT TIME ZONE 'time_zone'

    BEHAVIOR DEPENDS ON THE DATA TYPE:

    TIMESTAMP WITHOUT TIME ZONE:
        Interprets the timestamp as belonging to the
        specified time zone and returns TIMESTAMP WITH
        TIME ZONE.

    TIMESTAMP WITH TIME ZONE:
        Converts the existing instant to the specified
        time zone and returns TIMESTAMP WITHOUT TIME ZONE.

    TIME ZONE EXAMPLES:
        'UTC'
        'EST'
        'America/New_York'
        'America/Los_Angeles'

    IMPORTANT:
        - EST represents a fixed UTC-5 offset.
        - EST does not account for daylight saving time.
        - America/New_York automatically accounts for
          daylight saving time.
        - PostgreSQL supports named time zones through
          its time zone database.

============================================================
*/

/*
NO CAST
*/
SELECT 
    job_title_short AS title,
    job_location AS location,
    job_posted_date AS date_posted
FROM
    job_postings_fact
LIMIT 5;

/*
DATE: CAST TIMESTAMP TO DATE
Convert job_posted_date to DATE, removing the time portion.
*/
SELECT 
    job_title_short AS title,
    job_location AS location,
    job_posted_date::DATE AS date_posted
FROM
    job_postings_fact
LIMIT 5;


/*
TIME ZONE CONVERSION
Interpret or convert job_posted_date using the EST time zone.
*/
SELECT 
    job_title_short AS title,
    job_location AS location,
    job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EST' AS date_posted
FROM
    job_postings_fact
LIMIT 5;

/*
============================================================
EXTRACT — RETRIEVING DATE/TIME COMPONENTS
============================================================

WHAT IS EXTRACT?
    EXTRACT retrieves a specific component from a date or
    timestamp, such as the year, month, day, hour, or minute.

SYNTAX:
    EXTRACT(field FROM source)

    field:
        The date/time component to retrieve.

    source:
        The date or timestamp column.

COMMON FIELDS:
    YEAR        — Year
    MONTH       — Month (1–12)
    DAY         — Day of the month (1–31)
    HOUR        — Hour (0–23)
    MINUTE      — Minute (0–59)
    SECOND      — Seconds

WHY USE IT?
    EXTRACT is useful for analyzing date/time data by specific
    components, such as grouping job postings by month,
    comparing posting activity across years, or analyzing
    posting times.

IMPORTANT:
    EXTRACT returns a numeric value. For example, extracting
    MONTH returns 1 for January, 2 for February, and so on.

    It does not modify the original date/time column.
============================================================
*/

/* 
EXTRACT MONTH
Retrieve the month from each job posting date. 
*/
SELECT
    COUNT(job_id) AS job_count,
    EXTRACT(MONTH FROM job_posted_date) AS month_no,
    TO_CHAR(job_posted_date, 'FMMonth') AS month_name
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
GROUP BY
    month_no,
    month_name
ORDER BY
    month_no;


/*
    Create job postings results based on each month
*/
WITH monthly_calendar AS (
    SELECT
        month_start::DATE AS month_start_date,
        (month_start + INTERVAL '1 month' - INTERVAL '1 day')::DATE
        AS month_end_date,
        ROW_NUMBER() OVER (ORDER BY month_start) AS month_number
    FROM
        GENERATE_SERIES(
            DATE '2023-01-01',
            DATE '2023-12-31',
            INTERVAL '1 month'
        ) AS month_start
),
job_postings_count AS(
    SELECT  
        DATE_TRUNC('month', job_posted_date)::DATE AS month_start_date,
        COUNT(*) AS job_postings_count
    FROM
        job_postings_fact
    WHERE   
        EXTRACT(YEAR FROM job_posted_date) = 2023
        AND 
        job_title_short = 'Data Analyst'
    GROUP BY
        month_start_date
)
SELECT 
    mc.month_number,
    mc.month_start_date AS earliest_post_date,
    mc.month_end_date AS earliest_post_date,
    job.job_postings_count
FROM
    monthly_calendar AS mc
LEFT JOIN
    job_postings_count AS job
    ON job.month_start_date = mc.month_start_date
ORDER BY
    mc.month_number;

/*
    CREATE JOB TABLES BY MONTH
*/
CREATE TABLE january_jobs AS 
    SELECT
        *
    FROM
        job_postings_fact
    WHERE   
        EXTRACT(MONTH FROM job_posted_date) = 1
    ORDER BY
        job_posted_date;

CREATE TABLE february_jobs AS 
    SELECT
        *
    FROM
        job_postings_fact
    WHERE   
        EXTRACT(MONTH FROM job_posted_date) = 2
    ORDER BY
        job_posted_date;

CREATE TABLE march_jobs AS 
    SELECT
        *
    FROM
        job_postings_fact
    WHERE   
        EXTRACT(MONTH FROM job_posted_date) = 3
    ORDER BY
        job_posted_date;


SELECT * FROM march_jobs;