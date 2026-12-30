SELECT COUNT(*) FROM company_dim;
SELECT COUNT(*) FROM job_postings_fact;

SELECT * FROM job_postings_fact 
ORDER BY job_id
LIMIT 100;


SELECT 
    SUM(salary_year_avg) AS salary_sum,
    COUNT(*) AS count_rows
FROM
    job_postings_fact;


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
    COUNT(job_title_short) > 1000
ORDER BY 
    salary_avg DESC;
