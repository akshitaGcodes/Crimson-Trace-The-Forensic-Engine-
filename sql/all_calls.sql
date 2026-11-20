USE crimson_trace_normalized;

-- =====================================================================
--  1. STORED PROCEDURES  (p1 – p7)
-- =====================================================================

-- p1  sp_register_case(IN case_id, IN complaint_id, IN priority, OUT message)   (CHANGES DATA)
--     The complaint must have Status = 'Verified' (1004 is one).
CALL sp_register_case(5351, 1004, 'High', @msg);
SELECT @msg;                                            -- Case registered successfully
SELECT * FROM `CASE` WHERE Case_ID = 5351;              -- new case, Status 'Under Investigation'
SELECT Status FROM COMPLAINT WHERE Complaint_ID = 1004; -- Converted  (set by trg_after_case_insert)
-- error case: complaint 1001 is Rejected
CALL sp_register_case(5352, 1001, 'High', @msg);        -- ERROR 1644: Complaint does not exist or is not verified

-- p2  sp_assign_investigator(IN case_id, IN investigator_id, IN role, OUT message)   (CHANGES DATA)
CALL sp_assign_investigator(5351, 101, 'Lead Investigator', @msg);
SELECT @msg;                                            -- Investigator assigned successfully
CALL sp_assign_investigator(5351, 101, 'Lead Investigator', @msg);   -- ERROR 1644: Investigator already assigned

-- p3  sp_update_suspect_status(IN suspect_id, INOUT status, OUT rows_changed)   (CHANGES DATA)
SET @status = 'bailed';
CALL sp_update_suspect_status(2001, @status, @rows);
SELECT @status, @rows;                                  -- Bailed | 1
SELECT * FROM AUDIT_LOG ORDER BY Audit_ID DESC LIMIT 1; -- SUSPECT 2001 UPDATE Arrested -> Bailed  (trg_after_suspect_update)

-- p4  sp_transfer_evidence(IN log_id, IN evidence_id, IN investigator_id, IN location_id, IN purpose, OUT message)   (CHANGES DATA)
--     Investigator 330 is assigned to case 5142, which owns evidence 7001.
CALL sp_transfer_evidence(869, 7001, 330, 1, 'Vault Storage', @msg);
SELECT @msg;                                            -- Evidence transfer recorded successfully
CALL sp_transfer_evidence(870, 7001, 101, 1, 'Vault Storage', @msg); -- ERROR 1644: Investigator is not assigned to this evidence case

-- p5  sp_verify_evidence(IN verification_id, IN evidence_id, IN algorithm, IN recomputed_hash, IN investigator_id, OUT result)   (CHANGES DATA)
SELECT Hash_Value INTO @h FROM EVIDENCE_HASH WHERE Evidence_ID = 7001 AND Hash_Algorithm = 'SHA-256';
CALL sp_verify_evidence(351, 7001, 'SHA-256', @h, 357, @result);
SELECT @result;                                         -- INTACT
CALL sp_verify_evidence(352, 7001, 'SHA-256', 'deadbeef', 357, @result);
SELECT @result;                                         -- TAMPERED

-- p6  sp_close_case(IN resolution_id, IN case_id, IN outcome, IN summary, OUT message)   (CHANGES DATA)
CALL sp_close_case(151, 5351, 'Settled', 'Amount refunded to the victim', @msg);
SELECT @msg;                                            -- Case closed after settlement
SELECT Status FROM `CASE` WHERE Case_ID = 5351;         -- Closed
CALL sp_close_case(152, 5351, 'Dismissed', 'Test', @msg);   -- ERROR 1644: Invalid case outcome

-- p7  sp_generate_followup_calendar(IN case_id, IN days, IN loop_type)   loop_type = WHILE | REPEAT | LOOP
CALL sp_generate_followup_calendar(5001, 5, 'WHILE');   -- 5 rows: Day 1-5, CURRENT_DATE + 1 ... + 5
CALL sp_generate_followup_calendar(5001, 3, 'REPEAT');  -- 3 rows
CALL sp_generate_followup_calendar(5001, 4, 'LOOP');    -- 4 rows
CALL sp_generate_followup_calendar(5001, 31, 'WHILE');  -- ERROR 1644: Days must be between 1 and 30

-- =====================================================================
--  2. CURSOR PROCEDURES  (p8, p9 – final versions of c1, c2)
-- =====================================================================
CALL sp_display_case_investigators(5001);   -- 3 rows: 106 Gurpreet Goyal (Lead Investigator), 126 Simran Thomas (Forensic Tech), 223 Harpreet Mukherjee (Field Officer)
CALL sp_display_case_investigators(9999);   -- ERROR 1644: Invalid Case ID: Case does not exist
CALL sp_generate_evidence_report(5142);     -- 2 rows: custody history of evidence 7001
CALL sp_generate_evidence_report(5001);     -- empty set (case 5001 has no evidence)

-- =====================================================================
--  3. STORED FUNCTIONS  (f1 – f3)
-- =====================================================================
SELECT fn_evidence_count(5142);                         -- 1
SELECT fn_evidence_count(5001);                         -- 0
SELECT fn_case_status(5001);                            -- Under Investigation
SELECT fn_case_status(5003);                            -- Closed
SELECT fn_hash_integrity(7001, 'SHA-256');              -- INTACT
SELECT fn_hash_integrity(7267, 'SHA-256');              -- TAMPERED
SELECT fn_hash_integrity(7002, 'SHA-256');              -- HASH NOT FOUND
-- functions inside normal queries
SELECT Case_ID, fn_case_status(Case_ID) AS Status, fn_evidence_count(Case_ID) AS Evidence
FROM `CASE` ORDER BY Evidence DESC LIMIT 5;

-- =====================================================================
--  4. TRIGGERS  (they run automatically – these statements fire them)
-- =====================================================================
-- trg_after_case_insert      -> fired by sp_register_case above (complaint becomes Converted)
-- trg_after_suspect_update   -> fired by sp_update_suspect_status above (AUDIT_LOG row)
-- trg_before_suspect_insert  (should FAIL)
INSERT INTO SUSPECT (Suspect_ID, Name, Govt_ID, Last_Known_Address, Pincode, Custody_Status)
VALUES (9002, 'Test Suspect', NULL, 'Unknown', NULL, 'Missing');       -- ERROR 1644: Invalid suspect custody status
INSERT INTO SUSPECT (Suspect_ID, Name) VALUES (9003, '   ');           -- ERROR 1644: Suspect name cannot be empty
-- trg_before_evidence_delete (should FAIL)
DELETE FROM EVIDENCE WHERE Evidence_ID = 7001;                         -- ERROR 1644: Evidence cannot be deleted because custody history exists
-- trg_before_hash_update (should FAIL)
UPDATE EVIDENCE_HASH SET Hash_Value = CONCAT(Hash_Value, 'X')
WHERE Evidence_ID = 7001 AND Hash_Algorithm = 'SHA-256';               -- ERROR 1644: Verified evidence hash cannot be modified
-- trg_after_resolution_delete   (CHANGES DATA – removes the resolution added by p6)
DELETE FROM CASE_RESOLUTION WHERE Resolution_ID = 151;
SELECT * FROM AUDIT_LOG ORDER BY Audit_ID DESC LIMIT 1;                -- CASE_RESOLUTION 151 DELETE
-- see all triggers
SHOW TRIGGERS;

-- =====================================================================
--  5. ERROR-HANDLING DEMOS
-- =====================================================================
CALL sp_validate_case(5001);           -- SUCCESS | Case exists in the database
CALL sp_validate_case(999999);         -- ERROR | Invalid Case ID: Case does not exist  (caught by EXIT HANDLER)
CALL sp_demo_continue_handler();       -- Duplicate record detected and handled, then (1, 'Original record')
CALL sp_find_investigator(101);        -- Ramesh Goswami
CALL sp_find_investigator(999999);     -- Investigator not found  (NOT FOUND handler)
CALL sp_demo_warning_handler();        -- Warning_Detected = 0  ('ABC' fits VARCHAR(5))
CALL sp_demo_resignal();               -- Error caught. Passing it to caller.  then ERROR 1644: Demonstration error

-- =====================================================================
--  6. VIEWS
-- =====================================================================
SELECT * FROM V_EVIDENCE_CURRENT_LOCATION LIMIT 5;                     
SELECT Integrity_Status, COUNT(*) FROM V_HASH_INTEGRITY GROUP BY Integrity_Status;   
SELECT * FROM V_HASH_INTEGRITY WHERE Integrity_Status = 'TAMPERED';   
SELECT * FROM V_OLD_COURT_HEARING LIMIT 5;                             
SELECT * FROM defaultdb.VICTIM EXCEPT SELECT * FROM V_OLD_VICTIM;       

-- =====================================================================
--  7. LIST EVERYTHING THAT EXISTS
-- =====================================================================
SHOW PROCEDURE STATUS WHERE Db = 'crimson_trace_normalized';
SHOW FUNCTION STATUS  WHERE Db = 'crimson_trace_normalized';
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- =====================================================================
--  CLEANUP – undo the test data (run at the end)
-- =====================================================================
DELETE FROM HASH_VERIFICATION WHERE Verification_ID IN (351, 352);
DELETE FROM EVIDENCE_CUSTODY WHERE Custody_Log_ID = 869;
DELETE FROM CASE_RESOLUTION WHERE Resolution_ID = 151;     -
DELETE FROM INVESTIGATOR_ASSIGNMENT WHERE Case_ID = 5351;
DELETE FROM `CASE` WHERE Case_ID = 5351;
UPDATE COMPLAINT SET Status = 'Verified' WHERE Complaint_ID = 1004;
UPDATE SUSPECT SET Custody_Status = 'Arrested' WHERE Suspect_ID = 2001;
