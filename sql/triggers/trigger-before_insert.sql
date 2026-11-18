DELIMITER $$

CREATE TRIGGER trg_before_suspect_insert
BEFORE INSERT ON SUSPECT
FOR EACH ROW
BEGIN

    IF NEW.Name IS NULL OR TRIM(NEW.Name) = '' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Suspect name cannot be empty';

    END IF;

    IF NEW.Custody_Status IS NOT NULL
       AND NEW.Custody_Status NOT IN
       ('Wanted', 'Under Surveillance', 'Arrested', 'Bailed') THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Invalid suspect custody status';

    END IF;

END$$

DELIMITER ;

INSERT INTO SUSPECT
(Suspect_ID, Name, Govt_ID, Last_Known_Address, Pincode, Custody_Status)
VALUES
(9002, 'Test Suspect', NULL, 'Unknown', NULL, 'Missing');