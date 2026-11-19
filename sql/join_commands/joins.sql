-- ============================================
-- 5. SQL JOINS - CRIMSON TRACE
-- All queries are READ-ONLY.
-- No changes are made to database tables.
-- ============================================
USE crimson_trace_normalized;

-- 5.1 INNER JOIN: Case, Complaint and Victim Details
SELECT
    CS.Case_ID,
    CS.Priority_Level,
    CS.Status AS Case_Status,
    C.Complaint_ID,
    C.Incident_Type,
    C.Incident_Date,
    V.Victim_ID,
    V.Name AS Victim_Name,
    V.Phone
FROM `CASE` CS
INNER JOIN COMPLAINT C
    ON CS.Complaint_ID = C.Complaint_ID
INNER JOIN VICTIM V
    ON C.Victim_ID = V.Victim_ID
ORDER BY CS.Case_ID;


-- 5.2 LEFT JOIN: All Cases with Evidence Details

SELECT
    CS.Case_ID,
    CS.Status,
    E.Evidence_ID,
    E.Item_Type,
    E.Seizure_Date
FROM `CASE` CS
LEFT JOIN EVIDENCE E
    ON CS.Case_ID = E.Case_ID
ORDER BY CS.Case_ID;


-- 5.2 (Additional): Cases Without Evidence

SELECT
    CS.Case_ID,
    CS.Status
FROM `CASE` CS
LEFT JOIN EVIDENCE E
    ON CS.Case_ID = E.Case_ID
WHERE E.Evidence_ID IS NULL;


-- 5.3 RIGHT JOIN: All Complaints and Their Cases

SELECT
    C.Complaint_ID,
    C.Incident_Type,
    C.Status AS Complaint_Status,
    CS.Case_ID,
    CS.Priority_Level,
    CS.Status AS Case_Status
FROM `CASE` CS
RIGHT JOIN COMPLAINT C
    ON CS.Complaint_ID = C.Complaint_ID
ORDER BY C.Complaint_ID;


-- 5.4 CROSS JOIN: Investigator and Forensic Tools

SELECT
    I.Investigator_ID,
    I.Name AS Investigator_Name,
    FT.Tool_ID,
    FT.Tool_Name
FROM INVESTIGATOR I
CROSS JOIN FORENSIC_TOOL FT;


-- 5.5 MULTI-TABLE JOIN: Evidence Chain of Custody Report

SELECT
    E.Evidence_ID,
    E.Item_Type,
    EC.Custody_Log_ID,
    EC.Transfer_Date,
    EC.Purpose,
    I.Name AS Handled_By,
    L.Location_Name
FROM EVIDENCE E
INNER JOIN EVIDENCE_CUSTODY EC
    ON E.Evidence_ID = EC.Evidence_ID
LEFT JOIN INVESTIGATOR I
    ON EC.Handled_By = I.Investigator_ID
INNER JOIN LOCATION L
    ON EC.Location_ID = L.Location_ID
ORDER BY E.Evidence_ID, EC.Transfer_Date;

-- ============================================
-- END OF READ-ONLY JOIN DEMONSTRATION
-- ============================================
