-- ================================================================
-- Student: Cyusa Innocente | Student ID: 20251SEN055 | Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 10: Additional validation queries
-- Run as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB after final loading.
-- READ-ONLY: all statements are SELECT queries.
-- ================================================================

SET LINESIZE 220
SET PAGESIZE 100

PROMPT 1. Member, household, district and coverage join
SELECT m.member_id, h.household_id, d.district_name, d.province,
       e.coverage_period, e.payment_status
FROM members m
JOIN households h ON h.household_id = m.household_id
JOIN districts d ON d.district_id = h.district_id
LEFT JOIN enrollments e ON e.member_id = m.member_id
ORDER BY m.member_id
FETCH FIRST 20 ROWS ONLY;

PROMPT 2. Claims by provider and status
SELECT p.provider_name, c.claim_status, COUNT(*) AS claim_count,
       SUM(c.claimed_amount_rwf) AS total_claimed_rwf
FROM claims c
JOIN providers p ON p.provider_id = c.provider_id
GROUP BY p.provider_name, c.claim_status
ORDER BY p.provider_name, c.claim_status;

PROMPT 3. Member count by province
SELECT d.province, COUNT(m.member_id) AS member_count
FROM districts d
JOIN households h ON h.district_id = d.district_id
JOIN members m ON m.household_id = h.household_id
GROUP BY d.province
ORDER BY d.province;

PROMPT 4. Members older than the overall average
SELECT member_id, age_years
FROM members
WHERE age_years > (SELECT AVG(age_years) FROM members)
ORDER BY age_years DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT 5. Enrollments that have contribution events
SELECT e.enrollment_id, e.member_id, e.payment_status
FROM enrollments e
WHERE EXISTS (
    SELECT 1 FROM contributions c
    WHERE c.enrollment_id = e.enrollment_id
)
ORDER BY e.enrollment_id
FETCH FIRST 20 ROWS ONLY;

PROMPT 6. Claims summary view
SELECT * FROM vw_claims_by_provider_status
ORDER BY provider_name, claim_status
FETCH FIRST 20 ROWS ONLY;

PROMPT 7. Read-only active members view
SELECT * FROM vw_active_members_readonly
ORDER BY member_id
FETCH FIRST 20 ROWS ONLY;
