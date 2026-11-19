-- =========================================================
-- 7. TRANSACTIONS AND ACID PROPERTIES
-- CRIMSON TRACE - DEMONSTRATION
-- =========================================================

-- =========================================================
-- 7.1 CREATE DEMONSTRATION TABLES
-- =========================================================
USE crimson_trace_normalized; 
CREATE TABLE IF NOT EXISTS CT_TXN_DEMO
(
    Evidence_ID INT PRIMARY KEY,
    Location_ID INT NOT NULL,
    Transfer_Count INT DEFAULT 0,

    CHECK (Location_ID > 0),
    CHECK (Transfer_Count >= 0)

) ENGINE = InnoDB;


CREATE TABLE IF NOT EXISTS CT_TXN_AUDIT
(
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Evidence_ID INT,
    Old_Location INT,
    New_Location INT,
    Transfer_Time TIMESTAMP DEFAULT CURRENT_TIMESTAMP

) ENGINE = InnoDB;


-- =========================================================
-- INSERT DEMONSTRATION DATA
-- =========================================================

INSERT INTO CT_TXN_DEMO
(Evidence_ID, Location_ID, Transfer_Count)
VALUES
(900001, 1, 0)
ON DUPLICATE KEY UPDATE
Location_ID = 1,
Transfer_Count = 0;


-- =========================================================
-- CHECK INITIAL DATA
-- =========================================================

SELECT * FROM CT_TXN_DEMO;

SELECT * FROM CT_TXN_AUDIT;

-- =========================================================
--  COMMIT DEMONSTRATION
-- Transfer evidence from location 1 to location 2
-- =========================================================

START TRANSACTION;

UPDATE CT_TXN_DEMO
SET Location_ID = 2,
    Transfer_Count = Transfer_Count + 1
WHERE Evidence_ID = 900001;

INSERT INTO CT_TXN_AUDIT
(Evidence_ID, Old_Location, New_Location)
VALUES
(900001, 1, 2);

-- Check changes before saving
SELECT * FROM CT_TXN_DEMO;

SELECT * FROM CT_TXN_AUDIT;

-- Permanently save changes
COMMIT;


-- Verify committed changes
SELECT * FROM CT_TXN_DEMO;

SELECT * FROM CT_TXN_AUDIT;


-- =========================================================
--  ROLLBACK DEMONSTRATION
-- Attempt transfer from location 2 to location 3
-- Then reverse the entire transaction
-- =========================================================

START TRANSACTION;

UPDATE CT_TXN_DEMO
SET Location_ID = 3,
    Transfer_Count = Transfer_Count + 1
WHERE Evidence_ID = 900001;

INSERT INTO CT_TXN_AUDIT
(Evidence_ID, Old_Location, New_Location)
VALUES
(900001, 2, 3);

-- Undo all uncommitted changes
ROLLBACK;


-- Verify that changes have been reversed
SELECT * FROM CT_TXN_DEMO;

SELECT * FROM CT_TXN_AUDIT;


-- =========================================================
--  SAVEPOINT DEMONSTRATION
-- =========================================================

START TRANSACTION;

-- First update
UPDATE CT_TXN_DEMO
SET Location_ID = 3
WHERE Evidence_ID = 900001;

-- Create savepoint
SAVEPOINT S1;

-- Second update
UPDATE CT_TXN_DEMO
SET Transfer_Count = 10
WHERE Evidence_ID = 900001;

-- Undo only the second update
ROLLBACK TO SAVEPOINT S1;

-- Save the first update
COMMIT;


-- Verify savepoint result
SELECT * FROM CT_TXN_DEMO;


-- =========================================================
-- ISOLATION DEMONSTRATION
-- =========================================================

-- IMPORTANT:
-- Run the following statements in TWO separate MySQL sessions.
-- Do not run both sessions in the same query tab.


-- SESSION 1:
-- -------------------------------------
-- START TRANSACTION;
--
-- SELECT *
-- FROM CT_TXN_DEMO
-- WHERE Evidence_ID = 900001
-- FOR UPDATE;
--
-- Keep this transaction open.


-- SESSION 2:
-- -------------------------------------
-- START TRANSACTION;
--
-- UPDATE CT_TXN_DEMO
-- SET Location_ID = 4
-- WHERE Evidence_ID = 900001;
--
-- This update waits until Session 1 releases the row lock.


-- BACK TO SESSION 1:
-- -------------------------------------
-- COMMIT;


-- SESSION 2:
-- -------------------------------------
-- After Session 1 commits, the pending update proceeds.
-- Run:
--
-- COMMIT;


-- FINAL VERIFICATION:
-- -------------------------------------

SELECT * FROM CT_TXN_DEMO;

SELECT * FROM CT_TXN_AUDIT;
