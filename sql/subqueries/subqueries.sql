-- =========================================================
-- 6. SUBQUERIES
-- =========================================================

-- 6.1 Scalar Subquery
-- Cases having more evidence records than the average evidence count per case
USE crimson_trace_normalized; 

SELECT
    Case_ID,
    COUNT(*) AS Evidence_Count
FROM EVIDENCE
GROUP BY Case_ID
HAVING COUNT(*) >
(
    SELECT AVG(Evidence_Count)
    FROM
    (
        SELECT COUNT(*) AS Evidence_Count
        FROM EVIDENCE
        GROUP BY Case_ID
    ) AS Evidence_Summary
);


-- =========================================================
-- 6.2 IN Subquery
-- Cases having at least one linked suspect
-- =========================================================

SELECT
    Case_ID,
    Priority_Level,
    Status
FROM `CASE`
WHERE Case_ID IN
(
    SELECT Case_ID
    FROM CASE_SUSPECT
);


-- =========================================================
-- 6.3 EXISTS Subquery
-- Investigators having at least one case assignment
-- =========================================================

SELECT
    I.Investigator_ID,
    I.Name,
    I.`Rank`
FROM INVESTIGATOR I
WHERE EXISTS
(
    SELECT 1
    FROM INVESTIGATOR_ASSIGNMENT IA
    WHERE IA.Investigator_ID = I.Investigator_ID
);


-- =========================================================
-- 6.4 NOT EXISTS Subquery
-- Investigators who have not been assigned any case
-- =========================================================

SELECT
    I.Investigator_ID,
    I.Name
FROM INVESTIGATOR I
WHERE NOT EXISTS
(
    SELECT 1
    FROM INVESTIGATOR_ASSIGNMENT IA
    WHERE IA.Investigator_ID = I.Investigator_ID
);


-- =========================================================
-- 6.5 Correlated Subquery
-- Investigators having above-average assignments
-- =========================================================

SELECT
    I.Investigator_ID,
    I.Name,
    (
        SELECT COUNT(*)
        FROM INVESTIGATOR_ASSIGNMENT IA
        WHERE IA.Investigator_ID = I.Investigator_ID
    ) AS Total_Assignments
FROM INVESTIGATOR I
WHERE
(
    SELECT COUNT(*)
    FROM INVESTIGATOR_ASSIGNMENT IA
    WHERE IA.Investigator_ID = I.Investigator_ID
)
>
(
    SELECT AVG(Assignment_Count)
    FROM
    (
        SELECT COUNT(*) AS Assignment_Count
        FROM INVESTIGATOR_ASSIGNMENT
        GROUP BY Investigator_ID
    ) AS Assignment_Summary
);
