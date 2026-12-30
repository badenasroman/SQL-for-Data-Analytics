/*
============================================================
UNION
============================================================

Combines the result sets of two or more SELECT statements
into a single result set.

HOW IT WORKS:
    - Appends the rows from each SELECT statement.
    - Removes duplicate rows from the combined result.
    - Rows are considered duplicates only when all selected
      column values are identical.

REQUIREMENTS:
    - Each SELECT must return the same number of columns.
    - Corresponding columns must have compatible data types.
    - Columns must appear in the same order.

SYNTAX:
    SELECT column1, column2
    FROM table1

    UNION

    SELECT column1, column2
    FROM table2;

VARIANT — UNION ALL:
    - Combines result sets just like UNION.
    - Keeps all rows, including identical duplicates.
    - Does not perform duplicate removal.
    - Generally faster than UNION.

- UNION combines the results and removes rows that are identical across 
  all five selected columns.
- UNION ALL combines the results and keeps every row, including identical duplicates.

============================================================
*/

WITH january_jobs AS ( 
    SELECT 
        job_id,
        company_id,
        job_title_short,
        job_title,
        TO_CHAR(job_posted_date, 'FMMonth') AS month_name
    FROM 
        job_postings_fact
    WHERE 
        EXTRACT(MONTH FROM job_posted_date) = 1
), 
february_jobs AS ( 
    SELECT 
        job_id,
        company_id,
        job_title_short,
        job_title,
        TO_CHAR(job_posted_date, 'FMMonth') AS month_name
    FROM 
        job_postings_fact
    WHERE 
        EXTRACT(MONTH FROM job_posted_date) = 2
), 
march_jobs AS ( 
    SELECT 
        job_id,
        company_id,
        job_title_short,
        job_title,
        TO_CHAR(job_posted_date, 'FMMonth') AS month_name
    FROM 
        job_postings_fact
    WHERE 
        EXTRACT(MONTH FROM job_posted_date) = 3
)
SELECT * FROM january_jobs
UNION 
SELECT * FROM february_jobs
UNION 
SELECT * FROM march_jobs