DELIMITER $$

CREATE TRIGGER trg_after_case_insert
AFTER INSERT ON 'CASE'
FOR EACH ROW
BEGIN

    UPDATE COMPLAINT
    SET Status = 'Converted'
    WHERE Complaint_ID = NEW.Complaint_ID;

END$$

DELIMITER ;
