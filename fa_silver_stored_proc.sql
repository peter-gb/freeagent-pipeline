CREATE
OR ALTER PROCEDURE [pgb].[fa_build_silver] AS BEGIN -- Create SILVER USERS
TRUNCATE TABLE pgb.fa_silver_users;
INSERT INTO pgb.fa_silver_users (
        user_id,
        first_name,
        last_name,
        email,
        user_created_at,
        user_updated_at
    )
select distinct cast(user_id as INT) as user_id,
    first_name as first_name,
    last_name as last_name,
    email as email,
    convert(datetime2, user_created_at, 127) as user_created_at,
    convert(datetime2, user_updated_at, 127) as user_updated_at
from raw.freeagent
WHERE user_id IS NOT NULL;

-- Create SILVER TASKS
TRUNCATE TABLE pgb.fa_silver_tasks;
INSERT INTO pgb.fa_silver_tasks (
        task_id,
        task_name,
        is_billable,
        billing_rate,
        billing_period,
        currency,
        task_created_at,
        task_updated_at
    )
select distinct cast(task_id AS INT) as task_id,
    task_name as task_name,
    CAST(is_billable AS bit) as is_billable,
    CAST(billing_rate as float) as billing_rate,
    billing_period as billing_period,
    currency as currency,
    convert(datetime2, task_created_at, 127) as task_created_at
    ,convert(datetime2, task_updated_at, 127) as task_updated_at
from raw.freeagent
WHERE TASK_ID IS NOT NULL;
COMMIT TRANSACTION;
END
GO EXEC pgb.fa_build_silver