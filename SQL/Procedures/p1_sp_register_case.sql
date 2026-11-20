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


USE crimson_trace_normalized;

-- Find a fresh Case ID
SET @new_case_id = (
    SELECT COALESCE(MAX(Case_ID), 0) + 1
    FROM `CASE`
);

-- Find an unused verified complaint
SET @new_complaint_id = (
    SELECT C.Complaint_ID
    FROM COMPLAINT C
    LEFT JOIN `CASE` CS
        ON C.Complaint_ID = CS.Complaint_ID
    WHERE C.Status = 'Verified'
      AND CS.Case_ID IS NULL
    ORDER BY C.Complaint_ID
    LIMIT 1
);

-- Check selected IDs before execution
SELECT
    @new_case_id AS New_Case_ID,
    @new_complaint_id AS Selected_Complaint_ID;

-- Execute procedure
SET @message = '';

CALL sp_register_case(
    @new_case_id,
    @new_complaint_id,
    'High',
    @message
);

-- Display result
SELECT @message AS Result;

SELECT *
FROM `CASE`
WHERE Case_ID = @new_case_id;

SELECT *
FROM COMPLAINT
WHERE Complaint_ID = @new_complaint_id;
