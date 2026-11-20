/* 2. Procedure: Assign investigator to a case */

DROP PROCEDURE IF EXISTS sp_assign_investigator;

DELIMITER $$

CREATE PROCEDURE sp_assign_investigator
(
    IN p_case_id INT,
    IN p_investigator_id INT,
    IN p_role VARCHAR(50),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_role IS NULL OR TRIM(p_role) = '' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Investigator role cannot be empty';

    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM `CASE`
    WHERE Case_ID = p_case_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid Case ID';

    END IF;

    SELECT COUNT(*) INTO v_count
    FROM INVESTIGATOR
    WHERE Investigator_ID = p_investigator_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid Investigator ID';

    END IF;

    SELECT COUNT(*) INTO v_count
    FROM INVESTIGATOR_ASSIGNMENT
    WHERE Case_ID = p_case_id
    AND Investigator_ID = p_investigator_id;

    IF v_count > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Investigator already assigned';

    ELSE

        INSERT INTO INVESTIGATOR_ASSIGNMENT
        (
            Case_ID,
            Investigator_ID,
            Assigned_Date,
            Role
        )
        VALUES
        (
            p_case_id,
            p_investigator_id,
            CURRENT_DATE,
            p_role
        );

        SET p_message = 'Investigator assigned successfully';

    END IF;

    COMMIT;

END$$

DELIMITER ;
USE crimson_trace_normalized;

SET @message = '';

CALL sp_assign_investigator(
    5001,
    103,
    'Field Officer',
    @message
);

SELECT @message AS Result;

SELECT *
FROM INVESTIGATOR_ASSIGNMENT
WHERE Case_ID = 5001
AND Investigator_ID = 103;