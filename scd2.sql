

CREATE OR ALTER PROCEDURE pgb.update_employee_scd2
    @employee_id INT,
    @new_department VARCHAR(50),
    @new_position VARCHAR(50)
AS
BEGIN
    DECLARE @now datetime = GETDATE();

    IF EXISTS (
        SELECT 1 from pgb.employees_scd2
        where employee_id = @employee_id
        and valid_to = '9999-01-01'
        and department = @new_department
        and position = @new_position
    )

    RETURN;


    BEGIN TRANSACTION;

    -- 1. Close current row (set valid to to now)
    UPDATE pgb.employees_scd2
    SET valid_to = @now
    WHERE employee_id = @employee_id
    AND valid_to = '9999-01-01'


    -- 2. Insert a new as the current row, new info, valid to 9999
    INSERT INTO pgb.employees_scd2
        (employee_id, department, position, valid_from, valid_to)
    VALUES
        (@employee_id, @new_department, @new_position, @now, '9999-01-01');

    COMMIT;

END;
GO