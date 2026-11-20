
/* Procedure: Verify digital evidence */
USE crimson_trace_normalized;
DROP PROCEDURE IF EXISTS sp_verify_evidence;

DELIMITER $$

CREATE PROCEDURE sp_verify_evidence
(
    IN p_verification_id INT,
    IN p_evidence_id INT,
    IN p_algorithm VARCHAR(20),
    IN p_recomputed_hash VARCHAR(128),
    IN p_investigator_id INT,
    OUT p_result VARCHAR(30)
)
BEGIN

    DECLARE v_original_hash VARCHAR(128);
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_result = NULL;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM EVIDENCE_HASH
    WHERE Evidence_ID = p_evidence_id
    AND Hash_Algorithm = p_algorithm;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Original evidence hash not found';

    END IF;

    SELECT Hash_Value
    INTO v_original_hash
    FROM EVIDENCE_HASH
    WHERE Evidence_ID = p_evidence_id
    AND Hash_Algorithm = p_algorithm;

    SELECT COUNT(*) INTO v_count
    FROM INVESTIGATOR
    WHERE Investigator_ID = p_investigator_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid investigator';

    END IF;

    SELECT COUNT(*) INTO v_count
    FROM HASH_VERIFICATION
    WHERE Verification_ID = p_verification_id;

    IF v_count > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Verification ID already exists';

    END IF;

    IF p_recomputed_hash IS NULL
       OR TRIM(p_recomputed_hash) = '' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Recomputed hash cannot be empty';

    END IF;

    IF LOWER(TRIM(v_original_hash)) =
       LOWER(TRIM(p_recomputed_hash)) THEN

        SET p_result = 'INTACT';

    ELSE

        SET p_result = 'TAMPERED';

    END IF;

    INSERT INTO HASH_VERIFICATION
    (
        Verification_ID,
        Evidence_ID,
        Hash_Algorithm,
        Recomputed_Value,
        Verified_By,
        Verified_At
    )
    VALUES
    (
        p_verification_id,
        p_evidence_id,
        p_algorithm,
        p_recomputed_hash,
        p_investigator_id,
        CURRENT_TIMESTAMP
    );

    COMMIT;

END$$

DELIMITER ;
USE crimson_trace_normalized;

SET @result = '';

CALL sp_verify_evidence(
    351,
    7001,
    'SHA-256',
    '50b8b2261795da2240d46006dcfadb1d80a7662e0e3fb76ecfb695bfa12ddbbc',
    419,
    @result
);

SELECT @result AS Verification_Result;

SELECT *
FROM HASH_VERIFICATION
WHERE Verification_ID = 351;