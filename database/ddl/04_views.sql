-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 6: Create and query database views
--
-- Run as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB
-- after 01_create_tables.sql and 02_constraints.sql.
--
-- View 1: multi-table member coverage report.
-- View 2: grouped claim summary by provider and claim status.
-- View 3: active-member view protected WITH READ ONLY.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 220
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB' THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Connect to B_20251SEN055_CYUSA_MS_DB before running this script.');
    END IF;

    IF v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Run this script as CYUSA_ADMIN.');
    END IF;
END;
/

PROMPT ================================================================
PROMPT TASK 6A: Reporting view joining MEMBERS, HOUSEHOLDS,
PROMPT DISTRICTS and ENROLLMENTS
PROMPT ================================================================

CREATE OR REPLACE VIEW vw_member_coverage_report AS
SELECT
    m.member_id,
    m.sex,
    m.age_years,
    m.relationship_to_head,
    m.member_status,
    h.household_id,
    h.residence_type,
    h.household_size,
    d.district_id,
    d.district_name,
    d.province,
    e.enrollment_id,
    e.coverage_period,
    e.start_date,
    e.end_date,
    e.payment_status
FROM members m
JOIN households h
  ON h.household_id = m.household_id
JOIN districts d
  ON d.district_id = h.district_id
LEFT JOIN enrollments e
  ON e.member_id = m.member_id;

PROMPT ================================================================
PROMPT TASK 6B: Summary view using GROUP BY
PROMPT Claims count and claimed amounts by provider and claim status
PROMPT ================================================================

CREATE OR REPLACE VIEW vw_claims_by_provider_status AS
SELECT
    p.provider_id,
    p.provider_name,
    c.claim_status,
    COUNT(c.claim_id) AS total_claims,
    SUM(c.claimed_amount_rwf) AS total_claimed_rwf,
    ROUND(AVG(c.claimed_amount_rwf), 2) AS average_claimed_rwf
FROM providers p
JOIN claims c
  ON c.provider_id = p.provider_id
GROUP BY
    p.provider_id,
    p.provider_name,
    c.claim_status;

PROMPT ================================================================
PROMPT TASK 6C: Protected view using WITH READ ONLY
PROMPT Active members are visible through this view, but DML is blocked.
PROMPT ================================================================

CREATE OR REPLACE VIEW vw_active_members_readonly AS
SELECT
    member_id,
    household_id,
    sex,
    age_years,
    relationship_to_head,
    member_status
FROM members
WHERE member_status = 'Active'
WITH READ ONLY;

PROMPT ================================================================
PROMPT TASK 6D: Query each view
PROMPT ================================================================

PROMPT 1. Multi-table reporting view
SELECT *
FROM vw_member_coverage_report
ORDER BY member_id
FETCH FIRST 20 ROWS ONLY;

PROMPT 2. GROUP BY claim summary view
SELECT *
FROM vw_claims_by_provider_status
ORDER BY provider_name, claim_status
FETCH FIRST 20 ROWS ONLY;

PROMPT 3. Protected active-member view
SELECT *
FROM vw_active_members_readonly
ORDER BY member_id
FETCH FIRST 20 ROWS ONLY;

PROMPT ================================================================
PROMPT TASK 6E: Verify view definitions are valid
PROMPT ================================================================

SELECT view_name
FROM user_views
WHERE view_name IN (
    'VW_MEMBER_COVERAGE_REPORT',
    'VW_CLAIMS_BY_PROVIDER_STATUS',
    'VW_ACTIVE_MEMBERS_READONLY'
)
ORDER BY view_name;

SELECT object_name, status
FROM user_objects
WHERE object_type = 'VIEW'
  AND object_name IN (
    'VW_MEMBER_COVERAGE_REPORT',
    'VW_CLAIMS_BY_PROVIDER_STATUS',
    'VW_ACTIVE_MEMBERS_READONLY'
  )
ORDER BY object_name;

PROMPT Phase IV Task 6 view creation and query script complete.
PROMPT Note: views may return no rows until normalized project data is loaded.
