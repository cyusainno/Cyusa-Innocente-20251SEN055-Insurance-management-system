-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 10: Final validation and testing
--
-- Run as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB
-- after Tasks 7, 8 and 9 have completed.
--
-- READ-ONLY: this script does not insert, update, delete, truncate,
-- enable or disable any project data or constraints.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON
SET LINESIZE 240
SET PAGESIZE 100
SET TRIMSPOOL ON
SET LONG 3000
SET LONGCHUNKSIZE 3000
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

PROMPT ================================================================
PROMPT TASK 10A: Confirm user and PDB
PROMPT ================================================================

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

PROMPT ================================================================
PROMPT TASK 10B: Compare raw, cleaned, import and final row counts
PROMPT ================================================================

WITH row_checks AS (
    SELECT '01_RAW_STAGING' AS check_name, 501 AS expected_rows, COUNT(*) AS actual_rows
    FROM stg_mutuelle_raw
    UNION ALL
    SELECT '02_CLEAN_STAGING', 500, COUNT(*)
    FROM stg_mutuelle_clean
    UNION ALL
    SELECT '03_FINAL_MEMBERS', 500, COUNT(*)
    FROM members
    UNION ALL
    SELECT '04_DISTRICTS_FINAL', 12, COUNT(*) FROM districts
    UNION ALL
    SELECT '05_HOUSEHOLDS_FINAL', 250, COUNT(*) FROM households
    UNION ALL
    SELECT '06_MEMBERS_FINAL', 500, COUNT(*) FROM members
    UNION ALL
    SELECT '07_PROVIDERS_FINAL', 15, COUNT(*) FROM providers
    UNION ALL
    SELECT '08_ENROLLMENTS_FINAL', 500, COUNT(*) FROM enrollments
    UNION ALL
    SELECT '09_CONTRIBUTIONS_FINAL', 800, COUNT(*) FROM contributions
    UNION ALL
    SELECT '10_CLAIMS_FINAL', 320, COUNT(*) FROM claims
    UNION ALL
    SELECT '11_SERVICES_FINAL', 6, COUNT(*) FROM services
    UNION ALL
    SELECT '12_CLAIM_SERVICES_FINAL', 478, COUNT(*) FROM claim_services
    UNION ALL
    SELECT '13_MEMBER_LANGUAGES_FINAL', 732, COUNT(*) FROM member_languages
    UNION ALL
    SELECT '14_MEMBER_ACCESSIBILITY_FINAL', 378, COUNT(*) FROM member_accessibility_needs
)
SELECT check_name,
       expected_rows,
       actual_rows,
       CASE WHEN expected_rows = actual_rows THEN 'PASS' ELSE 'CHECK' END AS result
FROM row_checks
ORDER BY check_name;

PROMPT ================================================================
PROMPT TASK 10C: Compare each import table with its final table
PROMPT ================================================================

WITH stage_final AS (
    SELECT 'DISTRICTS' AS table_name,
           (SELECT COUNT(*) FROM imp_districts) AS import_rows,
           (SELECT COUNT(*) FROM districts) AS final_rows
    FROM dual
    UNION ALL
    SELECT 'HOUSEHOLDS',
           (SELECT COUNT(*) FROM imp_households),
           (SELECT COUNT(*) FROM households)
    FROM dual
    UNION ALL
    SELECT 'MEMBERS',
           (SELECT COUNT(*) FROM imp_members),
           (SELECT COUNT(*) FROM members)
    FROM dual
    UNION ALL
    SELECT 'PROVIDERS',
           (SELECT COUNT(*) FROM imp_providers),
           (SELECT COUNT(*) FROM providers)
    FROM dual
    UNION ALL
    SELECT 'ENROLLMENTS',
           (SELECT COUNT(*) FROM imp_enrollments),
           (SELECT COUNT(*) FROM enrollments)
    FROM dual
    UNION ALL
    SELECT 'CONTRIBUTIONS',
           (SELECT COUNT(*) FROM imp_contributions),
           (SELECT COUNT(*) FROM contributions)
    FROM dual
    UNION ALL
    SELECT 'CLAIMS',
           (SELECT COUNT(*) FROM imp_claims),
           (SELECT COUNT(*) FROM claims)
    FROM dual
    UNION ALL
    SELECT 'SERVICES',
           (SELECT COUNT(*) FROM imp_services),
           (SELECT COUNT(*) FROM services)
    FROM dual
    UNION ALL
    SELECT 'CLAIM_SERVICES',
           (SELECT COUNT(*) FROM imp_claim_services),
           (SELECT COUNT(*) FROM claim_services)
    FROM dual
    UNION ALL
    SELECT 'MEMBER_LANGUAGES',
           (SELECT COUNT(*) FROM imp_member_languages),
           (SELECT COUNT(*) FROM member_languages)
    FROM dual
    UNION ALL
    SELECT 'MEMBER_ACCESSIBILITY_NEEDS',
           (SELECT COUNT(*) FROM imp_member_accessibility_needs),
           (SELECT COUNT(*) FROM member_accessibility_needs)
    FROM dual
)
SELECT table_name,
       import_rows,
       final_rows,
       final_rows - import_rows AS difference,
       CASE WHEN import_rows = final_rows THEN 'PASS' ELSE 'CHECK' END AS result
FROM stage_final
ORDER BY table_name;

PROMPT ================================================================
PROMPT TASK 10D: Explain raw-to-member count difference
PROMPT Raw stage includes the deliberate duplicate; clean stage
PROMPT removes one exact duplicate. MEMBERS should equal 500 clean rows.
PROMPT ================================================================

SELECT
    (SELECT COUNT(*) FROM stg_mutuelle_raw) AS raw_rows,
    (SELECT COUNT(*) FROM stg_mutuelle_clean) AS cleaned_rows,
    (SELECT COUNT(*) FROM members) AS final_member_rows,
    (SELECT COUNT(*) FROM stg_mutuelle_raw)
      - (SELECT COUNT(*) FROM stg_mutuelle_clean) AS duplicate_rows_removed,
    CASE
        WHEN (SELECT COUNT(*) FROM stg_mutuelle_raw) = 501
         AND (SELECT COUNT(*) FROM stg_mutuelle_clean) = 500
         AND (SELECT COUNT(*) FROM members) = 500
        THEN 'PASS'
        ELSE 'CHECK'
    END AS result
FROM dual;

PROMPT ================================================================
PROMPT TASK 10E: Check every foreign-key relationship for orphans
PROMPT Every result below must be zero.
PROMPT ================================================================

SELECT 'FK_HOUSEHOLDS_DISTRICTS' AS relationship_name, COUNT(*) AS orphan_rows
FROM households h
WHERE NOT EXISTS (SELECT 1 FROM districts d WHERE d.district_id = h.district_id)
UNION ALL
SELECT 'FK_MEMBERS_HOUSEHOLDS', COUNT(*)
FROM members m
WHERE NOT EXISTS (SELECT 1 FROM households h WHERE h.household_id = m.household_id)
UNION ALL
SELECT 'FK_PROVIDERS_DISTRICTS', COUNT(*)
FROM providers p
WHERE p.district_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM districts d WHERE d.district_id = p.district_id)
UNION ALL
SELECT 'FK_ENROLLMENTS_MEMBERS', COUNT(*)
FROM enrollments e
WHERE NOT EXISTS (SELECT 1 FROM members m WHERE m.member_id = e.member_id)
UNION ALL
SELECT 'FK_CONTRIBUTIONS_ENROLLMENTS', COUNT(*)
FROM contributions c
WHERE NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.enrollment_id = c.enrollment_id)
UNION ALL
SELECT 'FK_CLAIMS_ENROLLMENTS', COUNT(*)
FROM claims c
WHERE NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.enrollment_id = c.enrollment_id)
UNION ALL
SELECT 'FK_CLAIMS_PROVIDERS', COUNT(*)
FROM claims c
WHERE NOT EXISTS (SELECT 1 FROM providers p WHERE p.provider_id = c.provider_id)
UNION ALL
SELECT 'FK_CLAIM_SERVICES_CLAIMS', COUNT(*)
FROM claim_services cs
WHERE NOT EXISTS (SELECT 1 FROM claims c WHERE c.claim_id = cs.claim_id)
UNION ALL
SELECT 'FK_CLAIM_SERVICES_SERVICES', COUNT(*)
FROM claim_services cs
WHERE NOT EXISTS (SELECT 1 FROM services s WHERE s.service_id = cs.service_id)
UNION ALL
SELECT 'FK_MEMBER_LANGUAGES_MEMBERS', COUNT(*)
FROM member_languages ml
WHERE NOT EXISTS (SELECT 1 FROM members m WHERE m.member_id = ml.member_id)
UNION ALL
SELECT 'FK_MEMBER_ACCESSIBILITY_MEMBERS', COUNT(*)
FROM member_accessibility_needs ma
WHERE NOT EXISTS (SELECT 1 FROM members m WHERE m.member_id = ma.member_id)
ORDER BY 1;

PROMPT ================================================================
PROMPT TASK 10F: Constraint status summary
PROMPT All project constraints must be ENABLED and VALIDATED.
PROMPT ================================================================

SELECT status,
       validated,
       COUNT(*) AS constraint_count
FROM user_constraints
WHERE table_name IN (
    'DISTRICTS','HOUSEHOLDS','MEMBERS','PROVIDERS','ENROLLMENTS',
    'CONTRIBUTIONS','CLAIMS','SERVICES','CLAIM_SERVICES',
    'MEMBER_LANGUAGES','MEMBER_ACCESSIBILITY_NEEDS'
)
GROUP BY status, validated
ORDER BY status, validated;

PROMPT ================================================================
PROMPT TASK 10G: Detailed constraint status
PROMPT ================================================================

SELECT table_name,
       constraint_name,
       constraint_type,
       status,
       validated
FROM user_constraints
WHERE table_name IN (
    'DISTRICTS','HOUSEHOLDS','MEMBERS','PROVIDERS','ENROLLMENTS',
    'CONTRIBUTIONS','CLAIMS','SERVICES','CLAIM_SERVICES',
    'MEMBER_LANGUAGES','MEMBER_ACCESSIBILITY_NEEDS'
)
ORDER BY table_name, constraint_type, constraint_name;

PROMPT ================================================================
PROMPT TASK 10H: Verify Task 9 load audit
PROMPT ================================================================

SELECT target_table,
       source_file,
       rows_loaded,
       loaded_at,
       lineage_note
FROM task9_load_audit
ORDER BY audit_id;

SELECT COUNT(*) AS task9_audit_entries
FROM task9_load_audit;

PROMPT ================================================================
PROMPT TASK 10I: Multi-table JOIN test - member coverage report
PROMPT ================================================================

SELECT member_id,
       household_id,
       district_name,
       province,
       coverage_period,
       payment_status
FROM vw_member_coverage_report
ORDER BY member_id
FETCH FIRST 15 ROWS ONLY;

PROMPT ================================================================
PROMPT TASK 10J: Multi-table JOIN test - claims, members and providers
PROMPT ================================================================

SELECT c.claim_id,
       m.member_id,
       p.provider_name,
       c.claim_status,
       c.claimed_amount_rwf
FROM claims c
JOIN enrollments e ON e.enrollment_id = c.enrollment_id
JOIN members m ON m.member_id = e.member_id
JOIN providers p ON p.provider_id = c.provider_id
ORDER BY c.claim_id
FETCH FIRST 15 ROWS ONLY;

PROMPT ================================================================
PROMPT TASK 10K: GROUP BY test - members by district and province
PROMPT ================================================================

SELECT d.province,
       d.district_name,
       COUNT(m.member_id) AS total_members,
       ROUND(AVG(m.age_years), 2) AS average_age
FROM districts d
JOIN households h ON h.district_id = d.district_id
JOIN members m ON m.household_id = h.household_id
GROUP BY d.province, d.district_name
ORDER BY d.province, d.district_name;

PROMPT ================================================================
PROMPT TASK 10L: GROUP BY test - claim totals by status
PROMPT ================================================================

SELECT claim_status,
       COUNT(*) AS total_claims,
       SUM(claimed_amount_rwf) AS total_claimed_rwf,
       ROUND(AVG(claimed_amount_rwf), 2) AS average_claimed_rwf
FROM claims
GROUP BY claim_status
ORDER BY claim_status;

PROMPT ================================================================
PROMPT TASK 10M: Subquery test - members above the average age
PROMPT ================================================================

SELECT member_id,
       age_years,
       sex,
       household_id
FROM members
WHERE age_years > (SELECT AVG(age_years) FROM members)
ORDER BY age_years DESC, member_id
FETCH FIRST 15 ROWS ONLY;

PROMPT ================================================================
PROMPT TASK 10N: Correlated subquery test - enrollments with contributions
PROMPT ================================================================

SELECT e.enrollment_id,
       e.member_id,
       e.coverage_period,
       e.payment_status
FROM enrollments e
WHERE EXISTS (
    SELECT 1
    FROM contributions c
    WHERE c.enrollment_id = e.enrollment_id
)
ORDER BY e.enrollment_id
FETCH FIRST 15 ROWS ONLY;

PROMPT ================================================================
PROMPT TASK 10O: Verify all three Phase IV views exist and are valid
PROMPT ================================================================

SELECT object_name AS view_name,
       status
FROM user_objects
WHERE object_type = 'VIEW'
  AND object_name IN (
      'VW_MEMBER_COVERAGE_REPORT',
      'VW_CLAIMS_BY_PROVIDER_STATUS',
      'VW_ACTIVE_MEMBERS_READONLY'
  )
ORDER BY object_name;

PROMPT ================================================================
PROMPT TASK 10P: Query the GROUP BY claims summary view
PROMPT ================================================================

SELECT provider_name,
       claim_status,
       total_claims,
       total_claimed_rwf,
       average_claimed_rwf
FROM vw_claims_by_provider_status
ORDER BY provider_name, claim_status
FETCH FIRST 15 ROWS ONLY;

PROMPT ================================================================
PROMPT TASK 10Q: Query the protected WITH READ ONLY view
PROMPT ================================================================

SELECT member_id,
       household_id,
       member_status
FROM vw_active_members_readonly
ORDER BY member_id
FETCH FIRST 15 ROWS ONLY;

PROMPT ================================================================
PROMPT TASK 10R: Validate all indexes are valid
PROMPT ================================================================

SELECT status,
       tablespace_name,
       COUNT(*) AS index_count
FROM user_indexes
GROUP BY status, tablespace_name
ORDER BY tablespace_name, status;

PROMPT ================================================================
PROMPT TASK 10S: Final validation summary
PROMPT ================================================================

SELECT
    (SELECT COUNT(*) FROM user_constraints
      WHERE table_name IN (
        'DISTRICTS','HOUSEHOLDS','MEMBERS','PROVIDERS','ENROLLMENTS',
        'CONTRIBUTIONS','CLAIMS','SERVICES','CLAIM_SERVICES',
        'MEMBER_LANGUAGES','MEMBER_ACCESSIBILITY_NEEDS'
      )) AS total_constraints,
    (SELECT COUNT(*) FROM user_constraints
      WHERE table_name IN (
        'DISTRICTS','HOUSEHOLDS','MEMBERS','PROVIDERS','ENROLLMENTS',
        'CONTRIBUTIONS','CLAIMS','SERVICES','CLAIM_SERVICES',
        'MEMBER_LANGUAGES','MEMBER_ACCESSIBILITY_NEEDS'
      )
      AND status = 'ENABLED'
      AND validated = 'VALIDATED') AS enabled_validated_constraints,
    (SELECT COUNT(*) FROM user_constraints
      WHERE table_name IN (
        'DISTRICTS','HOUSEHOLDS','MEMBERS','PROVIDERS','ENROLLMENTS',
        'CONTRIBUTIONS','CLAIMS','SERVICES','CLAIM_SERVICES',
        'MEMBER_LANGUAGES','MEMBER_ACCESSIBILITY_NEEDS'
      )
      AND (status <> 'ENABLED' OR validated <> 'VALIDATED')) AS constraint_issues,
    (SELECT COUNT(*) FROM user_objects
      WHERE object_type = 'VIEW'
        AND status = 'VALID'
        AND object_name IN (
          'VW_MEMBER_COVERAGE_REPORT',
          'VW_CLAIMS_BY_PROVIDER_STATUS',
          'VW_ACTIVE_MEMBERS_READONLY'
        )) AS valid_project_views
FROM dual;

PROMPT Phase IV Task 10 validation script complete.
PROMPT Review every PASS/CHECK result and retain screenshots with PDB name visible.
