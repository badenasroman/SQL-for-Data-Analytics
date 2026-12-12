# JOIN — Combining Data from Multiple Tables

## What is JOIN?

`JOIN` is a SQL operation that combines data from multiple tables based on a related column.

Instead of storing all information in one table, databases often separate data into related tables. `JOIN` allows us to retrieve that information together.

## Tables

### `job_postings_fact` (`jpf`)

The **left table**. Contains job posting information, including `company_id`.

### `company_dim` (`cd`)

The **right table**. Contains company information, including company name and link.

## Table Aliases

- `jpf`: Alias for `job_postings_fact`.
- `cd`: Alias for `company_dim`.

Aliases simplify references to table names and columns.

## LEFT JOIN

`LEFT JOIN` returns every row from the left table (`job_postings_fact`).

It matches rows from the right table (`company_dim`) using the condition specified in `ON`.

- **If a matching company is found:** Return the corresponding company information.
- **If no matching company is found:** The job posting is still included. Columns from `company_dim` return `NULL`.

## ON

Specify the condition used to match rows between tables.

```sql
jpf.company_id = cd.company_id
```

This matches the `company_id` in `job_postings_fact` with the `company_id` in `company_dim`.

## SELECT

Retrieve the job ID, job title, company ID, company name, and company link.

```sql
SELECT
    jpf.job_id,
    jpf.job_title_short,
    jpf.company_id,
    cd.name,
    cd.link
FROM
    job_postings_fact AS jpf
LEFT JOIN
    company_dim AS cd
    ON jpf.company_id = cd.company_id;
```

## Summary

`LEFT JOIN` preserves all rows from the left table and adds matching information from the right table. If no match exists, the right-table columns contain `NULL`.

![1797005889128](image/readme/1797005889128.png)![1797005967604](image/readme/1797005967604.png)![1797006080994](image/readme/1797006080994.png)
