/* Trigger 6: AFTER DELETE — CASE_RESOLUTION */
USE crimson_trace_normalized;
DROP TRIGGER IF EXISTS trg_after_resolution_delete;
DELIMITER $$

CREATE TRIGGER trg_after_resolution_delete
AFTER DELETE ON CASE_RESOLUTION
FOR EACH ROW
BEGIN

    INSERT INTO AUDIT_LOG
    (
        Table_Name,
        Record_ID,
        Action_Type,
        Old_Value,
        New_Value
    )

    VALUES
    (
        'CASE_RESOLUTION',
        OLD.Resolution_ID,
        'DELETE',
        CONCAT(
            'Case_ID: ', OLD.Case_ID,
            ', Outcome: ', OLD.Final_Outcome,
            ', Closure_Date: ', OLD.Closure_Date
        ),
        NULL
    );

END$$

DELIMITER ;
START TRANSACTION;

SET @rid = (
    SELECT Resolution_ID
    FROM CASE_RESOLUTION
    LIMIT 1
);

SELECT @rid AS Selected_Resolution_ID;

DELETE FROM CASE_RESOLUTION
WHERE Resolution_ID = @rid;

SELECT *
FROM AUDIT_LOG
WHERE Table_Name = 'CASE_RESOLUTION'
AND Record_ID = @rid;

ROLLBACK;