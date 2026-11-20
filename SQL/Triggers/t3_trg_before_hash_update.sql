/* EVIDENCE_HASH */
USE crimson_trace_normalized;
DROP TRIGGER IF EXISTS trg_before_hash_update;
DELIMITER $$
CREATE TRIGGER trg_before_hash_update
BEFORE UPDATE ON EVIDENCE_HASH
FOR EACH ROW
BEGIN

    DECLARE verification_count INT DEFAULT 0;

    IF NOT (OLD.Hash_Value <=> NEW.Hash_Value)
       OR NOT (OLD.Hash_Algorithm <=> NEW.Hash_Algorithm) THEN

        SELECT COUNT(*)
        INTO verification_count
        FROM HASH_VERIFICATION
        WHERE Evidence_ID = OLD.Evidence_ID
        AND Hash_Algorithm = OLD.Hash_Algorithm;

        IF verification_count > 0 THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Error: Verified evidence hash cannot be modified';

        END IF;

    END IF;

END$$

DELIMITER ;

SELECT
    EH.Evidence_ID,
    EH.Hash_Algorithm,
    EH.Hash_Value
FROM EVIDENCE_HASH EH
INNER JOIN HASH_VERIFICATION HV
    ON EH.Evidence_ID = HV.Evidence_ID
    AND EH.Hash_Algorithm = HV.Hash_Algorithm
WHERE EH.Evidence_ID = 7001;

UPDATE EVIDENCE_HASH
SET Hash_Value = CONCAT(Hash_Value, 'X')
WHERE Evidence_ID = 7001
AND Hash_Algorithm = 'SHA-256';

/*
SELECT EH.Evidence_ID, EH.Hash_Algorithm, EH.Hash_Value
FROM EVIDENCE_HASH EH
INNER JOIN HASH_VERIFICATION HV
ON EH.Evidence_ID = HV.Evidence_ID
AND EH.Hash_Algorithm = HV.Hash_Algorithm;

UPDATE EVIDENCE_HASH
SET Hash_Value = CONCAT(Hash_Value, 'X')
WHERE Evidence_ID = 101
AND Hash_Algorithm = 'SHA-256';

SELECT *
FROM EVIDENCE_HASH
WHERE Evidence_ID = 101
AND Hash_Algorithm = 'SHA-256';
*/