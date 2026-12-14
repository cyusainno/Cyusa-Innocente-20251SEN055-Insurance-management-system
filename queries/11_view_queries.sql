-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 6: View query evidence
--
-- Run as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB
-- after database/ddl/04_views.sql.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET LINESIZE 220
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

PROMPT ================================================================
PROMPT QUERY 1: Multi-table member coverage report
PROMPT ================================================================

SELECT member_id,
       household_id,
       district_name,
       province,
       enrollment_id,
       coverage_period,
       payment_status
FROM vw_member_coverage_report
ORDER BY member_id
FETCH FIRST 20 ROWS ONLY;

PROMPT ================================================================
PROMPT QUERY 2: Claims summary grouped by provider and status
PROMPT ================================================================

SELECT provider_name,
       claim_status,
       total_claims,
       total_claimed_rwf,
       average_claimed_rwf
FROM vw_claims_by_provider_status
ORDER BY provider_name, claim_status;

PROMPT ================================================================
PROMPT QUERY 3: Protected active-member view
PROMPT ================================================================

SELECT member_id,
       household_id,
       sex,
       age_years,
       relationship_to_head,
       member_status
FROM vw_active_members_readonly
ORDER BY member_id
FETCH FIRST 20 ROWS ONLY;
