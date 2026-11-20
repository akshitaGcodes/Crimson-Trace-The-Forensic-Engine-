/*   RESIGNAL demonstration  */
USE crimson_trace_normalized;

DROP PROCEDURE IF EXISTS sp_demo_resignal;

DELIMITER $$

CREATE PROCEDURE sp_demo_resignal()
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN

        SELECT 'Error caught. Passing it to caller.'
        AS Handler_Message;

        RESIGNAL;

    END;

    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Demonstration error';

END$$

DELIMITER ;
CALL sp_demo_resignal();
