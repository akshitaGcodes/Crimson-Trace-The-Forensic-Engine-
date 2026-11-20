
-- =====================================================================
--  Crimson Trace – The Forensics Engine
--  NORMALIZED SCHEMA (1NF -> 2NF -> 3NF -> BCNF)          MySQL 8.0.36
--
--  Before : 13 tables  (database: crimson_trace)
--  After  : 24 tables  (database: crimson_trace_normalized)
--
--  It goes in its own database so both versions can sit side by side
--  for comparison. Section C at the bottom has views that rebuild the
--  OLD table shapes from the NEW tables (proof of lossless decomposition).
-- =====================================================================

DROP DATABASE IF EXISTS crimson_trace_normalized;
CREATE DATABASE crimson_trace_normalized;
USE crimson_trace_normalized;

-- =====================================================================
--  A. LOOKUP / NEW ENTITY TABLES (created first: others reference them)
-- =====================================================================

-- [NEW] 3NF fix: Pincode -> City, State was a transitive dependency
--       hidden inside VICTIM.Address and SUSPECT.Address
CREATE TABLE PINCODE (
    Pincode  CHAR(6)      PRIMARY KEY CHECK (Pincode REGEXP '^[1-9][0-9]{5}$'),
    City     VARCHAR(60)  NOT NULL,
    State    VARCHAR(60)  NOT NULL
);

-- [NEW] 1NF fix: INVESTIGATOR.Specialization held several values
CREATE TABLE SPECIALIZATION (
    Specialization_ID    INT           PRIMARY KEY,
    Specialization_Name  VARCHAR(100)  NOT NULL UNIQUE
);

-- [NEW] 1NF fix: FORENSIC_ANALYSIS.Tools_Used held several values
CREATE TABLE FORENSIC_TOOL (
    Tool_ID    INT           PRIMARY KEY,
    Tool_Name  VARCHAR(100)  NOT NULL UNIQUE
);

-- [NEW] Redundancy fix: custody locations were repeated free text
CREATE TABLE LOCATION (
    Location_ID    INT           PRIMARY KEY,
    Location_Name  VARCHAR(100)  NOT NULL UNIQUE,
    Location_Type  VARCHAR(30)   NOT NULL
        CHECK (Location_Type IN ('Vault','Lab','Court','Police Station','Other'))
);

-- [NEW] 1NF fix: Court_Name held "name + branch" in one column
CREATE TABLE COURT (
    Court_ID    INT           PRIMARY KEY,
    Court_Name  VARCHAR(100)  NOT NULL,
    Branch      VARCHAR(100)  NOT NULL,
    UNIQUE (Court_Name, Branch)
);

-- [NEW] 3NF fix: Hearing_ID -> Presiding_Judge -> Court was transitive
CREATE TABLE JUDGE (
    Judge_ID    INT           PRIMARY KEY,
    Judge_Name  VARCHAR(100)  NOT NULL,
    Court_ID    INT           NOT NULL,
    FOREIGN KEY (Court_ID) REFERENCES COURT(Court_ID)
);

-- =====================================================================
--  B. CORE TABLES
-- =====================================================================

-- [MODIFIED] Address split into Street_Address + Pincode (1NF, 3NF)
CREATE TABLE VICTIM (
    Victim_ID       INT           PRIMARY KEY,
    Name            VARCHAR(100)  NOT NULL,
    Phone           VARCHAR(15)   NOT NULL UNIQUE,
    Email           VARCHAR(100)  CHECK (Email LIKE '%@%.%'),
    Street_Address  VARCHAR(200)  DEFAULT 'Unspecified',
    Pincode         CHAR(6),
    FOREIGN KEY (Pincode) REFERENCES PINCODE(Pincode)
);

-- [UNCHANGED] already in BCNF
CREATE TABLE COMPLAINT (
    Complaint_ID   INT            PRIMARY KEY,
    Victim_ID      INT,
    Incident_Type  VARCHAR(50)    NOT NULL,
    Incident_Date  DATE           NOT NULL,
    Details        VARCHAR(1000)  NOT NULL,
    Status         VARCHAR(30)    DEFAULT 'Submitted'
        CHECK (Status IN ('Submitted','Verified','Rejected','Converted')),
    FOREIGN KEY (Victim_ID) REFERENCES VICTIM(Victim_ID)
);

-- [UNCHANGED] already in BCNF (Case_ID and Complaint_ID are both candidate keys)
CREATE TABLE `CASE` (
    Case_ID            INT          PRIMARY KEY,
    Complaint_ID       INT          UNIQUE,
    Registration_Date  DATE         DEFAULT (CURRENT_DATE),
    Priority_Level     VARCHAR(20)
        CHECK (Priority_Level IN ('Critical','High','Medium','Low')),
    Status             VARCHAR(30)  DEFAULT 'Under Investigation'
        CHECK (Status IN ('Open','Under Investigation','Court Hearing','Closed')),
    FOREIGN KEY (Complaint_ID) REFERENCES COMPLAINT(Complaint_ID)
);

-- [MODIFIED] Specialization column removed (moved to INVESTIGATOR_SPECIALIZATION)
CREATE TABLE INVESTIGATOR (
    Investigator_ID  INT           PRIMARY KEY,
    Name             VARCHAR(100)  NOT NULL,
    `Rank`           VARCHAR(50)   NOT NULL,
    Badge_Number     VARCHAR(30)   NOT NULL UNIQUE,
    Contact          VARCHAR(50)   NOT NULL
);

-- [NEW] 1NF fix: one row per (investigator, specialization)
CREATE TABLE INVESTIGATOR_SPECIALIZATION (
    Investigator_ID    INT,
    Specialization_ID  INT,
    PRIMARY KEY (Investigator_ID, Specialization_ID),
    FOREIGN KEY (Investigator_ID)   REFERENCES INVESTIGATOR(Investigator_ID),
    FOREIGN KEY (Specialization_ID) REFERENCES SPECIALIZATION(Specialization_ID)
);

-- [UNCHANGED] already in BCNF
CREATE TABLE INVESTIGATOR_ASSIGNMENT (
    Case_ID          INT,
    Investigator_ID  INT,
    Assigned_Date    DATE         DEFAULT (CURRENT_DATE),
    Role             VARCHAR(50)  NOT NULL,
    PRIMARY KEY (Case_ID, Investigator_ID),
    FOREIGN KEY (Case_ID)         REFERENCES `CASE`(Case_ID),
    FOREIGN KEY (Investigator_ID) REFERENCES INVESTIGATOR(Investigator_ID)
);

-- [MODIFIED] Case_ID removed (2NF), Alias removed (1NF), Address split (1NF, 3NF)
CREATE TABLE SUSPECT (
    Suspect_ID          INT           PRIMARY KEY,
    Name                VARCHAR(100)  NOT NULL,
    Govt_ID             VARCHAR(50)   NULL UNIQUE,
    Last_Known_Address  VARCHAR(200)  DEFAULT 'Absconding/Unknown',
    Pincode             CHAR(6),
    Custody_Status      VARCHAR(30)   DEFAULT 'Wanted'
        CHECK (Custody_Status IN ('Wanted','Under Surveillance','Arrested','Bailed')),
    FOREIGN KEY (Pincode) REFERENCES PINCODE(Pincode)
);

-- [NEW] 1NF fix: a suspect can use many online handles
CREATE TABLE SUSPECT_ALIAS (
    Suspect_ID  INT,
    Alias       VARCHAR(100),
    PRIMARY KEY (Suspect_ID, Alias),
    FOREIGN KEY (Suspect_ID) REFERENCES SUSPECT(Suspect_ID)
);

-- [NEW] 2NF fix: suspect <-> case is really many-to-many
CREATE TABLE CASE_SUSPECT (
    Case_ID      INT,
    Suspect_ID   INT,
    Linked_Date  DATE  DEFAULT (CURRENT_DATE),
    PRIMARY KEY (Case_ID, Suspect_ID),
    FOREIGN KEY (Case_ID)    REFERENCES `CASE`(Case_ID),
    FOREIGN KEY (Suspect_ID) REFERENCES SUSPECT(Suspect_ID)
);

-- [MODIFIED] Current_Location removed: it is derived from the latest
--            EVIDENCE_CUSTODY row (see view V_EVIDENCE_CURRENT_LOCATION)
CREATE TABLE EVIDENCE (
    Evidence_ID    INT           PRIMARY KEY,
    Case_ID        INT,
    Item_Type      VARCHAR(50)   NOT NULL,
    Serial_Number  VARCHAR(100)  DEFAULT 'N/A',
    Seizure_Date   DATE          NOT NULL,
    FOREIGN KEY (Case_ID) REFERENCES `CASE`(Case_ID)
);

-- [MODIFIED] Location text -> Location_ID
CREATE TABLE EVIDENCE_CUSTODY (
    Custody_Log_ID  INT           PRIMARY KEY,
    Evidence_ID     INT           NOT NULL,
    Handled_By      INT,
    Transfer_Date   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    Purpose         VARCHAR(255)  NOT NULL,
    Location_ID     INT           NOT NULL,
    FOREIGN KEY (Evidence_ID) REFERENCES EVIDENCE(Evidence_ID),
    FOREIGN KEY (Handled_By)  REFERENCES INVESTIGATOR(Investigator_ID),
    FOREIGN KEY (Location_ID) REFERENCES LOCATION(Location_ID)
);

-- [NEW, replaces DIGITAL_HASH_LOG part 1] 3NF fix:
--   the reference hash depends on (Evidence_ID, Hash_Algorithm), not on Hash_ID
CREATE TABLE EVIDENCE_HASH (
    Evidence_ID      INT,
    Hash_Algorithm   VARCHAR(20)
        CHECK (Hash_Algorithm IN ('SHA-256','MD5','SHA-512')),
    Hash_Value       VARCHAR(128)  NOT NULL,
    Calculated_Date  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    Calculated_By    INT,
    PRIMARY KEY (Evidence_ID, Hash_Algorithm),
    FOREIGN KEY (Evidence_ID)   REFERENCES EVIDENCE(Evidence_ID),
    FOREIGN KEY (Calculated_By) REFERENCES INVESTIGATOR(Investigator_ID)
);

-- [NEW, replaces DIGITAL_HASH_LOG part 2] one row per re-verification.
--   Match/Tampered is NOT stored; it is computed in V_HASH_INTEGRITY.
CREATE TABLE HASH_VERIFICATION (
    Verification_ID   INT           PRIMARY KEY,
    Evidence_ID       INT           NOT NULL,
    Hash_Algorithm    VARCHAR(20)   NOT NULL,
    Recomputed_Value  VARCHAR(128)  NOT NULL,
    Verified_By       INT,
    Verified_At       TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Evidence_ID, Hash_Algorithm)
        REFERENCES EVIDENCE_HASH(Evidence_ID, Hash_Algorithm),
    FOREIGN KEY (Verified_By) REFERENCES INVESTIGATOR(Investigator_ID)
);

-- [MODIFIED] Tools_Used removed (moved to ANALYSIS_TOOL)
CREATE TABLE FORENSIC_ANALYSIS (
    Analysis_ID    INT            PRIMARY KEY,
    Evidence_ID    INT,
    Examiner_ID    INT,
    Findings       VARCHAR(2000)  NOT NULL,
    Analysis_Date  DATE           DEFAULT (CURRENT_DATE),
    FOREIGN KEY (Evidence_ID) REFERENCES EVIDENCE(Evidence_ID),
    FOREIGN KEY (Examiner_ID) REFERENCES INVESTIGATOR(Investigator_ID)
);

-- [NEW] 1NF fix: one row per (analysis, tool)
CREATE TABLE ANALYSIS_TOOL (
    Analysis_ID  INT,
    Tool_ID      INT,
    PRIMARY KEY (Analysis_ID, Tool_ID),
    FOREIGN KEY (Analysis_ID) REFERENCES FORENSIC_ANALYSIS(Analysis_ID),
    FOREIGN KEY (Tool_ID)     REFERENCES FORENSIC_TOOL(Tool_ID)
);

-- [MODIFIED] (Case_ID, Investigator_ID) now references INVESTIGATOR_ASSIGNMENT,
--            so only an officer assigned to the case can write in its log
CREATE TABLE INVESTIGATION_LOG (
    Log_ID            INT            PRIMARY KEY,
    Case_ID           INT            NOT NULL,
    Investigator_ID   INT            NOT NULL,
    Activity_Details  VARCHAR(2000)  NOT NULL,
    Log_Timestamp     TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Case_ID, Investigator_ID)
        REFERENCES INVESTIGATOR_ASSIGNMENT(Case_ID, Investigator_ID)
);

-- [MODIFIED] Court_Name + Presiding_Judge -> Judge_ID (court comes via JUDGE)
CREATE TABLE COURT_HEARING (
    Hearing_ID       INT           PRIMARY KEY,
    Case_ID          INT,
    Judge_ID         INT           NOT NULL,
    Hearing_Date     DATE          NOT NULL,
    Hearing_Outcome  VARCHAR(500)  DEFAULT 'Pending',
    FOREIGN KEY (Case_ID)  REFERENCES `CASE`(Case_ID),
    FOREIGN KEY (Judge_ID) REFERENCES JUDGE(Judge_ID)
);

-- [UNCHANGED] already in BCNF (Resolution_ID and Case_ID are both candidate keys)
CREATE TABLE CASE_RESOLUTION (
    Resolution_ID  INT            PRIMARY KEY,
    Case_ID        INT            UNIQUE,
    Final_Outcome  VARCHAR(50)
        CHECK (Final_Outcome IN ('Convicted','Acquitted','Settled','Unsolved/Archived')),
    Closure_Date   DATE           DEFAULT (CURRENT_DATE),
    Summary        VARCHAR(2000)  NOT NULL,
    FOREIGN KEY (Case_ID) REFERENCES `CASE`(Case_ID)
);

-- =====================================================================
--  C. VIEWS
-- =====================================================================

-- Derived data (replaces the stored EVIDENCE.Current_Location)
CREATE VIEW V_EVIDENCE_CURRENT_LOCATION AS
SELECT e.Evidence_ID,
       e.Item_Type,
       l.Location_Name  AS Current_Location,
       c.Transfer_Date  AS Since
FROM EVIDENCE e
LEFT JOIN (
    SELECT Evidence_ID, Location_ID, Transfer_Date,
           ROW_NUMBER() OVER (PARTITION BY Evidence_ID
                              ORDER BY Transfer_Date DESC, Custody_Log_ID DESC) AS rn
    FROM EVIDENCE_CUSTODY
) c  ON c.Evidence_ID = e.Evidence_ID AND c.rn = 1
LEFT JOIN LOCATION l ON l.Location_ID = c.Location_ID;

-- Derived data: tamper check is computed, never stored
CREATE VIEW V_HASH_INTEGRITY AS
SELECT v.Verification_ID,
       v.Evidence_ID,
       v.Hash_Algorithm,
       h.Hash_Value        AS Reference_Hash,
       v.Recomputed_Value,
       CASE WHEN v.Recomputed_Value = h.Hash_Value
            THEN 'Intact' ELSE 'TAMPERED' END AS Integrity_Status,
       v.Verified_By,
       v.Verified_At
FROM HASH_VERIFICATION v
JOIN EVIDENCE_HASH h
  ON h.Evidence_ID = v.Evidence_ID AND h.Hash_Algorithm = v.Hash_Algorithm;

-- ---------------------------------------------------------------------
--  "OLD SHAPE" views: join the decomposed tables back together to get
--  the original (un-normalized) table. If these return the same data
--  the old table held, the decomposition is LOSSLESS.
-- ---------------------------------------------------------------------

CREATE VIEW V_OLD_VICTIM AS
SELECT v.Victim_ID, v.Name, v.Phone, v.Email,
       CONCAT_WS(', ', v.Street_Address, p.City, p.State, v.Pincode) AS Address
FROM VICTIM v
LEFT JOIN PINCODE p ON p.Pincode = v.Pincode;

CREATE VIEW V_OLD_INVESTIGATOR AS
SELECT i.Investigator_ID, i.Name, i.`Rank`, i.Badge_Number,
       GROUP_CONCAT(s.Specialization_Name ORDER BY s.Specialization_Name SEPARATOR ', ')
           AS Specialization,
       i.Contact
FROM INVESTIGATOR i
LEFT JOIN INVESTIGATOR_SPECIALIZATION isp ON isp.Investigator_ID = i.Investigator_ID
LEFT JOIN SPECIALIZATION s               ON s.Specialization_ID = isp.Specialization_ID
GROUP BY i.Investigator_ID, i.Name, i.`Rank`, i.Badge_Number, i.Contact;

CREATE VIEW V_OLD_SUSPECT AS
SELECT s.Suspect_ID, cs.Case_ID, s.Name,
       COALESCE(a.Aliases, 'Unknown') AS Alias,
       s.Govt_ID,
       CONCAT_WS(', ', s.Last_Known_Address, p.City, p.State, s.Pincode) AS Address,
       s.Custody_Status
FROM SUSPECT s
LEFT JOIN CASE_SUSPECT cs ON cs.Suspect_ID = s.Suspect_ID
LEFT JOIN PINCODE p       ON p.Pincode = s.Pincode
LEFT JOIN (
    SELECT Suspect_ID, GROUP_CONCAT(Alias ORDER BY Alias SEPARATOR ', ') AS Aliases
    FROM SUSPECT_ALIAS GROUP BY Suspect_ID
) a ON a.Suspect_ID = s.Suspect_ID;

CREATE VIEW V_OLD_EVIDENCE AS
SELECT e.Evidence_ID, e.Case_ID, e.Item_Type, e.Serial_Number, e.Seizure_Date,
       cl.Current_Location
FROM EVIDENCE e
LEFT JOIN V_EVIDENCE_CURRENT_LOCATION cl ON cl.Evidence_ID = e.Evidence_ID;

CREATE VIEW V_OLD_EVIDENCE_CUSTODY AS
SELECT ec.Custody_Log_ID, ec.Evidence_ID, ec.Handled_By, ec.Transfer_Date,
       ec.Purpose, l.Location_Name AS Location
FROM EVIDENCE_CUSTODY ec
JOIN LOCATION l ON l.Location_ID = ec.Location_ID;

CREATE VIEW V_OLD_DIGITAL_HASH_LOG AS
SELECT v.Verification_ID AS Hash_ID, v.Evidence_ID, v.Hash_Algorithm,
       h.Hash_Value, h.Calculated_Date, v.Verified_By
FROM HASH_VERIFICATION v
JOIN EVIDENCE_HASH h
  ON h.Evidence_ID = v.Evidence_ID AND h.Hash_Algorithm = v.Hash_Algorithm;

CREATE VIEW V_OLD_FORENSIC_ANALYSIS AS
SELECT fa.Analysis_ID, fa.Evidence_ID, fa.Examiner_ID,
       GROUP_CONCAT(t.Tool_Name ORDER BY t.Tool_Name SEPARATOR ', ') AS Tools_Used,
       fa.Findings, fa.Analysis_Date
FROM FORENSIC_ANALYSIS fa
LEFT JOIN ANALYSIS_TOOL at2 ON at2.Analysis_ID = fa.Analysis_ID
LEFT JOIN FORENSIC_TOOL t   ON t.Tool_ID = at2.Tool_ID
GROUP BY fa.Analysis_ID, fa.Evidence_ID, fa.Examiner_ID, fa.Findings, fa.Analysis_Date;

CREATE VIEW V_OLD_COURT_HEARING AS
SELECT ch.Hearing_ID, ch.Case_ID,
       CONCAT(c.Court_Name, ' - ', c.Branch) AS Court_Name,
       ch.Hearing_Date,
       j.Judge_Name AS Presiding_Judge,
       ch.Hearing_Outcome
FROM COURT_HEARING ch
JOIN JUDGE j ON j.Judge_ID = ch.Judge_ID
JOIN COURT c ON c.Court_ID = j.Court_ID;

SHOW FULL TABLES;
