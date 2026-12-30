/*
============================================================
SUBQUERIES AND CTEs — ORGANIZING SQL QUERIES
============================================================

1. SUBQUERIES
------------------------------------------------------------
WHAT IS A SUBQUERY?
    A subquery is a query nested inside another SQL query.

    It allows us to use the result of one query as input
    for another query.

BASIC SYNTAX:

    SELECT *
    FROM (
        SELECT *
        FROM table_name
        WHERE condition
    ) AS subquery_alias;

HOW IT WORKS:
    1. SQL executes the inner query.
    2. The inner query produces a result set.
    3. The outer query uses that result set as a source.
    4. The outer query can further filter, sort, or transform
       the returned data.

IMPORTANT RULES:
    - A subquery in the FROM clause requires an alias.
    - The outer query can reference the columns returned
      by the inner query.
    - A subquery can be used in SELECT, FROM, WHERE, and
      other SQL expressions.

------------------------------------------------------------
2. CTEs — COMMON TABLE EXPRESSIONS
------------------------------------------------------------
WHAT IS A CTE?
    A CTE is a named temporary result set defined using
    the WITH keyword.

    It allows us to organize a query into separate,
    readable sections.

BASIC SYNTAX:

    WITH cte_name AS (
        SELECT *
        FROM table_name
        WHERE condition
    )
    SELECT *
    FROM cte_name;

HOW IT WORKS:
    1. WITH introduces the CTE.
    2. The CTE name identifies the temporary result set.
    3. AS defines the query that produces the result.
    4. The main query references the CTE by its name.

IMPORTANT RULES:
    - A CTE is available only within the statement in which
      it is defined.
    - Multiple CTEs can be defined in the same WITH clause.
    - CTEs can reference previously defined CTEs.
    - A CTE does not create a permanent database table.

------------------------------------------------------------
3. SUBQUERY VS. CTE
------------------------------------------------------------

SUBQUERY:
    - Defined inside another query.
    - Useful for nesting query logic.
    - Can make complex queries harder to read when deeply
      nested.

CTE:
    - Defined at the beginning using WITH.
    - Gives a name to a query result.
    - Often makes complex queries easier to read and organize.

IMPORTANT:
    Both approaches can produce the same result.
    The choice often depends on readability and query structure.

============================================================
*/

/*
------------------------------------------------------------
SUBQUERY — JANUARY JOB POSTINGS
------------------------------------------------------------

PURPOSE:
Retrieve job postings created during January.

LOGIC:
- The inner query filters job_postings_fact for January.
- The outer query retrieves the result returned by
the inner query.
- The subquery is assigned the alias january_jobs.

*/

SELECT *
FROM ( -- SubQuery starts here
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
) AS january_jobs;
-- SubQuery ends here

/*
------------------------------------------------------------
CTE — JANUARY JOB POSTINGS
------------------------------------------------------------

PURPOSE:
Retrieve job postings created during January.

LOGIC:
- WITH defines a CTE named january_jobs.
- The CTE filters job_postings_fact for January.
- The main query retrieves all records from the CTE.

*/
WITH january_jobs AS ( -- CTE starts here
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
) -- CTE ends here
SELECT * FROM january_jobs

/*
------------------------------------------------------------
SUBQUERY — COMPANIES WITH NO-DEGREE JOB POSTINGS
------------------------------------------------------------

PURPOSE:
Find companies that have job postings that do not require
a degree.

LOGIC:
    - The subquery retrieves company IDs where
      job_no_degree_mention is TRUE.
    - IN checks whether each company_id exists in the
      subquery result.
    - The main query returns the matching company IDs and names.

*/
SELECT 
    company_id,
    name AS company_name
FROM
    company_dim
WHERE
    company_id IN (
        SELECT
            company_id
        FROM
            job_postings_fact
        WHERE
            job_no_degree_mention = true
    )

/*

------------------------------------------------------------
CTE — JOB POSTINGS BY COMPANY
------------------------------------------------------------

PURPOSE:
Find companies with the most job postings.

LOGIC:
    - The CTE counts job postings for each company_id.
    - The main query joins the CTE with company_dim.
    - Returns company names alongside their total job counts.
    - Results are ordered from highest to lowest job count.

*/
WITH job_postings_by_company AS ( 
    SELECT 
        company_id,
        COUNT(*) AS job_count
    FROM 
        job_postings_fact
    GROUP BY
        company_id
) 

SELECT 
    co.name,
    jpbc.job_count
FROM 
    company_dim AS co
LEFT JOIN 
    job_postings_by_company AS jpbc
    ON jpbc.company_id = co.company_id
ORDER BY
    jpbc.job_count DESC