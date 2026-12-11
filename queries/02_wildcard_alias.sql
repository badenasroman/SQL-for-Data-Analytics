-- LIKE: Use wildcard patterns to search for text.
-- %: Matches zero or more characters.
-- Find job titles containing 'Data' anywhere in the title.

-- EXAMPLES:
-- %TEXT: Matches all text until TEXT; no more.
-- TEXT%: Matches the TEXT first then the rest
-- %TEXT%: Matches anything that contains TEXT 
-- %TEXT_1%TEXT_2%: Matches anything that contains both TEXT_1 and TEXT_2
-- %TEXT_1_TEXT_2%: Matches anything that contains TEXT_1 and TEXT_2 as a conjunction
SELECT
    job_id,
    job_title,
    job_title_short,
    job_location
FROM 
    job_postings_fact
WHERE 
    job_title LIKE '%Business_Analyst%';


-- AS: Assign a temporary name (alias) to a column in the query result.
-- Aliases make column names shorter, clearer, and easier to read.
-- The original table column names are not changed.
-- Tables: You can also assign aliases to tables, which are especially useful...
-- ...when joining tables to simplify references to their columns.
SELECT
    jpc.job_title_short AS job_title,
    jpc.job_location AS location,
    jpc.job_via AS online_platform,
    jpc.salary_year_avg AS salary
FROM 
    job_postings_fact AS jpc;