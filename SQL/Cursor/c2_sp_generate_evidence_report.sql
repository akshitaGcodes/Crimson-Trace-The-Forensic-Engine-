
/* Cursor 2: Generate evidence custody report */

DROP PROCEDURE IF EXISTS sp_generate_evidence_report;

DELIMITER $$

CREATE PROCEDURE sp_generate_evidence_report
(
    IN p_case_id INT
)
BEGIN

    DECLARE v_done INT DEFAULT 0;

    DECLARE v_evidence_id INT;
    DECLARE v_item_type VARCHAR(50);
    DECLARE v_log_id INT;
    DECLARE v_transfer_date TIMESTAMP;
    DECLARE v_purpose VARCHAR(255);
    DECLARE v_investigator VARCHAR(100);
    DECLARE v_location VARCHAR(100);

    DECLARE cur_evidence CURSOR FOR

        SELECT
            E.Evidence_ID,
            E.Item_Type,
            EC.Custody_Log_ID,
            EC.Transfer_Date,
            EC.Purpose,
            I.Name,
            L.Location_Name

        FROM EVIDENCE E

        INNER JOIN EVIDENCE_CUSTODY EC
            ON E.Evidence_ID = EC.Evidence_ID

        LEFT JOIN INVESTIGATOR I
            ON EC.Handled_By = I.Investigator_ID

        INNER JOIN LOCATION L
            ON EC.Location_ID = L.Location_ID

        WHERE E.Case_ID = p_case_id

        ORDER BY EC.Transfer_Date, EC.Custody_Log_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_evidence_report;

    CREATE TEMPORARY TABLE tmp_evidence_report
    (
        Report_ID INT AUTO_INCREMENT PRIMARY KEY,
        Evidence_ID INT,
        Item_Type VARCHAR(50),
        Custody_Log_ID INT,
        Transfer_Date TIMESTAMP,
        Purpose VARCHAR(255),
        Investigator_Name VARCHAR(100),
        Location_Name VARCHAR(100)
    );

    OPEN cur_evidence;

    evidence_loop: LOOP

        FETCH cur_evidence
        INTO
            v_evidence_id,
            v_item_type,
            v_log_id,
            v_transfer_date,
            v_purpose,
            v_investigator,
            v_location;

        IF v_done = 1 THEN
            LEAVE evidence_loop;
        END IF;

        INSERT INTO tmp_evidence_report
        (
            Evidence_ID,
            Item_Type,
            Custody_Log_ID,
            Transfer_Date,
            Purpose,
            Investigator_Name,
            Location_Name
        )
        VALUES
        (
            v_evidence_id,
            v_item_type,
            v_log_id,
            v_transfer_date,
            v_purpose,
            v_investigator,
            v_location
        );

    END LOOP evidence_loop;

    CLOSE cur_evidence;

    SELECT *
    FROM tmp_evidence_report
    ORDER BY Transfer_Date, Custody_Log_ID;

    DROP TEMPORARY TABLE tmp_evidence_report;

END$$

DELIMITER ;
SELECT DISTINCT E.Case_ID
FROM EVIDENCE E
INNER JOIN EVIDENCE_CUSTODY EC
    ON E.Evidence_ID = EC.Evidence_ID
ORDER BY E.Case_ID;
SET @case1 = (
    SELECT MIN(E.Case_ID)
    FROM EVIDENCE E
    INNER JOIN EVIDENCE_CUSTODY EC
        ON E.Evidence_ID = EC.Evidence_ID
);

SELECT @case1 AS Selected_Case_ID;

CALL sp_generate_evidence_report(@case1);