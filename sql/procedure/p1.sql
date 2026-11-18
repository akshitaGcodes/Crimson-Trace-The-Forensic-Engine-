/* Procedure: Register a new case
Tables: COMPLAINT, CASE */

USE crimson_trace_normalized;

DROP PROCEDURE IF EXISTS sp_register_case;

DELIMITER $$

CREATE PROCEDURE sp_register_case
(
    IN p_case_id INT,
    IN p_complaint_id INT,
    IN p_priority VARCHAR(20),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_message = '';

    IF p_case_id IS NULL OR p_complaint_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Case ID and Complaint ID are required';
    END IF;

    IF p_priority IS NULL OR
       p_priority NOT IN ('Critical', 'High', 'Medium', 'Low') THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid case priority';
    END IF;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO v_count
    FROM COMPLAINT
    WHERE Complaint_ID = p_complaint_id
    AND Status = 'Verified';

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Complaint does not exist or is not verified';

    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM `CASE`
    WHERE Case_ID = p_case_id
       OR Complaint_ID = p_complaint_id;

    IF v_count > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Case ID already exists or complaint is already converted';

    END IF;

    INSERT INTO `CASE`
    (
        Case_ID,
        Complaint_ID,
        Registration_Date,
        Priority_Level,
        Status
    )
    VALUES
    (
        p_case_id,
        p_complaint_id,
        CURRENT_DATE,
        p_priority,
        'Under Investigation'
    );

    SET p_message = 'Case registered successfully';

    COMMIT;

END$$

DELIMITER ;
