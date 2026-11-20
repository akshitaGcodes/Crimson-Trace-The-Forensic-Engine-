USE crimson_trace_normalized;
DROP PROCEDURE IF EXISTS sp_display_case_investigators;
DELIMITER $$

CREATE PROCEDURE sp_display_case_investigators(
    IN p_case_id INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_case_count INT DEFAULT 0;

    DECLARE v_investigator_id INT;
    DECLARE v_name VARCHAR(100);
    DECLARE v_rank VARCHAR(50);
    DECLARE v_role VARCHAR(50);
    DECLARE v_date DATE;

    DECLARE cur_investigators CURSOR FOR
        SELECT
            I.Investigator_ID,
            I.Name,
            I.`Rank`,
            IA.Role,
            IA.Assigned_Date
        FROM INVESTIGATOR_ASSIGNMENT IA
        INNER JOIN INVESTIGATOR I
            ON IA.Investigator_ID = I.Investigator_ID
        WHERE IA.Case_ID = p_case_id
        ORDER BY IA.Assigned_Date;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    -- Validate Case ID
    SELECT COUNT(*)
    INTO v_case_count
    FROM `CASE`
    WHERE Case_ID = p_case_id;

    IF v_case_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid Case ID: Case does not exist';
    END IF;

    -- Create temporary table with Primary Key
    DROP TEMPORARY TABLE IF EXISTS tmp_investigator_report;

    CREATE TEMPORARY TABLE tmp_investigator_report
    (
        Report_ID INT AUTO_INCREMENT PRIMARY KEY,
        Investigator_ID INT,
        Investigator_Name VARCHAR(100),
        Investigator_Rank VARCHAR(50),
        Assigned_Role VARCHAR(50),
        Assigned_Date DATE
    );

    -- Open Cursor
    OPEN cur_investigators;

    read_loop: LOOP

        FETCH cur_investigators
        INTO
            v_investigator_id,
            v_name,
            v_rank,
            v_role,
            v_date;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO tmp_investigator_report
        (
            Investigator_ID,
            Investigator_Name,
            Investigator_Rank,
            Assigned_Role,
            Assigned_Date
        )
        VALUES
        (
            v_investigator_id,
            v_name,
            v_rank,
            v_role,
            v_date
        );

    END LOOP read_loop;

    -- Close Cursor
    CLOSE cur_investigators;

    -- Display Final Report
    SELECT *
    FROM tmp_investigator_report
    ORDER BY Report_ID;

    -- Delete Temporary Table
    DROP TEMPORARY TABLE IF EXISTS tmp_investigator_report;

END$$

DELIMITER ;

-- Call the procedure separately

USE crimson_trace_normalized;

SET @case1 = (
    SELECT IA.Case_ID
    FROM INVESTIGATOR_ASSIGNMENT IA
    GROUP BY IA.Case_ID
    ORDER BY IA.Case_ID
    LIMIT 1
);

SELECT @case1 AS Selected_Case_ID;

CALL sp_display_case_investigators(@case1);