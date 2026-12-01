USE crimson_trace_normalized;
DELIMITER $$
DROP TRIGGER IF EXISTS trg_after_case_insert;
CREATE TRIGGER trg_after_case_insert
AFTER INSERT ON `CASE`
FOR EACH ROW
BEGIN

    UPDATE COMPLAINT
    SET Status = 'Converted'
    WHERE Complaint_ID = NEW.Complaint_ID;

END$$

DELIMITER ;

SELECT C.Complaint_ID, C.Status
FROM COMPLAINT C
LEFT JOIN `CASE` CS
ON C.Complaint_ID = CS.Complaint_ID
WHERE CS.Case_ID IS NULL
AND C.Status = 'Verified';