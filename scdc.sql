-- SELECT * from pgb.employees;

CREATE OR ALTER PROCEDURE pgb.update_employee
     @employee_id INT
    ,@new_department VARCHAR(50)
    ,@new_position VARCHAR(50)
AS
BEGIN
    UPDATE pgb.employees
    SET department = @new_department
        ,position = @new_position
    WHERE employee_id = @employee_id;
END;

GO

EXEC pgb.update_employee
    @employee_id = 6
    , @new_department = 'Engineering'
    , @new_position = 'Junior Engineer'
