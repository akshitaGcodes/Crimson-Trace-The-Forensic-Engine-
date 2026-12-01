/*  SQLWARNING handler */
/*    */
USE crimson_trace_normalized;

DROP PROCEDURE IF EXISTS sp_demo_warning_handler;

DELIMITER $$

CREATE PROCEDURE sp_demo_warning_handler()
BEGIN

    DECLARE v_warning INT DEFAULT 0;

    DECLARE CONTINUE HANDLER FOR SQLWARNING
        SET v_warning = 1;

    DROP TEMPORARY TABLE IF EXISTS tmp_warning_demo;

    CREATE TEMPORARY TABLE tmp_warning_demo
    (
        ID INT PRIMARY KEY,
        Description VARCHAR(5)
    );

    -- Strict SQL modes may raise an error instead
    -- of a truncation warning.
    INSERT INTO tmp_warning_demo
    VALUES (1, 'TOOLONG');

    SELECT
        'Warning handler demonstration' AS Message,
        v_warning AS Warning_Detected;

    DROP TEMPORARY TABLE tmp_warning_demo;

END$$

DELIMITER ;
CALL sp_demo_warning_handler();