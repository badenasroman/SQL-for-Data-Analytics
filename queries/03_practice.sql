/*
Practice Problem 1
Question:
In the invoices_fact table add the hours_spent to the hours_rate. This could
be used to prioritize tasks, higher values could indicate tasks that are both
time-intensive and costly, therefore requiring early attention.
*/
SELECT
    activity_id,
    project_company,
    hours_spent AS project_hours,
    hours_rate AS work_rate,
    hours_spent * hours_rate AS project_total
FROM
    invoices_fact
ORDER BY
    project_total DESC;


/*
Practice Problem 2
Question:
In the invoices_fact table divide the hours_spent by the hours_rate. Return
the activity_id as well. This helps give us an efficiency ration a lower
ratio could indicate a more cost-efficient task.
*/
SELECT
    activity_id,
    project_company,
    hours_spent AS project_hours,
    hours_rate AS work_rate,
    hours_spent / hours_rate AS efficiency_ratio
FROM
    invoices_fact
ORDER BY
    efficiency_ratio ASC;


/*
Practice Problem 3
Question:
In the invoices_fact tables subtract the hours_rate from the hours_spent to
estimate the remaining budget allocation if hours_rate represents a fixed cost
per hour. Return the ...
*/
