/* Procedure: Update suspect custody status */
USE crimson_trace_normalized;
DROP PROCEDURE IF EXISTS sp_update_suspect_status;

DELIMITER $$

CREATE PROCEDURE sp_update_suspect_status
(
    IN p_suspect_id INT,
    INOUT p_status VARCHAR(30),
    OUT p_rows_changed INT
)
BEGIN

    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_count
    FROM SUSPECT
    WHERE Suspect_ID = p_suspect_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Suspect does not exist';

    END IF;

    SET p_status =
    CASE LOWER(TRIM(p_status))

        WHEN 'wanted' THEN 'Wanted'

        WHEN 'under surveillance' THEN 'Under Surveillance'

        WHEN 'arrested' THEN 'Arrested'

        WHEN 'bailed' THEN 'Bailed'

        ELSE NULL

    END;

    IF p_status IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid custody status';

    END IF;

    UPDATE SUSPECT
    SET Custody_Status = p_status
    WHERE Suspect_ID = p_suspect_id;

    SET p_rows_changed = ROW_COUNT();

END$$

DELIMITER ;
USE crimson_trace_normalized;

SET @status = 'Bailed';
SET @rows_changed = 0;

CALL sp_update_suspect_status(
    2001,
    @status,
    @rows_changed
);

SELECT
    @status AS Updated_Status,
    @rows_changed AS Rows_Changed;

SELECT *
FROM SUSPECT
WHERE Suspect_ID = 2001;

SELECT *
FROM AUDIT_LOG
WHERE Table_Name = 'SUSPECT'
AND Record_ID = 2001;