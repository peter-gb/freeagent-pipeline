/* =======================================================
 BUILD FREEAGENT MEDALLION ARCHITECTURE - GOLD VIEWS
 Source: pgb.fa_silver_* tables (built by pgb.usp_fa_build_silver)
 Assumptions:
 - Day rates are converted with an 8-hour day
 - "Billable share" = billable hours / logged hours (no capacity data)
 - Overdue is measured against today's date
 ======================================================= */
/* -------------------------------------------------------
 1. GOLD TIMESLIPS - one row per timeslip, flat / Tableau-ready
 ------------------------------------------------------- */
CREATE
OR ALTER VIEW pgb.fa_gold_timeslips AS
SELECT ts.timeslip_id,
    ts.timeslip_dated_on,
    ts.hours,
    ts.comment -- user
,
    ts.user_id,
    u.first_name,
    u.last_name,
    CONCAT(u.first_name, ' ', u.last_name) AS user_full_name -- client & project
,
    c.contact_name AS client_name,
    ts.project_id -- task
,
    ts.task_id,
    t.task_name,
    t.is_billable,
    t.billing_rate,
    t.billing_period,
    t.currency -- billable value (8-hour day for day rates)
,
    CASE
        WHEN t.is_billable = 1
        AND LOWER(t.billing_period) = 'hour' THEN ts.hours * t.billing_rate
        WHEN t.is_billable = 1
        AND LOWER(t.billing_period) = 'day' THEN ts.hours / 8.0 * t.billing_rate
        ELSE 0
    END AS billable_value -- invoice
,
    ts.invoice_id,
    i.invoice_status,
    i.invoice_dated_on
FROM pgb.fa_silver_fct_timeslips AS ts
    LEFT JOIN pgb.fa_silver_users AS u ON u.user_id = ts.user_id
    LEFT JOIN pgb.fa_silver_tasks AS t ON t.task_id = ts.task_id
    LEFT JOIN pgb.fa_silver_clients AS c ON c.client_id = ts.client_id
    LEFT JOIN pgb.fa_silver_invoices AS i ON i.invoice_id = ts.invoice_id;
GO
    /* -------------------------------------------------------
     2. GOLD USER HOURS - one row per user per month
     ------------------------------------------------------- */
    CREATE
    OR ALTER VIEW pgb.fa_gold_user_hours AS
SELECT ts.user_id,
    CONCAT(u.first_name, ' ', u.last_name) AS user_full_name,
    DATEFROMPARTS(
        YEAR(ts.timeslip_dated_on),
        MONTH(ts.timeslip_dated_on),
        1
    ) AS month_start,
    SUM(ts.hours) AS total_hours,
    SUM(
        CASE
            WHEN t.is_billable = 1 THEN ts.hours
            ELSE 0
        END
    ) AS billable_hours,
    SUM(
        CASE
            WHEN t.is_billable = 1 THEN ts.hours
            ELSE 0
        END
    ) / NULLIF(SUM(ts.hours), 0) AS billable_share
FROM pgb.fa_silver_fct_timeslips AS ts
    LEFT JOIN pgb.fa_silver_users AS u ON u.user_id = ts.user_id
    LEFT JOIN pgb.fa_silver_tasks AS t ON t.task_id = ts.task_id
GROUP BY ts.user_id,
    u.first_name,
    u.last_name,
    DATEFROMPARTS(
        YEAR(ts.timeslip_dated_on),
        MONTH(ts.timeslip_dated_on),
        1
    );
GO
    /* -------------------------------------------------------
     3. GOLD INVOICES - one row per invoice
     ------------------------------------------------------- */
    CREATE
    OR ALTER VIEW pgb.fa_gold_invoices AS WITH invoice_hours AS (
        SELECT invoice_id,
            SUM(hours) AS invoiced_hours,
            COUNT(*) AS timeslip_count
        FROM pgb.fa_silver_fct_timeslips
        WHERE invoice_id IS NOT NULL
        GROUP BY invoice_id
    )
SELECT i.invoice_id,
    i.invoice_status,
    i.invoice_dated_on,
    i.invoice_due_on,
    i.invoice_paid_on,
    i.invoice_total_value,
    ISNULL(i.invoice_paid_value, 0) AS invoice_paid_value,
    i.invoice_total_value - ISNULL(i.invoice_paid_value, 0) AS outstanding_value,
    DATEDIFF(DAY, i.invoice_dated_on, i.invoice_paid_on) AS days_to_pay,
    CASE
        WHEN i.invoice_paid_on IS NULL
        AND i.invoice_due_on < CAST(GETDATE() AS DATE)
        AND i.invoice_total_value - ISNULL(i.invoice_paid_value, 0) > 0 THEN DATEDIFF(DAY, i.invoice_due_on, CAST(GETDATE() AS DATE))
        ELSE 0
    END AS days_overdue,
    ih.invoiced_hours,
    ih.timeslip_count
FROM pgb.fa_silver_invoices AS i
    LEFT JOIN invoice_hours AS ih ON ih.invoice_id = i.invoice_id;
GO
    /* -------------------------------------------------------
     Quick checks
     ------------------------------------------------------- */
    -- SELECT TOP (100) * FROM pgb.fa_gold_timeslips;
    -- SELECT TOP (100) * FROM pgb.fa_gold_user_hours ORDER BY month_start DESC;
    -- SELECT TOP (100) * FROM pgb.fa_gold_invoices   ORDER BY days_overdue DESC;
    -- Row count check: gold timeslips should match silver
    -- SELECT (SELECT COUNT(*) FROM pgb.fa_silver_fct_timeslips) AS silver_rows,
    --        (SELECT COUNT(*) FROM pgb.fa_gold_timeslips)       AS gold_rows;