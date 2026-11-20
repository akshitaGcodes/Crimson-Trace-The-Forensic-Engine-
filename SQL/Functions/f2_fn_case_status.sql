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
SET @case1 = (
    SELECT Case_ID
    FROM `CASE`
    ORDER BY Case_ID
    LIMIT 1
);

SELECT @case1 AS Selected_Case_ID;

SELECT fn_case_status(@case1) AS Case_Status;