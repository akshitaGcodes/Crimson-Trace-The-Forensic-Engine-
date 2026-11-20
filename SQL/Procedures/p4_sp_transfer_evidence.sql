/* Procedure: Transfer digital evidence */
USE crimson_trace_normalized;
DROP PROCEDURE IF EXISTS sp_transfer_evidence;

DELIMITER $$

CREATE PROCEDURE sp_transfer_evidence
(
    IN p_log_id INT,
    IN p_evidence_id INT,
    IN p_investigator_id INT,
    IN p_location_id INT,
    IN p_purpose VARCHAR(255),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_purpose IS NULL OR TRIM(p_purpose) = '' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Transfer purpose is required';

    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM EVIDENCE
    WHERE Evidence_ID = p_evidence_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Evidence does not exist';

    END IF;

    SELECT COUNT(*) INTO v_count
    FROM LOCATION
    WHERE Location_ID = p_location_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid location';

    END IF;

    SELECT COUNT(*) INTO v_count
    FROM EVIDENCE E
    INNER JOIN INVESTIGATOR_ASSIGNMENT IA
        ON E.Case_ID = IA.Case_ID
    WHERE E.Evidence_ID = p_evidence_id
    AND IA.Investigator_ID = p_investigator_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Investigator is not assigned to this evidence case';

    END IF;

    INSERT INTO EVIDENCE_CUSTODY
    (
        Custody_Log_ID,
        Evidence_ID,
        Handled_By,
        Transfer_Date,
        Purpose,
        Location_ID
    )
    VALUES
    (
        p_log_id,
        p_evidence_id,
        p_investigator_id,
        CURRENT_TIMESTAMP,
        p_purpose,
        p_location_id
    );

    SET p_message = 'Evidence transfer recorded successfully';

    COMMIT;

END$$

DELIMITER ;
USE crimson_trace_normalized;

SET @message = '';

CALL sp_transfer_evidence(
    869,
    7001,
    419,
    1,
    'Transfer to forensic laboratory for examination',
    @message
);

SELECT @message AS Result;

SELECT *
FROM EVIDENCE_CUSTODY
WHERE Custody_Log_ID = 869;