-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase V: Normal, boundary and invalid-input tests for all four functions.

SET SERVEROUTPUT ON
SET FEEDBACK ON
SET PAGESIZE 100
SET LINESIZE 180

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

PROMPT Coverage tests: 1 means active coverage; 0 means not active.

SELECT 'Paid enrollment within coverage' AS test_case,
       1 AS expected_value,
       pkg_cbhi_rules.fn_is_coverage_active('ENR00001', DATE '2025-01-15') AS actual_value
FROM dual
UNION ALL
SELECT 'Coverage on final valid date',
       1,
       pkg_cbhi_rules.fn_is_coverage_active('ENR00001', DATE '2025-10-31')
FROM dual
UNION ALL
SELECT 'Date after coverage ended',
       0,
       pkg_cbhi_rules.fn_is_coverage_active('ENR00001', DATE '2025-11-01')
FROM dual
UNION ALL
SELECT 'Pending enrollment',
       0,
       pkg_cbhi_rules.fn_is_coverage_active('ENR00002', DATE '2025-05-01')
FROM dual;

PROMPT Compare function results with independent SQL aggregates.

SELECT
    'Member contribution total' AS test_case,
    (SELECT NVL(SUM(c.amount_rwf), 0)
       FROM contributions c
       JOIN enrollments e ON e.enrollment_id = c.enrollment_id
      WHERE e.member_id = 'MBR00001') AS expected_value,
    fn_member_contribution_total('MBR00001') AS actual_value
FROM dual;

SELECT
    'Member claim count' AS test_case,
    (SELECT COUNT(*)
       FROM claims c
       JOIN enrollments e ON e.enrollment_id = c.enrollment_id
      WHERE e.member_id = 'MBR00003') AS expected_value,
    fn_member_claim_count('MBR00003') AS actual_value
FROM dual;

SELECT
    'Claim service quantity total' AS test_case,
    (SELECT NVL(SUM(quantity), 0)
       FROM claim_services
      WHERE claim_id = 'CLM00005') AS expected_value,
    fn_claim_service_quantity_total('CLM00005') AS actual_value
FROM dual;

SELECT
    'Provider claim total' AS test_case,
    (SELECT NVL(SUM(claimed_amount_rwf), 0)
       FROM claims
      WHERE provider_id = 'PRV011') AS expected_value,
    fn_provider_claim_total('PRV011') AS actual_value
FROM dual;

PROMPT Invalid member and invalid date-range tests should raise the documented errors.

DECLARE
    v_result NUMBER;
BEGIN
    BEGIN
        v_result := fn_member_contribution_total(
            'MBR00001',
            DATE '2025-12-31',
            DATE '2025-01-01'
        );
        RAISE_APPLICATION_ERROR(-20290, 'Expected invalid date-range error was not raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20121 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: reversed date range rejected with -20121.');
            ELSE
                RAISE;
            END IF;
    END;

    BEGIN
        v_result := pkg_cbhi_rules.fn_is_coverage_active(
            'ENR99999',
            DATE '2025-01-01'
        );
        RAISE_APPLICATION_ERROR(-20291, 'Expected missing-enrollment error was not raised.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20113 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: unknown enrollment rejected with -20113.');
            ELSE
                RAISE;
            END IF;
    END;
END;
/
