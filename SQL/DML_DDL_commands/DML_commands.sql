/* DML — DATA MANIPULATION LANGUAGE commands - INSERT, SELECT, UPDATE and DELETE*/
USE crimson_trace_normalized;
CREATE TEMPORARY TABLE CT_DML_DEMO
(
    Demo_ID INT PRIMARY KEY,
    Evidence_Type VARCHAR(100),
    Status VARCHAR(30)
);
/* insert table */ 
INSERT INTO CT_DML_DEMO
VALUES
(1, 'Laptop', 'Collected'),
(2, 'Mobile Phone', 'Under Examination'),
(3, 'Storage Device', 'Verified');
SELECT * FROM CT_DML_DEMO;

/*select command */ 
SELECT *
FROM CT_DML_DEMO
WHERE Status = 'Verified';

/*UPDATE table */ 
UPDATE CT_DML_DEMO
SET Status = 'Verified'
WHERE Demo_ID = 2;
SELECT * FROM CT_DML_DEMO;

/*DELETE */ 
DELETE FROM CT_DML_DEMO
WHERE Demo_ID = 3;
SELECT * FROM CT_DML_DEMO;

DROP TEMPORARY TABLE CT_DML_DEMO;
