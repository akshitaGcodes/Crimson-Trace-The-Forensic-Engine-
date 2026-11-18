/* 2. Function: Get case status*/

DROP FUNCTION IF EXISTS fn_case_status;

DELIMITER $$

CREATE FUNCTION fn_case_status
(
    p_case_id INT
)
RETURNS VARCHAR(30)
NOT DETERMINISTIC
READS SQL DATA
BEGIN

    DECLARE v_status VARCHAR(30) DEFAULT NULL;

    SELECT Status
    INTO v_status
    FROM `CASE`
    WHERE Case_ID = p_case_id;

    RETURN v_status;

END$$

DELIMITER ;
