/*
============================================================
CASE — CONDITIONAL LOGIC IN SQL
============================================================

WHAT IS CASE?
    CASE is a conditional expression that evaluates conditions
    and returns a value based on the first condition that
    evaluates to TRUE.

    It allows us to create calculated columns and categorize
    records based on specified criteria.

BASIC SYNTAX:

    CASE
        WHEN condition_1 THEN result_1
        WHEN condition_2 THEN result_2
        WHEN condition_3 THEN result_3
        ELSE default_result
    END AS column_alias

HOW IT WORKS:
    1. SQL evaluates the first WHEN condition.
    2. If TRUE, it returns the corresponding THEN value.
    3. If FALSE, SQL evaluates the next WHEN condition.
    4. If no conditions are TRUE, ELSE provides the default.
    5. END closes the CASE expression.

IMPORTANT RULES:
    - Conditions are evaluated from top to bottom.
    - The first matching condition determines the result.
    - ELSE is optional. Without it, unmatched records return NULL.
    - All THEN and ELSE results must have compatible data types.
    - CASE can be used in SELECT, WHERE, ORDER BY, and other
      SQL expressions.

COMMON USES:
    - Categorizing records.
    - Creating labels based on conditions.
    - Grouping data into meaningful categories.
    - Assigning custom values to records.
    - Building conditional calculations.

EXAMPLE:

    CASE
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category

    Result:
        Anywhere      → Remote
        New York, NY  → Local
        Other values  → Onsite

REMEMBER:
    CASE does not filter or remove records.
    It evaluates conditions and returns a value for each record.
============================================================
*/

/*
------------------------------------------------------------
JOB LOCATION CLASSIFICATION
------------------------------------------------------------
PURPOSE:
    Classify job postings into Remote, Local, or Onsite
    categories using their job_location.

OUTPUT:
    - Job title
    - Job location
    - Calculated location category

CONCEPT:
    CASE creates a new calculated column without modifying
    the original table.
------------------------------------------------------------
*/
SELECT 
    job_title_short,
    job_location,
    CASE 
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category
FROM
    job_postings_fact
LIMIT 100;


/*
------------------------------------------------------------
JOB POSTINGS BY LOCATION CATEGORY
------------------------------------------------------------

PURPOSE:
Count the number of job postings in each location
category.

LOGIC:
- CASE assigns each posting to a location category.
- GROUP BY combines postings belonging to each category.
- COUNT(job_id) counts the job postings.
- ORDER BY sorts categories from highest to lowest count.
------------------------------------------------------------
*/
SELECT 
    COUNT(job_id) AS number_of_jobs,
    CASE 
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category
FROM
    job_postings_fact
GROUP BY    
    location_category
ORDER BY
    number_of_jobs DESC
LIMIT 100;