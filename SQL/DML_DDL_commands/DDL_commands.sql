/* DDL commands — DATA DEFINITION LANGUAGE create,alter,truncate,drop*/
USE crimson_trace_normalized;
/* create table */ 
CREATE TABLE IF NOT EXISTS CT_MAINTENANCE_LOG
(
    Log_ID INT PRIMARY KEY,
    Activity VARCHAR(100) NOT NULL,
    Performed_By VARCHAR(100),
    Activity_Date DATE DEFAULT (CURRENT_DATE)
);

DESC CT_MAINTENANCE_LOG;

/* alter table */
ALTER TABLE CT_MAINTENANCE_LOG
ADD COLUMN Remarks VARCHAR(255);
DESC CT_MAINTENANCE_LOG;

/* INSERT a record */
INSERT INTO CT_MAINTENANCE_LOG
(Log_ID, Activity, Performed_By, Remarks)
VALUES
(1, 'Database Backup', 'Administrator', 'Backup completed');

/* TRUNCATE TABLE */
TRUNCATE TABLE CT_MAINTENANCE_LOG;
SELECT * FROM CT_MAINTENANCE_LOG;

/* DROP TABLE */
DROP TABLE CT_MAINTENANCE_LOG;
