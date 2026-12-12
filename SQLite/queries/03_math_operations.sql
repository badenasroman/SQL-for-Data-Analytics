/**
 * Operations
 *
 * Practice Database: DataNerd Inc. Project Invoices from 2023
 * Dataset: A fictitious dataset on data science job invoices completed
 * URL: https://lukeb.co/sql_invoices_db
 *
 * Arithmetic Operations:
 *   -: + Addition: Adds two numbers together.
 *   -: - Subtraction: Subtracts the second number from the first.
 *   -: * Multiplication: Multiplies two numbers.
 *   -: / Division: Divides the first number by the second.
 *   -: % Modulus: Returns the remainder of a division operation.
 */

-- Subtraction: Calculate a new value by subtracting from an existing column.
-- The calculated result creates a virtual column in the query output;
-- the original table data remains unchanged.
SELECT
    activity_id,
    project_company,
    nerd_id,
    nerd_role,
    hours_rate AS rate_original,
    hours_rate - 5 AS rate_drop
FROM
    invoices_fact;


/*
    Example Locations Used:

    1. SELECT Clause
    - For performing calculations on data retrieved from the database.
    - Example: SELECT salary, salary * 0.1 AS bonus FROM employees;

    2. WHERE Clause
    - For filtering data based on conditions that may involve arithmetic or
    logical operations.
    - Example: SELECT * FROM orders WHERE (quantity * unit_price) > 100;

    3. ORDER BY Clause
    - For sorting the results based on expressions involving operations.
    - Example: SELECT name, age, (current_date - birth_date) / 365 AS age_years
            FROM people ORDER BY (current_date - birth_date) / 365;

    4. GROUP BY and HAVING Clauses
    - For grouping rows that have the same values in specified columns and
    filtering groups with conditions involving operations.
    - Example: SELECT department, SUM(salary) FROM employees
            GROUP BY department HAVING SUM(salary) > 100000;
*/

-- Arithmetic: Calculate a rate increase of 5 and multiply it
-- by hours_spent to calculate the total project cost.
-- WHERE: Filter results to include only projects with a total greater than 1,000.
-- Note: The calculated alias project_total is used in the WHERE clause.
SELECT
    activity_id,
    project_company,
    nerd_id,
    nerd_role,
    hours_spent,
    hours_rate AS rate_original,
    hours_rate + 5 AS rate_hike,
    (hours_rate + 5) * hours_spent AS project_total
FROM
    invoices_fact
WHERE 
    project_total > 1000;
    -- rate_hike * hours_spent > 1000;



-- SELECT: Retrieve activity details and calculate extra hours and full workdays.
-- % (Modulo): Calculate the remaining hours after dividing by 8.
-- CAST: Ensure the number of full workdays is returned as an INTEGER.
-- FROM: Retrieve records from the invoices_fact table.
-- WHERE: Filter activities with hours_spent between 8 and 16 (inclusive).
-- AND: Keep only activities with remaining extra hours greater than 0.
-- ORDER BY: Sort results by hours_spent in ascending order.
SELECT
    activity_id,
    hours_spent,
    hours_spent % 8 AS extra_hours,
    CAST(hours_spent / 8 AS INTEGER) AS operation_days
FROM
    invoices_fact
-- WHERE
--     (hours_spent BETWEEN 8 AND 16) AND
--     extra_hours > 0
ORDER BY
    hours_spent;