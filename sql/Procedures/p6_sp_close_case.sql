/* Procedure: Procedure: Close investigation case */

USE crimson_trace_normalized;
DROP PROCEDURE IF EXISTS sp_close_case;

DELIMITER $$

CREATE PROCEDURE sp_close_case
(
    IN p_resolution_id INT,
    IN p_case_id INT,
    IN p_outcome VARCHAR(50),
    IN p_summary VARCHAR(2000),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_count INT DEFAULT 0;
    DECLARE v_description VARCHAR(100);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    CASE p_outcome

        WHEN 'Convicted' THEN
            SET v_description = 'Case closed with conviction';

        WHEN 'Acquitted' THEN
            SET v_description = 'Case closed with acquittal';

        WHEN 'Settled' THEN
            SET v_description = 'Case closed after settlement';

        WHEN 'Unsolved/Archived' THEN
            SET v_description = 'Case archived without resolution';

        ELSE
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid case outcome';

    END CASE;

    IF p_summary IS NULL OR TRIM(p_summary) = '' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Resolution summary is required';

    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_count
    FROM `CASE`
    WHERE Case_ID = p_case_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Case does not exist';

    END IF;

    SELECT COUNT(*) INTO v_count
    FROM CASE_RESOLUTION
    WHERE Case_ID = p_case_id
       OR Resolution_ID = p_resolution_id;

    IF v_count > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Case already resolved or Resolution ID exists';

    END IF;

    UPDATE `CASE`
    SET Status = 'Closed'
    WHERE Case_ID = p_case_id;

    INSERT INTO CASE_RESOLUTION
    (
        Resolution_ID,
        Case_ID,
        Final_Outcome,
        Closure_Date,
        Summary
    )
    VALUES
    (
        p_resolution_id,
        p_case_id,
        p_outcome,
        CURRENT_DATE,
        p_summary
    );

    SET p_message = v_description;

    COMMIT;

END$$

DELIMITER ;
USE crimson_trace_normalized;

SET @message = '';

CALL sp_close_case(
    153,
    5003,
    'Acquitted',
    'Investigation completed and the accused was acquitted.',
    @message
);

SELECT @message AS Result;

SELECT *
FROM `CASE`
WHERE Case_ID = 5003;

SELECT *
FROM CASE_RESOLUTION
WHERE Resolution_ID = 153;