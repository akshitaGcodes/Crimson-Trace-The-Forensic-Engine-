/* Procedure: Update suspect custody status */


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
