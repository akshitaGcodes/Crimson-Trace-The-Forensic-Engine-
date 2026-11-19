DROP DATABASE IF EXISTS defaultdb;
CREATE DATABASE defaultdb;
USE defaultdb;

-- ---------------------------------------------------------------------
-- 1. VICTIM
-- ---------------------------------------------------------------------
CREATE TABLE VICTIM (
    Victim_ID   INT           PRIMARY KEY,
    Name        VARCHAR(100)  NOT NULL,
    Phone       VARCHAR(15)   NOT NULL UNIQUE,
    Email       VARCHAR(100)  CHECK (Email LIKE '%@%.%'),
    Address     VARCHAR(255)  DEFAULT 'Unspecified'
);

-- ---------------------------------------------------------------------
-- 2. COMPLAINT
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- 3. CASE   (CASE is a reserved word in MySQL -> but koi aur naam nahi ho sakta tha hence work around used here)
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- 4. INVESTIGATOR   (RANK is reserved as well so ek aur work around)
-- ---------------------------------------------------------------------
CREATE TABLE INVESTIGATOR (
    Investigator_ID  INT           PRIMARY KEY,
    Name             VARCHAR(100)  NOT NULL,
    `Rank`           VARCHAR(50)   NOT NULL,
    Badge_Number     VARCHAR(30)   NOT NULL UNIQUE,
    Specialization   VARCHAR(100)  NOT NULL,
    Contact          VARCHAR(50)   NOT NULL
);

-- ---------------------------------------------------------------------
-- 5. INVESTIGATOR_ASSIGNMENT   
-- ---------------------------------------------------------------------
CREATE TABLE INVESTIGATOR_ASSIGNMENT (
    Case_ID          INT,
    Investigator_ID  INT,
    Assigned_Date    DATE         DEFAULT (CURRENT_DATE),
    Role             VARCHAR(50)  NOT NULL,
    PRIMARY KEY (Case_ID, Investigator_ID),
    FOREIGN KEY (Case_ID)         REFERENCES `CASE`(Case_ID),
    FOREIGN KEY (Investigator_ID) REFERENCES INVESTIGATOR(Investigator_ID)
);

-- ---------------------------------------------------------------------
-- 6. SUSPECT
-- ---------------------------------------------------------------------
CREATE TABLE SUSPECT (
    Suspect_ID      INT           PRIMARY KEY,
    Case_ID         INT,
    Name            VARCHAR(100)  NOT NULL,
    Alias           VARCHAR(100)  DEFAULT 'Unknown',
    Govt_ID         VARCHAR(50)   NULL UNIQUE,
    Address         VARCHAR(255)  DEFAULT 'Absconding/Unknown',
    Custody_Status  VARCHAR(30)   DEFAULT 'Wanted'
        CHECK (Custody_Status IN ('Wanted','Under Surveillance','Arrested','Bailed')),
    FOREIGN KEY (Case_ID) REFERENCES `CASE`(Case_ID)
);

-- ---------------------------------------------------------------------
-- 7. EVIDENCE
-- ---------------------------------------------------------------------
CREATE TABLE EVIDENCE (
    Evidence_ID       INT           PRIMARY KEY,
    Case_ID           INT,
    Item_Type         VARCHAR(50)   NOT NULL,
    Serial_Number     VARCHAR(100)  DEFAULT 'N/A',
    Seizure_Date      DATE          NOT NULL,
    Current_Location  VARCHAR(100)  NOT NULL,
    FOREIGN KEY (Case_ID) REFERENCES `CASE`(Case_ID)
);

-- ---------------------------------------------------------------------
-- 8. EVIDENCE_CUSTODY   (chain of custody useful table hain)
-- ---------------------------------------------------------------------
CREATE TABLE EVIDENCE_CUSTODY (
    Custody_Log_ID  INT           PRIMARY KEY,
    Evidence_ID     INT,
    Handled_By      INT,
    Transfer_Date   TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    Purpose         VARCHAR(255)  NOT NULL,
    Location        VARCHAR(100)  NOT NULL,
    FOREIGN KEY (Evidence_ID) REFERENCES EVIDENCE(Evidence_ID),
    FOREIGN KEY (Handled_By)  REFERENCES INVESTIGATOR(Investigator_ID)
);

-- ---------------------------------------------------------------------
-- 9. DIGITAL_HASH_LOG
-- ---------------------------------------------------------------------
CREATE TABLE DIGITAL_HASH_LOG (
    Hash_ID          INT           PRIMARY KEY,
    Evidence_ID      INT,
    Hash_Algorithm   VARCHAR(20)
        CHECK (Hash_Algorithm IN ('SHA-256','MD5','SHA-512')),
    Hash_Value       VARCHAR(128)  NOT NULL,
    Calculated_Date  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    Verified_By      INT,
    FOREIGN KEY (Evidence_ID) REFERENCES EVIDENCE(Evidence_ID),
    FOREIGN KEY (Verified_By) REFERENCES INVESTIGATOR(Investigator_ID)
);

-- ---------------------------------------------------------------------
-- 10. FORENSIC_ANALYSIS
-- ---------------------------------------------------------------------
CREATE TABLE FORENSIC_ANALYSIS (
    Analysis_ID    INT            PRIMARY KEY,
    Evidence_ID    INT,
    Examiner_ID    INT,
    Tools_Used     VARCHAR(255)   NOT NULL,
    Findings       VARCHAR(2000)  NOT NULL,
    Analysis_Date  DATE           DEFAULT (CURRENT_DATE),
    FOREIGN KEY (Evidence_ID) REFERENCES EVIDENCE(Evidence_ID),
    FOREIGN KEY (Examiner_ID) REFERENCES INVESTIGATOR(Investigator_ID)
);

-- ---------------------------------------------------------------------
-- 11. INVESTIGATION_LOG
-- ---------------------------------------------------------------------
CREATE TABLE INVESTIGATION_LOG (
    Log_ID            INT            PRIMARY KEY,
    Case_ID           INT,
    Investigator_ID   INT,
    Activity_Details  VARCHAR(2000)  NOT NULL,
    Log_Timestamp     TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Case_ID)         REFERENCES `CASE`(Case_ID),
    FOREIGN KEY (Investigator_ID) REFERENCES INVESTIGATOR(Investigator_ID)
);

-- ---------------------------------------------------------------------
-- 12. COURT_HEARING
-- ---------------------------------------------------------------------
CREATE TABLE COURT_HEARING (
    Hearing_ID       INT           PRIMARY KEY,
    Case_ID          INT,
    Court_Name       VARCHAR(100)  NOT NULL,
    Hearing_Date     DATE          NOT NULL,
    Presiding_Judge  VARCHAR(100)  NOT NULL,
    Hearing_Outcome  VARCHAR(500)  DEFAULT 'Pending',
    FOREIGN KEY (Case_ID) REFERENCES `CASE`(Case_ID)
);

-- ---------------------------------------------------------------------
-- 13. CASE_RESOLUTION
-- ---------------------------------------------------------------------
CREATE TABLE CASE_RESOLUTION (
    Resolution_ID  INT            PRIMARY KEY,
    Case_ID        INT            UNIQUE,
    Final_Outcome  VARCHAR(50)
        CHECK (Final_Outcome IN ('Convicted','Acquitted','Settled','Unsolved/Archived')),
    Closure_Date   DATE           DEFAULT (CURRENT_DATE),
    Summary        VARCHAR(2000)  NOT NULL,
    FOREIGN KEY (Case_ID) REFERENCES `CASE`(Case_ID)
);


SHOW TABLES;
