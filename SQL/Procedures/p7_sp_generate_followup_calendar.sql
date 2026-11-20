
USE crimson_trace_normalized;

DROP PROCEDURE IF EXISTS sp_generate_followup_calendar;

DELIMITER $$

CREATE PROCEDURE sp_generate_followup_calendar(
    IN p_case_id INT,
    IN p_days INT,
    IN p_loop_type VARCHAR(10)
)
BEGIN
    DECLARE v_counter INT DEFAULT 1;
    DECLARE v_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_count
    FROM `CASE`
    WHERE Case_ID = p_case_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Case does not exist';
    END IF;

    IF p_days IS NULL OR p_days < 1 OR p_days > 30 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Days must be between 1 and 30';
    END IF;

    IF p_loop_type IS NULL OR
       UPPER(p_loop_type) NOT IN ('WHILE', 'REPEAT', 'LOOP') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid loop type';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_followup_calendar;

    CREATE TEMPORARY TABLE tmp_followup_calendar (
        Day_Number INT PRIMARY KEY,
        Case_ID INT,
        Followup_Date DATE
    );

    IF UPPER(p_loop_type) = 'WHILE' THEN

        SET v_counter = 1;

        WHILE v_counter <= p_days DO

            INSERT INTO tmp_followup_calendar
            VALUES (
                v_counter,
                p_case_id,
                DATE_ADD(CURRENT_DATE, INTERVAL v_counter DAY)
            );

            SET v_counter = v_counter + 1;

        END WHILE;

    ELSEIF UPPER(p_loop_type) = 'REPEAT' THEN

        SET v_counter = 1;

        REPEAT

            INSERT INTO tmp_followup_calendar
            VALUES (
                v_counter,
                p_case_id,
                DATE_ADD(CURRENT_DATE, INTERVAL v_counter DAY)
            );

            SET v_counter = v_counter + 1;

        UNTIL v_counter > p_days
        END REPEAT;

    ELSE

        SET v_counter = 1;

        calendar_loop: LOOP

            IF v_counter > p_days THEN
                LEAVE calendar_loop;
            END IF;

            INSERT INTO tmp_followup_calendar
            VALUES (
                v_counter,
                p_case_id,
                DATE_ADD(CURRENT_DATE, INTERVAL v_counter DAY)
            );

            SET v_counter = v_counter + 1;

        END LOOP calendar_loop;

    END IF;

    SELECT * FROM tmp_followup_calendar;

    DROP TEMPORARY TABLE tmp_followup_calendar;

END$$

DELIMITER ;
CALL sp_generate_followup_calendar(5001, 5, 'WHILE');