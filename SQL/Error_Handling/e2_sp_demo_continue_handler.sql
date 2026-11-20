/* CONTINUE HANDLER for duplicate records */
USE crimson_trace_normalized;

DROP PROCEDURE IF EXISTS sp_demo_continue_handler;

DELIMITER $$

CREATE PROCEDURE sp_demo_continue_handler()
BEGIN

    DECLARE v_duplicate INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR 1062
        SET v_duplicate = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_handler_demo;

    CREATE TEMPORARY TABLE tmp_handler_demo
    (
        ID INT PRIMARY KEY,
        Description VARCHAR(100)
    );

    INSERT INTO tmp_handler_demo
    VALUES (1, 'Original record');

    -- Duplicate primary key
    INSERT INTO tmp_handler_demo
    VALUES (1, 'Duplicate record');

    IF v_duplicate = 1 THEN

        SELECT 'Duplicate record detected and handled'
        AS Message;

    END IF;

    SELECT *
    FROM tmp_handler_demo;

    DROP TEMPORARY TABLE tmp_handler_demo;

END$$

DELIMITER ;
-- Demonstrates duplicate record handling
CALL sp_demo_continue_handler();
