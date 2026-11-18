/* 1. Function: Count evidence for a case */

DROP FUNCTION IF EXISTS fn_evidence_count;

DELIMITER $$

CREATE FUNCTION fn_evidence_count
(
    p_case_id INT
)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN

    DECLARE v_total INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_total
    FROM EVIDENCE
    WHERE Case_ID = p_case_id;

    RETURN v_total;

END$$

DELIMITER ;

