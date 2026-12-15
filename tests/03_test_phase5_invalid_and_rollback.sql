-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Invalid-input, edge-case and atomic rollback tests.

SET SERVEROUTPUT ON
SET FEEDBACK ON
SET PAGESIZE 100
SET LINESIZE 180

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

SAVEPOINT sp_phase5_invalid_test;

DECLARE
    v_contribution_id contributions.contribution_id%TYPE;
    v_claim_id claims.claim_id%TYPE;
    v_previous_status claims.claim_status%TYPE;
    v_decision claims.claim_status%TYPE := 'Approved';
    v_line pkg_cbhi_rules.t_service_line;
    v_lines pkg_cbhi_rules.t_service_lines;
    v_lines_duplicate pkg_cbhi_rules.t_service_lines;
    v_claims_before PLS_INTEGER;
    v_claims_after PLS_INTEGER;
    v_services_before PLS_INTEGER;
    v_services_after PLS_INTEGER;
BEGIN
    BEGIN
        pr_record_contribution(
            'ENR00001',
            0,
            'Cash',
            DATE '2025-02-01',
            v_contribution_id
        );
        RAISE_APPLICATION_ERROR(-20295, 'Expected zero-amount error was not raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20151 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: zero contribution rejected with -20151.');
            ELSE
                RAISE;
            END IF;
    END;

    BEGIN
        pr_review_claim('CLM00001', v_decision, v_previous_status);
        RAISE_APPLICATION_ERROR(-20296, 'Expected invalid review transition was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20182 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Paid claim cannot be reviewed again.');
            ELSE
                RAISE;
            END IF;
    END;

    BEGIN
        pr_mark_claim_paid('CLM00002', v_previous_status);
        RAISE_APPLICATION_ERROR(-20297, 'Expected invalid payment transition was not rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20191 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Submitted claim cannot be marked Paid.');
            ELSE
                RAISE;
            END IF;
    END;

    v_line.service_id := 'SV01';
    v_line.quantity := 1;
    v_lines(1) := v_line;

    BEGIN
        pr_submit_claim(
            'ENR00002',
            'PRV001',
            DATE '2025-05-01',
            20000,
            v_lines,
            v_claim_id
        );
        RAISE_APPLICATION_ERROR(-20298, 'Pending enrollment should not pass claim-coverage validation.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20164 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: claim submission rejected for Pending enrollment.');
            ELSE
                RAISE;
            END IF;
    END;

    SELECT COUNT(*) INTO v_claims_before FROM claims;
    SELECT COUNT(*) INTO v_services_before FROM claim_services;

    v_lines_duplicate(1) := v_line;
    v_lines_duplicate(2) := v_line;

    BEGIN
        pr_submit_claim(
            'ENR00001',
            'PRV001',
            DATE '2025-02-03',
            30000,
            v_lines_duplicate,
            v_claim_id
        );
        RAISE_APPLICATION_ERROR(-20299, 'Duplicate service line should have caused claim rollback.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20168 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: duplicate service line rejected and internal savepoint used.');
            ELSE
                RAISE;
            END IF;
    END;

    SELECT COUNT(*) INTO v_claims_after FROM claims;
    SELECT COUNT(*) INTO v_services_after FROM claim_services;

    IF v_claims_after <> v_claims_before
       OR v_services_after <> v_services_before THEN
        RAISE_APPLICATION_ERROR(
            -20300,
            'Atomic rollback failed: claim or service-line counts changed.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: failed claim left both CLAIMS and CLAIM_SERVICES unchanged.');
END;
/

ROLLBACK TO sp_phase5_invalid_test;
PROMPT Invalid-input and rollback tests left no persistent test data.
