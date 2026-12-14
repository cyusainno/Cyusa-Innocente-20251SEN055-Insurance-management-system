-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 9: Insert normalized import staging data into final tables
--
-- Run ONCE as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB.
-- First create IMP_* tables, then load all 11 normalized CSVs using
-- database/dml/07_*.ctl files, then execute this script.
-- Final tables are populated parent first, child second.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 220
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

PROMPT ================================================================
PROMPT TASK 9A: Preflight checks
PROMPT ================================================================

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
    v_total    NUMBER;
    v_bad      NUMBER;

    PROCEDURE check_count(p_table VARCHAR2, p_expected NUMBER) IS
        v_count NUMBER;
    BEGIN
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_table)
            INTO v_count;
        IF v_count <> p_expected THEN
            RAISE_APPLICATION_ERROR(-20110,
                p_table || ' expected ' || p_expected || ' rows but has ' || v_count ||
                '. Check SQL*Loader log before proceeding.');
        END IF;
    END;
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB' THEN
        RAISE_APPLICATION_ERROR(-20111,
            'Connect to B_20251SEN055_CYUSA_MS_DB before Task 9 loading.');
    END IF;

    IF v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20112,
            'Run Task 9 as CYUSA_ADMIN.');
    END IF;

    check_count('IMP_DISTRICTS', 12);
    check_count('IMP_HOUSEHOLDS', 250);
    check_count('IMP_MEMBERS', 500);
    check_count('IMP_PROVIDERS', 15);
    check_count('IMP_ENROLLMENTS', 500);
    check_count('IMP_CONTRIBUTIONS', 800);
    check_count('IMP_CLAIMS', 320);
    check_count('IMP_SERVICES', 6);
    check_count('IMP_CLAIM_SERVICES', 478);
    check_count('IMP_MEMBER_LANGUAGES', 732);
    check_count('IMP_MEMBER_ACCESSIBILITY_NEEDS', 378);

    SELECT
        (SELECT COUNT(*) FROM districts) +
        (SELECT COUNT(*) FROM households) +
        (SELECT COUNT(*) FROM members) +
        (SELECT COUNT(*) FROM providers) +
        (SELECT COUNT(*) FROM enrollments) +
        (SELECT COUNT(*) FROM contributions) +
        (SELECT COUNT(*) FROM claims) +
        (SELECT COUNT(*) FROM services) +
        (SELECT COUNT(*) FROM claim_services) +
        (SELECT COUNT(*) FROM member_languages) +
        (SELECT COUNT(*) FROM member_accessibility_needs)
    INTO v_total
    FROM dual;

    IF v_total <> 0 THEN
        RAISE_APPLICATION_ERROR(-20113,
            'One or more final tables already contain rows. Do not rerun Task 9.');
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_districts
    WHERE TRIM(district_id) IS NULL
       OR TRIM(district_name) IS NULL
       OR TRIM(province) NOT IN ('Eastern','Southern','Kigali','Western','Northern');
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20114, 'Invalid district rows in import staging: ' || v_bad);
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_households h
    WHERE NOT EXISTS (SELECT 1 FROM imp_districts d WHERE d.district_id = TRIM(h.district_id))
       OR TRIM(h.residence_type) NOT IN ('Urban','Rural')
       OR VALIDATE_CONVERSION(TRIM(h.household_size) AS NUMBER) = 0;
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20115, 'Invalid household rows in import staging: ' || v_bad);
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_members m
    WHERE NOT EXISTS (SELECT 1 FROM imp_households h WHERE h.household_id = TRIM(m.household_id))
       OR TRIM(m.sex) NOT IN ('Female','Male')
       OR TRIM(m.relationship_to_head) NOT IN ('Head','Child','Other','Spouse')
       OR TRIM(m.member_status) NOT IN ('Active','Inactive')
       OR VALIDATE_CONVERSION(TRIM(m.age_years) AS NUMBER) = 0;
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20116, 'Invalid member rows in import staging: ' || v_bad);
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_providers p
    WHERE p.district_id IS NOT NULL
      AND TRIM(p.district_id) IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM imp_districts d WHERE d.district_id = TRIM(p.district_id));
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20117, 'Provider rows contain missing district parents: ' || v_bad);
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_enrollments e
    WHERE NOT EXISTS (SELECT 1 FROM imp_members m WHERE m.member_id = TRIM(e.member_id))
       OR TRIM(e.coverage_period) NOT IN ('CBHI-2024','CBHI-2025')
       OR TRIM(e.payment_status) NOT IN ('Paid','Pending','Waived')
       OR (TRIM(e.start_date) IS NOT NULL AND VALIDATE_CONVERSION(TRIM(e.start_date) AS DATE, 'YYYY-MM-DD') = 0)
       OR VALIDATE_CONVERSION(TRIM(e.end_date) AS DATE, 'YYYY-MM-DD') = 0
       OR (TRIM(e.start_date) IS NOT NULL AND TO_DATE(TRIM(e.end_date),'YYYY-MM-DD') < TO_DATE(TRIM(e.start_date),'YYYY-MM-DD'));
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20118, 'Invalid enrollment rows in import staging: ' || v_bad);
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_contributions c
    WHERE NOT EXISTS (SELECT 1 FROM imp_enrollments e WHERE e.enrollment_id = TRIM(c.enrollment_id))
       OR VALIDATE_CONVERSION(TRIM(c.payment_date) AS DATE, 'YYYY-MM-DD') = 0
       OR VALIDATE_CONVERSION(TRIM(c.amount_rwf) AS NUMBER) = 0
       OR TO_NUMBER(TRIM(c.amount_rwf)) <= 0
       OR TRIM(c.payment_method) NOT IN ('Bank','Cash','Mobile Money');
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20119, 'Invalid contribution rows in import staging: ' || v_bad);
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_claims c
    WHERE NOT EXISTS (SELECT 1 FROM imp_enrollments e WHERE e.enrollment_id = TRIM(c.enrollment_id))
       OR NOT EXISTS (SELECT 1 FROM imp_providers p WHERE p.provider_id = TRIM(c.provider_id))
       OR VALIDATE_CONVERSION(TRIM(c.claim_date) AS DATE, 'YYYY-MM-DD') = 0
       OR VALIDATE_CONVERSION(TRIM(c.claimed_amount_rwf) AS NUMBER) = 0
       OR TO_NUMBER(TRIM(c.claimed_amount_rwf)) <= 0
       OR TRIM(c.claim_status) NOT IN ('Approved','Paid','Rejected','Submitted');
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20120, 'Invalid claim rows in import staging: ' || v_bad);
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_claim_services cs
    WHERE NOT EXISTS (SELECT 1 FROM imp_claims c WHERE c.claim_id = TRIM(cs.claim_id))
       OR NOT EXISTS (SELECT 1 FROM imp_services s WHERE s.service_id = TRIM(cs.service_id))
       OR VALIDATE_CONVERSION(TRIM(cs.quantity) AS NUMBER) = 0
       OR TO_NUMBER(TRIM(cs.quantity)) <= 0;
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20121, 'Invalid claim-service rows in import staging: ' || v_bad);
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_member_languages ml
    WHERE NOT EXISTS (SELECT 1 FROM imp_members m WHERE m.member_id = TRIM(ml.member_id))
       OR TRIM(ml.language) NOT IN ('English','French','Kinyarwanda','Swahili');
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20122, 'Invalid member-language rows in import staging: ' || v_bad);
    END IF;

    SELECT COUNT(*) INTO v_bad
    FROM imp_member_accessibility_needs ma
    WHERE NOT EXISTS (SELECT 1 FROM imp_members m WHERE m.member_id = TRIM(ma.member_id))
       OR TRIM(ma.accessibility_need) NOT IN ('Large Print','Sign Language','Wheelchair Access');
    IF v_bad > 0 THEN
        RAISE_APPLICATION_ERROR(-20123, 'Invalid member-accessibility rows in import staging: ' || v_bad);
    END IF;

    DBMS_OUTPUT.PUT_LINE('Task 9 preflight passed: all 11 import counts, values and parent references verified.');
END;
/

PROMPT ================================================================
PROMPT TASK 9B: Load parent/reference tables first
PROMPT ================================================================

INSERT INTO districts (district_id, district_name, province)
SELECT TRIM(district_id), TRIM(district_name), TRIM(province)
FROM imp_districts;

INSERT INTO households (household_id, district_id, residence_type, household_size)
SELECT TRIM(household_id), TRIM(district_id), TRIM(residence_type),
       TO_NUMBER(TRIM(household_size))
FROM imp_households;

INSERT INTO members (
    member_id, household_id, sex, age_years, relationship_to_head, member_status
)
SELECT TRIM(member_id), TRIM(household_id), TRIM(sex), TO_NUMBER(TRIM(age_years)),
       TRIM(relationship_to_head), TRIM(member_status)
FROM imp_members;

INSERT INTO providers (provider_id, provider_name, district_id, provider_type)
SELECT TRIM(provider_id), TRIM(provider_name),
       NULLIF(TRIM(district_id), ''), TRIM(provider_type)
FROM imp_providers;

INSERT INTO services (service_id, service_name)
SELECT TRIM(service_id), TRIM(service_name)
FROM imp_services;

PROMPT ================================================================
PROMPT TASK 9C: Load enrollment and event tables
PROMPT ================================================================

INSERT INTO enrollments (
    enrollment_id, member_id, coverage_period, start_date, end_date, payment_status
)
SELECT TRIM(enrollment_id), TRIM(member_id), TRIM(coverage_period),
       TO_DATE(NULLIF(TRIM(start_date), ''), 'YYYY-MM-DD'),
       TO_DATE(TRIM(end_date), 'YYYY-MM-DD'),
       TRIM(payment_status)
FROM imp_enrollments;

INSERT INTO contributions (
    contribution_id, enrollment_id, payment_date, amount_rwf, payment_method
)
SELECT TRIM(contribution_id), TRIM(enrollment_id),
       TO_DATE(TRIM(payment_date), 'YYYY-MM-DD'),
       TO_NUMBER(TRIM(amount_rwf)), TRIM(payment_method)
FROM imp_contributions;

INSERT INTO claims (
    claim_id, enrollment_id, provider_id, claim_date, claim_status, claimed_amount_rwf
)
SELECT TRIM(claim_id), TRIM(enrollment_id), TRIM(provider_id),
       TO_DATE(TRIM(claim_date), 'YYYY-MM-DD'),
       TRIM(claim_status), TO_NUMBER(TRIM(claimed_amount_rwf))
FROM imp_claims;

PROMPT ================================================================
PROMPT TASK 9D: Load junction and repeating-value tables last
PROMPT ================================================================

INSERT INTO claim_services (claim_id, service_id, quantity)
SELECT TRIM(claim_id), TRIM(service_id), TO_NUMBER(TRIM(quantity))
FROM imp_claim_services;

INSERT INTO member_languages (member_id, language)
SELECT TRIM(member_id), TRIM(language)
FROM imp_member_languages;

INSERT INTO member_accessibility_needs (member_id, accessibility_need)
SELECT TRIM(member_id), TRIM(accessibility_need)
FROM imp_member_accessibility_needs;

PROMPT ================================================================
PROMPT TASK 9E: Record row counts and data lineage
PROMPT ================================================================

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'DISTRICTS', 'data/normalized/districts.csv', COUNT(*),
       'Prepared normalized reference file; canonical district IDs, names and provinces.'
FROM districts;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'HOUSEHOLDS', 'data/normalized/households.csv', COUNT(*),
       'Prepared normalized household file; references district IDs.'
FROM households;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'MEMBERS', 'data/normalized/members.csv', COUNT(*),
       'Prepared normalized member file; member_status is supplemental and not a raw CSV column.'
FROM members;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'PROVIDERS', 'data/normalized/providers.csv', COUNT(*),
       'Prepared normalized provider file; provider_type is supplemental and not a raw CSV column.'
FROM providers;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'ENROLLMENTS', 'data/normalized/enrollments.csv', COUNT(*),
       'Prepared normalized enrollment file; keys preserved from the Phase II normalized dataset.'
FROM enrollments;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'CONTRIBUTIONS', 'data/normalized/contributions.csv', COUNT(*),
       'Prepared normalized contribution-event file; contribution IDs and payment events are supplemental to the 25-column raw file.'
FROM contributions;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'CLAIMS', 'data/normalized/claims.csv', COUNT(*),
       'Prepared normalized claims file; claim/provider IDs are supplied by the prepared normalized teaching dataset.'
FROM claims;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'SERVICES', 'data/normalized/services.csv', COUNT(*),
       'Prepared normalized service reference file; service catalogue is supplemental to the raw semicolon-separated service field.'
FROM services;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'CLAIM_SERVICES', 'data/normalized/claim_services.csv', COUNT(*),
       'Prepared normalized junction file; quantity is supplemental and not a raw CSV field.'
FROM claim_services;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'MEMBER_LANGUAGES', 'data/normalized/member_languages.csv', COUNT(*),
       'Prepared normalized junction file split from semicolon-separated language values.'
FROM member_languages;

INSERT INTO task9_load_audit (target_table, source_file, rows_loaded, lineage_note)
SELECT 'MEMBER_ACCESSIBILITY_NEEDS', 'data/normalized/member_accessibility_needs.csv', COUNT(*),
       'Prepared normalized junction file split from source accessibility values.'
FROM member_accessibility_needs;

COMMIT;

PROMPT ================================================================
PROMPT TASK 9F: Verify final row counts
PROMPT ================================================================

SELECT 'DISTRICTS' AS table_name, COUNT(*) AS total_rows FROM districts
UNION ALL SELECT 'HOUSEHOLDS', COUNT(*) FROM households
UNION ALL SELECT 'MEMBERS', COUNT(*) FROM members
UNION ALL SELECT 'PROVIDERS', COUNT(*) FROM providers
UNION ALL SELECT 'ENROLLMENTS', COUNT(*) FROM enrollments
UNION ALL SELECT 'CONTRIBUTIONS', COUNT(*) FROM contributions
UNION ALL SELECT 'CLAIMS', COUNT(*) FROM claims
UNION ALL SELECT 'SERVICES', COUNT(*) FROM services
UNION ALL SELECT 'CLAIM_SERVICES', COUNT(*) FROM claim_services
UNION ALL SELECT 'MEMBER_LANGUAGES', COUNT(*) FROM member_languages
UNION ALL SELECT 'MEMBER_ACCESSIBILITY_NEEDS', COUNT(*) FROM member_accessibility_needs
ORDER BY 1;

PROMPT Task 9 normalized table loading complete.
PROMPT Review TASK9_LOAD_AUDIT for row counts and lineage.
