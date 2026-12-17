/* =======================================================

BUILD FREEAGENT MEDALLION ARCHITECTURE - SILVER FROM BRONZE

======================================================= */

-- inspect table
select TOP (100) * 
from raw.freeagent;


-- identify list of columns from BRONZE raw table - use to design silver & gold layers
select COLUMN_NAME 
from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME = 'freeagent';

/* ======================================================= */

-- Create SILVER PROJECTS
select distinct
	CAST(project_id AS INT) AS project_id
into pgb.fa_silver_projects
from raw.freeagent

select * from pgb.fa_silver_projects

-- Create SILVER INVOICES
select distinct
	 CAST(invoice_id AS INT) as invoice_id
	,INVOICE_STATUS as invoice_status
	,CAST(INVOICE_DATED_ON AS DATE) AS invoice_dated_on
	,CAST(INVOICE_DUE_ON AS DATE) 	  AS invoice_due_on
	,CAST(INVOICE_PAID_ON AS DATE) 	  AS invoice_paid_on
	,CAST(INVOICE_PAID_VALUE AS FLOAT) AS invoice_paid_value
	,CAST(INVOICE_TOTAL_VALUE AS FLOAT) AS invoice_total_value
	,convert(datetime2, invoice_created_at, 127) as invoice_created_at
	,convert(datetime2, invoice_updated_at, 127) as invoice_updated_at
into pgb.fa_silver_invoices
from raw.freeagent


-- Create SILVER CLIENTS
select distinct 
	 hashbytes('SHA2_256', contact_name) as client_id
	,contact_name as contact_name
into pgb.fa_silver_clients
from raw.freeagent


-- Create SILVER USERS
select distinct
	 cast(user_id as INT) as user_id
	,first_name as first_name
	,last_name as last_name
	,email as email
	,convert(datetime2, user_created_at, 127) as user_created_at
	,convert(datetime2, user_updated_at, 127) as user_updated_at
into pgb.fa_silver_users
from raw.freeagent


-- Create SILVER TASKS
select distinct
	 cast(task_id AS INT) as task_id
	,task_name as task_name
	,CAST(is_billable AS bit) as is_billable
	,CAST(billing_rate as float) as billing_rate
	,billing_period as billing_period
	,currency as currency
	,convert(datetime2, task_created_at, 127) as task_created_at
	,convert(datetime2, task_updated_at, 127) as task_updated_at
into pgb.fa_silver_tasks
from raw.freeagent



-- Create SILVER TIMESLIPS
select 
	 CAST(timeslip_id AS INT) as timeslip_id
	,cast(user_id as INT) as user_id
	,cast(task_id AS INT) as task_id
	,hashbytes('SHA2_256', contact_name) as client_id 
	,CAST(project_id AS INT) AS project_id
	,CAST(invoice_id AS INT) as invoice_id
	,CAST(timeslip_dated_on AS DATE) AS timeslip_dated_on
	,Cast(hours as float) as hours
	,comment as comment
	,convert(datetime2, timeslip_created_at, 127) as timeslip_created_at
	,convert(datetime2, timeslip_updated_at, 127) as timeslip_updated_at
into pgb.fa_silver_fct_timeslips
from raw.freeagent



-- Check table and column names & types
select * from pgb.fa_silver_fct_timeslips

select COLUMN_NAME, data_type
from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME = 'fa_silver_fct_timeslips'
and TABLE_SCHEMA = 'pgb';
