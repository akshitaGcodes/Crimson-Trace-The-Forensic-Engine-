/*AFTER UPDATE — SUSPECT*/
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
 