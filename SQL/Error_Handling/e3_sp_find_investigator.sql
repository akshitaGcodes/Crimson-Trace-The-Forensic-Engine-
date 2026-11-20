/*  NOT FOUND handler */
USE crimson_trace_normalized;

DROP PROCEDURE IF EXISTS sp_find_investigator;

DELIMITER $$

CREATE PROCEDURE sp_find_investigator
(
    IN p_investigator_id INT
)
BEGIN

    DECLARE v_name VARCHAR(100);
    DECLARE v_not_found INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = 1;

    SELECT Name
    INTO v_name
    FROM INVESTIGATOR
    WHERE Investigator_ID = p_investigator_id;

    IF v_not_found = 1 THEN

        SELECT 'Investigator not found' AS Message;

    ELSE

        SELECT v_name AS Investigator_Name;

    END IF;

END$$

DELIMITER ;
CALL sp_find_investigator(1);

CALL sp_find_investigator(999999);

-- Existing investigator
SET @investigator = (
    SELECT Investigator_ID
    FROM INVESTIGATOR
    ORDER BY Investigator_ID
    LIMIT 1
);

SELECT @investigator AS Selected_Investigator_ID;

CALL sp_find_investigator(@investigator);

-- Non-existing investigator
CALL sp_find_investigator(
    (SELECT COALESCE(MAX(Investigator_ID), 0) + 1
     FROM INVESTIGATOR)
);