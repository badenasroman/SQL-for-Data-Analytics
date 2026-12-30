/* ============================================================================
Lesson 1 — Aggregation by category
Let's start with something familiar.

Imagine we want to know how many job postings each company has.

We already know how to count all job postings:
*/
SELECT
    COUNT(*) AS total_job_postings
FROM
    job_postings_fact;

/*
This produces one number: the total number of records.

But what if we want a separate count for every company?

Step 1 — Introduce GROUP BY
*/
SELECT
    company_id,
    COUNT(*) AS job_count
FROM
    job_postings_fact
GROUP BY
    company_id;

/*
The important difference is:
    - COUNT(*) counts records.
    - GROUP BY company_id tells PostgreSQL to perform that count separately for each 
      company.
Imagine the result:
    company_id	job_count
           100	       25
           200	        8
           300	       40
           400	       12
Each row represents one company.

This is important because our first CTE in Exercise 1 will need to produce 
exactly this kind of result.

Step 2 — Calculate multiple statistics
We don't have to stop at counting.

We can calculate several statistics for each company:
*/
SELECT
    company_id,
    COUNT(*) AS job_count,
    AVG(salary_year_avg) AS average_salary,
    MAX(salary_year_avg) AS highest_salary,
    MIN(salary_year_avg) AS lowest_salary
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NOT NULL
GROUP BY
    company_id
ORDER BY
    job_count DESC

/*
Now each company has its own:
    - Number of job postings.
    - Average yearly salary.
    - Highest yearly salary.
    - Lowest yearly salary.
Notice that we haven't used a CTE or subquery yet.

We're learning how to produce the intermediate result that we'll eventually 
put inside one.

Step 3 — Your first exercise
Let's make a small adjustment to the previous query.

----------------------------------------------------
Practice 1 — Data Analyst company statistics
----------------------------------------------------

Find the statistics for each company that posted Data Analyst jobs during 2023.

Return:
    1. company_id
    2. Number of job postings.
    3. Average yearly salary.
    4. Highest yearly salary.
Requirements:
    - Only Data Analyst positions.
    - Only postings from 2023.
    - Group the results by company.
    - Sort by job count, highest first.
Don't use a CTE or subquery yet. Just a regular SELECT.
*/
SELECT
    company_id,
    COUNT(*) AS job_count,
    AVG(salary_year_avg) AS average_salary,
    MAX(salary_year_avg) AS highest_salary
FROM
    job_postings_fact
WHERE 
    job_title_short = 'Data Analyst'
    AND
    EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY
    company_id
ORDER BY
    job_count DESC;


/* ============================================================================
Lesson 2 — Filtering aggregated results with HAVING

In Lesson 1, we learned how to calculate statistics for each company using GROUP BY.

Now imagine we want to see only companies that have at least 10 Data Analyst job postings.

How would we do that?
Step 1 — Why WHERE isn't enough
Consider this query:
*/
SELECT
    company_id,
    COUNT(*) AS job_count
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
GROUP BY
    company_id;

/*
The WHERE clause filters individual records before PostgreSQL groups them.

But now we want to filter based on the result of COUNT(*).

That's where HAVING comes in.

Step 2 — Introduce HAVING
*/
SELECT
    company_id,
    COUNT(*) AS job_count,
    AVG(salary_year_avg) AS yearly_salary_average
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
GROUP BY
    company_id
HAVING
    COUNT(*) >= 10
    AND
    AVG(salary_year_avg) > 85000
ORDER BY
    yearly_salary_average 

/*
Tells PostgreSQL to keep only groups whose count is at least 10 and average yearly salary 
per company of more than $85,000.00.

The important distinction:
WHERE	                      HAVING
Filters individual records	  Filters groups
Applied before GROUP BY	      Applied after GROUP BY
Can filter job_title_short	  Can filter COUNT(*)
*/

/*
Step 3 — Your practice exercise
Your turn
Practice 2 — High-volume Data Analyst employers

Using the same approach from Practice 1, find companies that:
    - Posted Data Analyst jobs during 2023.
    - Have at least 50 job postings.
    Return:
        1. company_id
        2. Number of job postings.
        3. Average yearly salary.
        4. Highest yearly salary.
        Sort by job count, highest first.

    Requirements:
        - Use WHERE to filter the job title and year.
        - Use GROUP BY to group by company.
        - Use HAVING to filter companies based on their posting count.
        - No CTEs or subqueries yet.
*/
SELECT
    company_id,
    COUNT(*) AS job_count,
    AVG(salary_year_avg) AS average_salary,
    MAX(salary_year_avg) AS highest_salary
FROM
    job_postings_fact
WHERE
    EXTRACT(YEAR FROM job_posted_date) = 2023
    AND
    job_title_short = 'Data Analyst'
GROUP BY
    company_id
HAVING
    COUNT(*) >= 50
ORDER BY
    job_count DESC


/* ============================================================================
Lesson 3 — Combining tables with JOINs
Now we're moving toward the original exercises.

So far, we've been retrieving company_id. But the actual company name lives
in another table: company_dim.

Let's learn how to retrieve it.

Step 1 — Understand the relationship
Our two tables:

job_postings_fact
job_id | company_id | job_title_short
-------+------------+----------------
101    | 10         | Data Analyst
102    | 20         | Data Engineer
103    | 10         | Data Analyst
104    | 30         | Data Analyst

company_dim
company_id | name
-----------+----------
10         | Google
20         | Amazon
30         | Microsoft

Notice that company_id exists in both tables.
It's the column that allows us to connect them.

Step 2 — Introduce INNER JOIN
*/
SELECT
    job.job_id,
    job.company_id,
    company.name AS company_name
FROM
    job_postings_fact AS job
INNER JOIN
    company_dim AS company
    ON job.company_id = company.company_id;

/* ----------------------------------------------------------------------------
The result:
job_id | company_id | company_name
-------+------------+--------------
101    | 10         | Google
102    | 20         | Amazon
103    | 10         | Google
104    | 30         | Microsoft

Notice that Google appears twice because it has two job postings.
That's expected. Each job posting is still its own record.

Step 3 — Combine JOIN with GROUP BY
Now we can calculate the number of job postings per company while retrieving
the company name.
---------------------------------------------------------------------------- */
SELECT 
    company.name,
    COUNT(*) AS job_count -- COUNT
FROM 
    job_postings_fact AS job
INNER JOIN -- JOIN
    company_dim AS company
    ON company.company_id = job.company_id
GROUP BY -- GROUP BY
    company.company_id,
    company.company_name
ORDER BY
    job_count DESC

/*
We have now combined three concepts:
    1. JOIN connects the tables.
    2. GROUP BY creates one group per company.
    3. COUNT(*) calculates the number of postings in each group.

Notice that we group by both company_id and company.name. 
This keeps companies with identical names separate.
*/

/* ----------------------------------------------------------------------------
Step 4 — Your practice exercise
Your turn

Practice 3 — Company Data Analyst statistics
Build on your previous exercises.
Find companies with at least 50 Data Analyst job postings during 2023.

Return:
    1. Company name.
    2. Number of job postings.
    3. Average yearly salary.
    4. Highest yearly salary.

Requirements:
    - Join job_postings_fact with company_dim.
    - Filter Data Analyst positions from 2023.
    - Group by company.
    - Use HAVING to keep companies with at least 50 postings.
    - Sort by job count, highest first.

No CTEs or subqueries yet.
---------------------------------------------------------------------------- */
SELECT 
    company.name AS company_name,
    COUNT(*) AS job_count,
    AVG(salary_year_avg) AS average_salary,
    MAX(salary_year_avg) AS highest_salary
FROM 
    job_postings_fact AS job
INNER JOIN 
    company_dim AS company
    ON company.company_id = job.company_id
WHERE 
    job.job_title_short = 'Data Analyst'  
    AND
    EXTRACT(YEAR FROM job.job_posted_date) = 2023
GROUP BY 
    company.company_id,
    company.name
HAVING
    COUNT(*) >= 50
ORDER BY
    job_count DESC;


/* ============================================================================
Lesson 4 — Subqueries

1. What is a subquery?
    A subquery is simply a SQL query nested inside another SQL query.
    Think of it as asking the database two questions:
    1. What is the overall average salary?
    2. Which companies have an average salary higher than that value?

    The first question is answered by the inner query. The second is answered
    by the outer query.

2. A simple example
    Let's calculate the overall average yearly salary for Data Analyst
    postings in 2023:
*/
SELECT
    AVG(salary_year_avg) AS overall_average_salary
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023;
/*
This query returns one value: the overall average salary.

Now imagine we want to find individual postings with salaries higher than that average.

We can put the first query inside the second query:
*/
SELECT
    job_id,
    job_title_short,
    salary_year_avg
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
    AND salary_year_avg > (
        SELECT
            AVG(salary_year_avg) 
        FROM
            job_postings_fact
        WHERE
            job_title_short = 'Data Analyst'
            AND EXTRACT(YEAR FROM job_posted_date) = 2023
    )
ORDER BY
    salary_year_avg;

/*
3. What is happening?
    Focus on this part:
*/

AND salary_year_avg > (
    SELECT
        AVG(salary_year_avg)
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
)

/*
The inner query calculates one number. The outer query uses that number in its WHERE condition.

In other words:

    Inner query
        ↓
    Calculate overall average salary
        ↓
    Outer query
        ↓
    Return postings with salaries above that average

The parentheses contain the subquery.
*/

/* ----------------------------------------------------------------------------
4. Your practice
    Before we move on, try this one.

    Practice 1 — Above-average salaries
    Find all Data Analyst postings from 2023 whose yearly salary is higher
    than the overall average yearly salary for Data Analyst postings in 2023.

    Include:
    - job_id
    - job_title_short
    - salary_year_avg

    Use a subquery inside WHERE.
---------------------------------------------------------------------------- */
SELECT
    job_id,
    job_title_short,
    salary_year_avg
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
    AND salary_year_avg > (
        SELECT
            AVG(salary_year_avg) 
        FROM
            job_postings_fact
        WHERE
            job_title_short = 'Data Analyst'
            AND EXTRACT(YEAR FROM job_posted_date) = 2023
    );

/* ----------------------------------------------------------------------------
Lesson 4 — Practice 2
Let's add one small step.
Find companies whose average yearly salary for Data Analyst postings in 2023
is higher than the overall average yearly salary for those postings.

Include:
    - Company name
    - Number of postings with a yearly salary
    - Company's average yearly salary

Requirements:
    1. Use job_postings_fact and company_dim.
    2. Only Data Analyst postings from 2023.
    3. Only count postings with a non-NULL salary_year_avg.
    4. Use a subquery in HAVING to compare each company's average against the
    overall average.

No CTEs. Try it yourself, and I'll review your query.
---------------------------------------------------------------------------- */
SELECT
    company.name,
    COUNT(*) AS job_count,
    AVG(salary_year_avg)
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
    job.company_id,
    company.name
HAVING
    AVG(job.salary_year_avg) > (
        SELECT
            AVG(salary_year_avg) 
        FROM
            job_postings_fact
        WHERE
            job_title_short = 'Data Analyst'
            AND EXTRACT(YEAR FROM job_posted_date) = 2023
            AND salary_year_avg IS NOT NULL
    )
ORDER BY
    job_count DESC;

/* 
Lesson 4 — Subqueries in FROM
So far, we've used subqueries to produce a value for comparison.

Now let's use a subquery to produce an entire result set that the outer
query can treat like a table.

1. Start with a regular query
    Suppose we want to count job postings per company:
*/
SELECT
    company_id,
    COUNT(*) AS job_count
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
GROUP BY
    company_id;

/* 
This returns multiple rows, one per company.

2. Put that query inside FROM
*/
SELECT
    company_stats.company_id,
    company_stats.job_count
FROM (
    SELECT
        company_id,
        COUNT(*) AS job_count
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
    GROUP BY
        company_id
) AS company_stats;

/* 
Notice what's happening:
    - The inner query calculates the posting count for each company.
    - The outer query reads the inner query's result as if it were a table.
    - company_stats is the alias we give that temporary result.

Think of the structure this way:
    Inner query
    Produces a result with company_id and job_count.
    Outer query
    Uses that result as company_stats.

Important: A subquery in FROM must have an alias in PostgreSQL. Here, that
alias is company_stats.

3. Your practice
    Let's make one small modification.
    Using the same inner query, return only companies with at least 50 Data
    Analyst postings in 2023.

    Requirements:
        - Keep the inner query responsible for calculating each company's
          posting count.
        - Use the outer query to filter companies.
        - Return company_id and job_count.
        - Sort by job_count descending.

    Hint: The outer query can use WHERE because job_count is now a column in
    the temporary result.

    Write it yourself and send me your query.
*/
SELECT
    company_stats.company_id,
    company.name,
    company_stats.job_count
FROM (
    SELECT
        company_id,
        COUNT(*) AS job_count
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
    GROUP BY
        company_id
) AS company_stats
LEFT JOIN
    company_dim AS company
    ON company.company_id = company_stats.company_id
WHERE
    company_stats.job_count >= 50
ORDER BY
    company_stats.job_count DESC

/* 
Why does this work?
The inner query has already calculated COUNT(*) and named the result
job_count.

The outer query can now treat job_count like an ordinary column. It doesn't
need HAVING because the outer query isn't grouping anything.

Compare the two approaches:
    Inside a grouped query                | Outside, using a subquery in FROM
    --------------------------------------+------------------------------------
    HAVING COUNT(*) >= 50                 | WHERE job_count >= 50

Both can filter companies by posting count, but they operate at different
levels.
*/

/* ============================================================================
   Lesson 4 — Subqueries in SELECT
   We've used subqueries in three places:
     - WHERE  — filter individual rows.
     - HAVING — filter groups.
     - FROM   — create a temporary result that behaves like a table.

   Now let's look at SELECT.

   1. The idea
      Suppose we want to see each company's average salary alongside the
      overall average salary for Data Analyst postings in 2023.
      The overall average is the same for every company. We can calculate it
      using a subquery directly inside SELECT.
   ============================================================================ */

SELECT
    company.name AS company_name,
    COUNT(*) AS job_count,
    AVG(job.salary_year_avg) AS company_average_salary,
    (
        SELECT
            AVG(salary_year_avg)
        FROM
            job_postings_fact
        WHERE
            job_title_short = 'Data Analyst'
            AND EXTRACT(YEAR FROM job_posted_date) = 2023
            AND salary_year_avg IS NOT NULL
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
ORDER BY
    company_average_salary DESC;

/* ----------------------------------------------------------------------------
   2. What's happening?
      Look at this section:
      */
        (
            SELECT
                AVG(salary_year_avg)
            FROM
                job_postings_fact
            WHERE
                job_title_short = 'Data Analyst'
                AND EXTRACT(YEAR FROM job_posted_date) = 2023
                AND salary_year_avg IS NOT NULL
        ) AS overall_average_salary
/*
      The subquery calculates one value: the overall average salary.
      That value is displayed as an additional column in the outer query.

      For example, imagine the results look like this:
        Company   | Company average | Overall average
        ----------+-----------------+----------------
        Company A | $110,000        | $85,000
        Company B | $95,000         | $85,000
        Company C | $72,000         | $85,000

      The overall average is repeated because it's the same benchmark for
      every company.

   3. One important distinction
      This is a scalar subquery: it returns one value, not a table of
      multiple rows.
      That's why it can be used as a column expression in SELECT.
   ---------------------------------------------------------------------------- */
/* ----------------------------------------------------------------------------
   Practice 4
   Now try it yourself.
   Find each company's average yearly salary for Data Analyst postings in 2023,
   and display the overall average yearly salary alongside it.

   Include:
     - Company name
     - Number of postings with a reported yearly salary
     - Company's average yearly salary
     - Overall average yearly salary

   Requirements:
     1. Join job_postings_fact and company_dim.
     2. Filter Data Analyst postings from 2023.
     3. Exclude NULL yearly salaries.
     4. Group by company.
     5. Calculate the overall average using a subquery inside SELECT.
     6. Sort by company average salary descending.

   No HAVING needed this time.
   ---------------------------------------------------------------------------- */
SELECT
    company.name,
    COUNT(*) AS job_count,
    ROUND(AVG(job.salary_year_avg), 2) AS company_average_salary,
    (
        SELECT
            ROUND(AVG(salary_year_avg), 2)
        FROM 
            job_postings_fact
        WHERE 
            job_title_short = 'Data Analyst'
            AND EXTRACT(YEAR FROM job_posted_date) = 2023
            AND salary_year_avg IS NOT NULL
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
ORDER BY
    company_average_salary DESC;


/* ============================================================================
Lesson 5 — Common Table Expressions (CTEs)
Let's build on Lesson 4. You'll recognize most of the SQL we're going to
use.

1. What is a CTE?
    A CTE (Common Table Expression) is a named temporary result that you
    define using WITH.

    Remember this from Lesson 4?
*/
SELECT
    company_stats.company_id,
    company_stats.job_count
FROM (
    SELECT
        company_id,
        COUNT(*) AS job_count
    FROM
        job_postings_fact
    GROUP BY
        company_id
) AS company_stats;

/* 
That was a subquery in FROM.

A CTE lets us separate that inner query from the main query:
*/
WITH company_stats AS (
    SELECT
        company_id,
        COUNT(*) AS job_count
    FROM
        job_postings_fact
    GROUP BY
        company_id
)
SELECT
    company_stats.company_id,
    company_stats.job_count
FROM
    company_stats;

/* 
Notice the difference:

    Subquery in FROM
        Main query
        └── Inner query nested inside FROM

    CTE
        WITH company_stats AS (...)
        Main query reads from company_stats

The two approaches can produce the same result. The CTE simply gives the
intermediate query a name and separates it from the main query.

2. Understanding the syntax
*/
WITH cte_name AS (
    -- Your intermediate query
)
SELECT
    *
FROM
    cte_name;

/*
There are three important parts:
    - WITH starts the CTE definition.
    - cte_name is the name you give the result.
    - The main query follows the closing parenthesis.

A CTE is not a permanent database table. Its result is available to the statement 
that follows it.

3. Your first CTE practice
Let's repeat the exercise from Lesson 4, Practice 3, but this time using a CTE.

Question: Find companies with at least 50 Data Analyst postings in 2023.

Return:
- company_id
- job_count

Requirements:
1. Create a CTE named company_stats.
2. Inside it, calculate the number of Data Analyst postings per company in 2023.
3. In the main query, retrieve the results from company_stats.
4. Filter companies with at least 50 postings.
5. Sort by posting count descending.

Hint: The inner query from Lesson 4, Practice 3 is almost exactly what belongs inside your CTE.
*/

WITH company_stats AS(
    SELECT
        COUNT(*) AS job_count,
        company_id
    FROM
        job_postings_fact
    WHERE
        EXTRACT(YEAR FROM job_posted_date) = 2023
        AND job_title_short = 'Data Analyst'
    GROUP BY
        company_id
)

SELECT
    cs.company_id,
    cs.job_count
FROM
    company_stats AS cs
WHERE
    cs.job_count >= 50
ORDER BY
    cs.job_count DESC


/*
Let's trace what PostgreSQL does conceptually:
Step 1 — Define the CTE
*/
    WITH company_stats AS (
        ...
    )
/*
You create a named result called company_stats.

Step 2 — Populate the CTE

Your inner query:
    - Filters Data Analyst postings from 2023.
    - Groups postings by company_id.
    - Counts postings for each company.

The result contains two columns:
    company_id | job_count
    123        | 85
    456        | 62
    789        | 41

Step 3 — Main query
*/

FROM company_stats AS cs

/*
Your main query treats the CTE as a table. It filters out companies with fewer 
than 50 postings and sorts the remaining companies.

Next step: Multiple CTEs
This is where CTEs become particularly useful.

You can define more than one CTE in the same query. The second CTE can 
even use the result of the first.

Conceptually:
*/
WITH first_cte AS (
    ...
),
second_cte AS (
    SELECT ...
    FROM first_cte
)
SELECT ...
FROM second_cte;

/*
Notice the comma separating the two CTE definitions.

Before we write the next query, one question:

In the example above, why do you think second_cte can access first_cte?

Think about the order in which the CTEs are defined.

Think of it as a sequence:
    1. PostgreSQL defines first_cte.
    2. second_cte can use first_cte as its data source.
    3. The main query can use second_cte.
A CTE can reference a previously defined CTE. It cannot reference a CTE 
defined later in the same WITH list.

Lesson 5 — Practice 2
Let's put that into practice.
Create two CTEs:
First CTE: company_stats
- Find Data Analyst postings from 2023.
- Group by company_id.
- Calculate job_count per company.

Second CTE: company_average
- Read from company_stats.
- Calculate the average job_count across all companies.

Main query:
- Display each company's company_id and job_count.
- Also display the overall average posting count.
- Only include companies whose job_count is greater than that average.
- Sort by job_count descending.
No JOINs needed.

Hint: The second CTE needs AVG(job_count). The main query can compare the two 
CTE results using CROSS JOIN.
*/
WITH company_stats AS(
    SELECT
        COUNT(*) AS job_count,
        company_id
    FROM
        job_postings_fact
    WHERE
        EXTRACT(YEAR FROM job_posted_date) = 2023
        AND job_title_short = 'Data Analyst'
    GROUP BY
        company_id
),
company_average AS (
    SELECT
        AVG(job_count) AS overall_average_job_count
    FROM
        company_stats
)
SELECT
    cs.company_id,
    cs.job_count,
    ROUND(ca.overall_average_job_count, 3)
FROM
    company_stats AS cs
CROSS JOIN
    company_average AS ca
WHERE
    cs.job_count > ca.overall_average_job_count
ORDER BY
    cs.job_count DESC

/*
You've successfully used:
    - CTE 1: Calculate each company's posting count.
    - CTE 2: Calculate the average posting count across companies.
    - CROSS JOIN: Make that single average available to every company row.
    - WHERE: Keep only companies above the average.

Where we are in Lesson 5

You've learned how to:
    1. Create a CTE.
    2. Reference a CTE from the main query.
    3. Create multiple CTEs.
    4. Reference an earlier CTE from a later CTE.
    5. Combine CTE results using CROSS JOIN.

Next: We'll work toward your original Exercise 1: company hiring comparisons, 
including average salary, highest salary, salary percentage, 
and the overall posting average. We'll build it in stages rather 
than jumping straight into the full query.
*/

/* ----------------------------------------------------------------------------
CTE Exercise 1 — Company Hiring Comparison.
We'll build it in stages. Today, let's focus on the first CTE and get the
company statistics right before introducing the second CTE.

Stage 1 — Company statistics
Our goal is to find the top 10 companies with the highest number of Data
Analyst postings in 2023, but only include companies whose posting count is
above the overall average.

Eventually, we'll include:
    - Company name
    - Number of postings
    - Average yearly salary
    - Highest yearly salary
    - Percentage of postings with a reported yearly salary

First, build the statistics
We need a CTE named company_statistics.
It should calculate these four things for each company:
    Column         | Calculation
    ---------------+--------------------------------------------------------
    company_id     | Company identifier
    job_count      | Total postings
    average_salary | Average yearly salary
    highest_salary | Highest yearly salary

Apply these filters:
    - job_title_short = 'Data Analyst'
    - Year = 2023

Group by company_id.
Your task: Write only the first CTE for now. Don't write the main query or
the second CTE.

One reminder: AVG() and MAX() ignore NULL salary values, while COUNT(*)
counts all postings. That's exactly what we want at this stage.
---------------------------------------------------------------------------- */
WITH company_statistics AS (
    SELECT
        company_id,
        COUNT(*) AS job_count,
        AVG(salary_year_avg) AS average_salary,
        MAX(salary_year_avg) AS highest_salary 
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
    GROUP BY
        company_id
)

/* ----------------------------------------------------------------------------
You've calculated all four required columns:
    - company_id
    - job_count
    - average_salary
    - highest_salary

And your filtering and grouping are correct.

Stage 2 — Add salary percentage
Now let's add one more calculation to the same CTE.
We want to know:
What percentage of a company's job postings have a reported yearly salary?

Remember:
    - COUNT(*) counts all postings.
    - COUNT(salary_year_avg) counts only postings with a non-NULL yearly
    salary.

The calculation is:
    (Postings with salary / All postings) * 100

Your task: Add a fifth column named salary_percentage to your existing CTE.
Use 100.0 rather than 100 to ensure decimal division.
---------------------------------------------------------------------------- */
WITH company_statistics AS (
    SELECT
        company_id,
        COUNT(*) AS job_count,
        (COUNT(salary_year_avg) * 100.0 / COUNT(*)) AS salary_percentage,
        AVG(salary_year_avg) AS average_salary,
        MAX(salary_year_avg) AS highest_salary 
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
    GROUP BY
        company_id
)

/* ----------------------------------------------------------------------------
Stage 3 — Calculate the overall average
We already have company_statistics, which contains one row per company:
    - company_id
    - job_count
    - salary_percentage
    - average_salary
    - highest_salary

Now we want the average job_count across all companies.
We'll create a second CTE named overall_average.
Its job is simple:
    1. Read from company_statistics.
    2. Calculate AVG(job_count).
    3. Give the result the alias average_job_count.

The structure will look like this:
---------------------------------------------------------------------------- */
WITH company_statistics AS (
    SELECT
        company_id,
        COUNT(*) AS job_count,
        (COUNT(salary_year_avg) * 100.0 / COUNT(*)) AS salary_percentage,
        AVG(salary_year_avg) AS average_salary,
        MAX(salary_year_avg) AS highest_salary 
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

/* 
This is important because you're calculating the average of the company
posting counts, not the average salary or the average of all individual job
postings.

For example, imagine your first CTE produces:
    Company | Job count
    --------+----------
    A       | 10
    B       | 20
    C       | 30

The second CTE calculates an average of 20.

Stage 4 — Final SELECT
Now we need to bring both CTEs together.

Your final result should include:
    - Company name
    - Job count
    - Average salary
    - Highest salary
    - Salary percentage
And only companies whose posting count is greater than the overall average.

You'll need:
    1. company_statistics joined to company_dim to retrieve company names.
    2. CROSS JOIN with overall_average.
    3. A WHERE condition comparing job_count against average_job_count.
    4. ORDER BY job_count DESC.
    5. FETCH FIRST 10 ROWS ONLY.
Your task: Write the final SELECT section, starting after the closing parenthesis 
of your second CTE.
*/
WITH company_statistics AS (
    SELECT
        company_id,
        COUNT(*) AS job_count,
        (COUNT(salary_year_avg) * 100.0 / COUNT(*)) AS salary_percentage,
        AVG(salary_year_avg) AS average_salary,
        MAX(salary_year_avg) AS highest_salary 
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
    company.name,
    company_stats.job_count,
    ROUND(company_stats.average_salary, 2) AS average_salary,
    company_stats.highest_salary, 
    ROUND(company_stats.salary_percentage, 3) AS salary_percentage
FROM
    company_statistics AS company_stats
INNER JOIN
    company_dim AS company
    ON company.company_id = company_stats.company_id
CROSS JOIN
    overall_average AS overall_avg
WHERE
    company_stats.job_count > overall_avg.average_job_count
ORDER BY 
    job_count DESC
FETCH FIRST 10 ROWS ONLY


/* ----------------------------------------------------------------------------
   CTE Exercise 2 — Skill Demand and Salary Comparison.

   This exercise introduces two tables you haven't used as much:
   skills_job_dim and skills_dim.
   Before writing any CTEs, let's understand how these tables connect.

   Stage 1 — Understand the relationships
   We have three tables:
     1. job_postings_fact
        Contains job postings, including:
          - job_id
          - job_title_short
          - job_posted_date
          - salary_year_avg

     2. skills_job_dim
        Connects job postings to their required skills:
          - job_id
          - skill_id

     3. skills_dim
        Contains the actual skill names:
          - skill_id
          - skills
          - type

   How do they connect?
     job_postings_fact (job_id, job_title_short, salary_year_avg)
           │
           │ job_id
           ▼
     skills_job_dim (job_id, skill_id)
           │
           │ skill_id
           ▼
     skills_dim (skill_id, skills, type)

   The relationships are:
     - job_postings_fact.job_id -> skills_job_dim.job_id
     - skills_job_dim.skill_id  -> skills_dim.skill_id

   Why do we need the middle table?
   Because one job posting can require multiple skills, and one skill can
   appear in multiple job postings. This is a many-to-many relationship.

   Stage 2 — Your first task
   Before introducing CTEs, let's practice the joins.
   Write a query that returns:
     - job_id
     - job_title_short
     - skills (the actual skill name)

   Requirements:
     1. Use all three tables.
     2. Use INNER JOIN.
     3. Connect them using the relationships shown above.
     4. Filter for Data Analyst postings from 2023.
     5. Return only the first 20 rows.

   Don't worry about grouping or calculating averages yet.
   ---------------------------------------------------------------------------- */
SELECT
    sk_job.job_id,
    job.job_title_short,
    skills.skills
FROM
    skills_job_dim AS sk_job
INNER JOIN
    skills_dim AS skills
    ON skills.skill_id = sk_job.skill_id
INNER JOIN
    job_postings_fact AS job
    ON job.job_id = sk_job.job_id
WHERE
    job.job_title_short = 'Data Analyst'
    AND EXTRACT(YEAR FROM job.job_posted_date) = 2023
FETCH FIRST 20 ROWS ONLY

/* ----------------------------------------------------------------------------
   One important thing to notice about the result:

   Each row represents one job posting-skill combination.

   For example, if job posting 123 requires Python, SQL, and Excel, you'll see
   three rows:
     job_id | job_title_short | skills
     -------+-----------------+-------
     123    | Data Analyst    | Python
     123    | Data Analyst    | SQL
     123    | Data Analyst    | Excel

   That's how the junction table (skills_job_dim) works: it connects each job
   posting to every skill associated with it.

--------------------------------------------------------------------------------
Step 1 — Aggregate by skill
Starting with your previous query, we want one row per skill.

For each skill, calculate:
    1. skill_count — number of job postings requiring that skill.
    2. average_salary — average yearly salary of those postings.
    3. highest_salary — highest yearly salary among those postings.
Your task:

Modify your previous query with these requirements:
    - Keep the three INNER JOINs.
    - Filter Data Analyst postings from 2023.
    - Exclude postings where salary_year_avg IS NULL.
    - Group by skill_id and skill name.
    - Sort by average salary, highest first.
    - Return the top 10 skills.
    A couple of hints:
    - Use COUNT(*) for the number of posting-skill combinations.
    - Use AVG() and MAX() for the salary calculations.
Don't worry about the CTEs yet. Let's get this aggregation right first.
---------------------------------------------------------------------------- */
SELECT
    skills.skills,
    COUNT(*) AS job_count,
    AVG(job.salary_year_avg) AS average_salary,
    MAX(job.salary_year_avg) AS highest_salary 
FROM
    skills_job_dim AS sk_job
INNER JOIN
    skills_dim AS skills
    ON skills.skill_id = sk_job.skill_id
INNER JOIN
    job_postings_fact AS job
    ON job.job_id = sk_job.job_id
WHERE
    job.job_title_short = 'Data Analyst'
    AND EXTRACT(YEAR FROM job.job_posted_date) = 2023
    AND job.salary_year_avg IS NOT NULL
GROUP BY
    sk_job.skill_id,
    skills.skills
HAVING
    COUNT(*) >= 50
ORDER BY
    average_salary DESC
FETCH FIRST 10 ROWS ONLY

/*
Next: Convert this into two CTEs

The final exercise requires two CTEs:
    1. data_analyst_jobs — filter Data Analyst postings from 2023 with non-NULL 
    yearly salaries. Keep only job_id and salary_year_avg.
    2. skill_statistics — join those filtered postings to the two skill tables 
    and calculate the statistics you just wrote.
The main query will retrieve the top 10 skills.

Let's build this one step at a time.

First task: Write only the first CTE, data_analyst_jobs.

It should return:
    - job_id
    - salary_year_avg
Apply the same three filters from your working query. Don't write the second CTE yet.
*/
WITH data_analyst_jobs AS (
    SELECT
        job_id,
        salary_year_avg
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
        AND salary_year_avg IS NOT NULL
),

/*
Your first CTE is exactly right.
    - It selects the two required columns.
    - It filters Data Analyst postings.
    - It limits the results to 2023.
    - It excludes NULL yearly salaries.
One important detail: this CTE is not a complete SQL statement yet. It defines a 
temporary result that the next CTE will use.

Next step: Second CTE
Create skill_statistics.

It should:
    1. Start with data_analyst_jobs.
    2. Join skills_job_dim using job_id.
    3. Join skills_dim using skill_id.
    4. Calculate:
    - Skill name
    - Job count
    - Average yearly salary
    - Highest yearly salary
    5. Group by skill ID and skill name.
Your turn: Write the second CTE only. We'll add the HAVING condition and final query afterward.
*/

WITH data_analyst_jobs AS (
    SELECT
        job_id,
        salary_year_avg
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
        AND salary_year_avg IS NOT NULL
),
skill_statistics AS (
    SELECT
        skills.skills,
        COUNT(*) AS job_count,
        AVG(daj.salary_year_avg) AS average_salary,
        MAX(daj.salary_year_avg) AS highest_salary 
    FROM
        data_analyst_jobs AS daj
    INNER JOIN
        skills_job_dim AS sk_job
        ON sk_job.job_id = daj.job_id
    INNER JOIN
        skills_dim AS skills
        ON skills.skill_id = sk_job.skill_id
    GROUP BY
        sk_job.skill_id,
        skills.skills
    HAVING
        COUNT(*) >= 50
)
SELECT
    *
FROM
    skill_statistics
ORDER BY
    average_salary DESC
FETCH FIRST 10 ROWS ONLY





--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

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
WITH company_statistics AS (
    SELECT
        company_id,
        COUNT(*) AS job_count,
        (COUNT(salary_year_avg) * 100.0 / COUNT(*)) AS salary_percentage,
        AVG(salary_year_avg) AS average_salary,
        MAX(salary_year_avg) AS highest_salary 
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
    company.name,
    company_stats.job_count,
    ROUND(company_stats.average_salary, 2) AS average_salary,
    company_stats.highest_salary, 
    ROUND(company_stats.salary_percentage, 3) AS salary_percentage
FROM
    company_statistics AS company_stats
INNER JOIN
    company_dim AS company
    ON company.company_id = company_stats.company_id
CROSS JOIN
    overall_average AS overall_avg
WHERE
    company_stats.job_count > overall_avg.average_job_count
ORDER BY 
    job_count DESC
FETCH FIRST 10 ROWS ONLY


/*
Exercise 2 — CTE: Skill demand and salary comparison 🌶️🌶️🌶️🌶️
Identify the top 10 skills associated with the highest average yearly salaries for 
Data Analyst positions in 2023.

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
----------------------------------------------------
-- CTE form
----------------------------------------------------
WITH data_analyst_jobs AS (
    SELECT
        job_id,
        salary_year_avg
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND EXTRACT(YEAR FROM job_posted_date) = 2023
        AND salary_year_avg IS NOT NULL
),
skill_statistics AS (
    SELECT
        skills.skills,
        COUNT(*) AS job_count,
        AVG(daj.salary_year_avg) AS average_salary,
        MAX(daj.salary_year_avg) AS highest_salary 
    FROM
        data_analyst_jobs AS daj
    INNER JOIN
        skills_job_dim AS sk_job
        ON sk_job.job_id = daj.job_id
    INNER JOIN
        skills_dim AS skills
        ON skills.skill_id = sk_job.skill_id
    GROUP BY
        sk_job.skill_id,
        skills.skills
    HAVING
        COUNT(*) >= 50
)
SELECT
    *
FROM
    skill_statistics
ORDER BY
    average_salary DESC
FETCH FIRST 10 ROWS ONLY
----------------------------------------------------
-- Regular Form
----------------------------------------------------
SELECT
    skills.skills,
    COUNT(*) AS job_count,
    AVG(job.salary_year_avg) AS average_salary,
    MAX(job.salary_year_avg) AS highest_salary 
FROM
    skills_job_dim AS sk_job
INNER JOIN
    skills_dim AS skills
    ON skills.skill_id = sk_job.skill_id
INNER JOIN
    job_postings_fact AS job
    ON job.job_id = sk_job.job_id
WHERE
    job.job_title_short = 'Data Analyst'
    AND EXTRACT(YEAR FROM job.job_posted_date) = 2023
    AND job.salary_year_avg IS NOT NULL
GROUP BY
    sk_job.skill_id,
    skills.skills
HAVING
    COUNT(*) >= 50
ORDER BY
    average_salary DESC
FETCH FIRST 10 ROWS ONLY


/*
Exercise 3 — Subquery: Companies above the salary benchmark 🌶️🌶️🌶️
Find companies whose average yearly salary for Data Engineer positions in 2023 is 
higher than the overall average yearly salary for Data Engineer positions in 2023.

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
-- Subquery
SELECT
    company.name,
    COUNT(*) AS job_count,
    AVG(job.salary_year_avg) AS average_salary,
    MAX(job.salary_year_avg) AS highest_salary,
    (
        SELECT
            AVG(salary_year_avg)
        FROM
            job_postings_fact
        WHERE
            job_title_short = 'Data Engineer'
            AND EXTRACT(YEAR FROM job_posted_date) = 2023
    ) AS overall_average_salary
FROM
    job_postings_fact AS job
INNER JOIN
    company_dim AS company
    ON  company.company_id = job.company_id
WHERE
    job_title_short = 'Data Engineer'
    AND EXTRACT(YEAR FROM job_posted_date) = 2023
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
    )
ORDER BY
    average_salary DESC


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