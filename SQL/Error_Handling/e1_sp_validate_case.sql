/*EXIT HANDLER with SQLEXCEPTION */
USE crimson_trace_normalized;

DROP PROCEDURE IF EXISTS sp_validate_case;

DELIMITER $$

CREATE PROCEDURE sp_validate_case
(
    IN p_case_id INT
)
BEGIN

    DECLARE v_count INT DEFAULT 0;
    DECLARE v_error_message VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN

        GET DIAGNOSTICS CONDITION 1
            v_error_message = MESSAGE_TEXT;

        SELECT
            'ERROR' AS Result,
            v_error_message AS Error_Message;

    END;

    SELECT COUNT(*)
    INTO v_count
    FROM `CASE`
    WHERE Case_ID = p_case_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid Case ID: Case does not exist';

    ELSE

        SELECT
            'SUCCESS' AS Result,
            'Case exists in the database' AS Message;

    END IF;

END$$

DELIMITER ;

CALL sp_validate_case(1);
CALL sp_validate_case(999999);
-- Successful case
CALL sp_validate_case(
    (SELECT Case_ID FROM `CASE` ORDER BY Case_ID LIMIT 1)
);

-- Invalid Case_ID
CALL sp_validate_case(999999);
