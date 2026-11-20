USE crimson_trace_normalized;
DROP PROCEDURE IF EXISTS sp_display_case_investigators;

DELIMITER $$

CREATE PROCEDURE sp_display_case_investigators
(
    IN p_case_id INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;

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

    OPEN cur_investigators;

    read_loop: LOOP

        FETCH cur_investigators
        INTO v_investigator_id, v_name, v_rank, v_role, v_date;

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

    CLOSE cur_investigators;

    SELECT *
    FROM tmp_investigator_report
    ORDER BY Assigned_Date;

    DROP TEMPORARY TABLE tmp_investigator_report;

END$$

DELIMITER ;

SHOW CREATE PROCEDURE sp_display_case_investigators;

SELECT Case_ID
FROM INVESTIGATOR_ASSIGNMENT
GROUP BY Case_ID
ORDER BY Case_ID;

CALL sp_display_case_investigators(101);
