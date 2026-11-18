/* trigger 5: BEFORE DELETE — EVIDENCE */

DELIMITER $$

CREATE TRIGGER trg_before_evidence_delete
BEFORE DELETE ON EVIDENCE
FOR EACH ROW
BEGIN

    DECLARE custody_count INT DEFAULT 0;

    SELECT COUNT(*)
    INTO custody_count
    FROM EVIDENCE_CUSTODY
    WHERE Evidence_ID = OLD.Evidence_ID;

    IF custody_count > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Error: Evidence cannot be deleted because custody history exists';

    END IF;

END$$

DELIMITER ;
