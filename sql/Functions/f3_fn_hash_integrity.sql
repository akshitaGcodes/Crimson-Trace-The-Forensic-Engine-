/* 3. Function: Verify evidence hash integrity */

DROP FUNCTION IF EXISTS fn_hash_integrity;

DELIMITER $$

CREATE FUNCTION fn_hash_integrity
(
    p_evidence_id INT,
    p_algorithm VARCHAR(20)
)
RETURNS VARCHAR(20)
NOT DETERMINISTIC
READS SQL DATA
BEGIN

    DECLARE v_original VARCHAR(128) DEFAULT NULL;
    DECLARE v_recomputed VARCHAR(128) DEFAULT NULL;

    SELECT Hash_Value
    INTO v_original
    FROM EVIDENCE_HASH
    WHERE Evidence_ID = p_evidence_id
    AND Hash_Algorithm = p_algorithm;

    IF v_original IS NULL THEN

        RETURN 'HASH NOT FOUND';

    END IF;

    SELECT Recomputed_Value
    INTO v_recomputed
    FROM HASH_VERIFICATION
    WHERE Evidence_ID = p_evidence_id
    AND Hash_Algorithm = p_algorithm
    ORDER BY Verified_At DESC, Verification_ID DESC
    LIMIT 1;

    IF v_recomputed IS NULL THEN

        RETURN 'NOT VERIFIED';

    ELSEIF LOWER(TRIM(v_original)) =
           LOWER(TRIM(v_recomputed)) THEN

        RETURN 'INTACT';

    ELSE

        RETURN 'TAMPERED';

    END IF;

END$$

DELIMITER ;
SET @evidence = (
    SELECT Evidence_ID
    FROM EVIDENCE_HASH
    ORDER BY Evidence_ID
    LIMIT 1
);

SET @algorithm = (
    SELECT Hash_Algorithm
    FROM EVIDENCE_HASH
    WHERE Evidence_ID = @evidence
    LIMIT 1
);

SELECT @evidence AS Selected_Evidence_ID,
       @algorithm AS Selected_Algorithm;

SELECT fn_hash_integrity(@evidence, @algorithm)
AS Hash_Integrity;

SET @invalid_evidence = (
    SELECT COALESCE(MAX(Evidence_ID), 0) + 1
    FROM EVIDENCE_HASH
);

SELECT @invalid_evidence AS Non_Existent_Evidence_ID;

SELECT fn_hash_integrity(@invalid_evidence, 'SHA256')
AS Hash_Integrity;