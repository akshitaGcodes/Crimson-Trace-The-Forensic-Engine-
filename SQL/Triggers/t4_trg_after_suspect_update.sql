/*AFTER UPDATE — SUSPECT*/
USE crimson_trace_normalized;
DROP TRIGGER IF EXISTS trg_after_suspect_update;
DELIMITER $$
CREATE TRIGGER trg_after_suspect_update
AFTER UPDATE ON SUSPECT
FOR EACH ROW
BEGIN
    IF NOT (OLD.Custody_Status <=> NEW.Custody_Status) THEN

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
            'SUSPECT',
            OLD.Suspect_ID,
            'UPDATE',
            OLD.Custody_Status,
            NEW.Custody_Status
        );

    END IF;

END$$

DELIMITER ;

START TRANSACTION;

UPDATE SUSPECT
SET Custody_Status = 'Bailed'
WHERE Suspect_ID = 2001;

SELECT *
FROM AUDIT_LOG
WHERE Table_Name = 'SUSPECT'
AND Record_ID = 2001;

ROLLBACK;
 
 
SELECT Suspect_ID, Name, Custody_Status
FROM SUSPECT;
UPDATE SUSPECT
SET Custody_Status = 'Bailed'
WHERE Suspect_ID = YOUR_SUSPECT_ID
AND Custody_Status <> 'Bailed';
SELECT * FROM AUDIT_LOG;