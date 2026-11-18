/* Trigger 6: AFTER DELETE — CASE_RESOLUTION */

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
