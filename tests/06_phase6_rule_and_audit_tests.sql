-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Verify weekday, weekend, upcoming-month holiday, trigger and audit behaviour.

SET SERVEROUTPUT ON
SET ECHO ON
SET FEEDBACK ON
SET PAGESIZE 100
SET LINESIZE 220
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

SAVEPOINT sp_phase6_rule_test;

BEGIN
    DBMS_SESSION.SET_IDENTIFIER('PHASE6_RULE_TEST');

    -- This is a temporary test-calendar entry for the upcoming month.
    -- It is removed by the rollback below; it is not represented as an official Rwanda holiday.
    INSERT INTO holidays (holiday_date, holiday_name, is_public_holiday)
    VALUES (DATE '2027-01-02', 'PHASE VI TEST HOLIDAY - NOT AN OFFICIAL HOLIDAY', 'Y');

    pkg_phase6_policy.set_test_date(DATE '2027-01-03');

    IF pkg_phase6_policy.fn_is_dml_prohibited_day(DATE '2027-01-03') <> 0 THEN
        RAISE_APPLICATION_ERROR(-20680, 'A non-holiday Sunday should be permitted.');
    END IF;

    IF pkg_phase6_policy.fn_is_dml_prohibited_day(DATE '2026-12-16') <> 1 THEN
        RAISE_APPLICATION_ERROR(-20681, 'A Wednesday should be prohibited.');
    END IF;

    IF pkg_phase6_policy.fn_is_dml_prohibited_day(DATE '2027-01-02') <> 1 THEN
        RAISE_APPLICATION_ERROR(-20682, 'The stored Saturday holiday should be prohibited.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: weekday, weekend and upcoming-month holiday function checks.');

    -- Weekend INSERT should be allowed.
    INSERT INTO services (service_id, service_name)
    VALUES ('ZP01', 'PHASE6 TEST SERVICE');
    DBMS_OUTPUT.PUT_LINE('PASS: INSERT on a non-holiday weekend was allowed.');

    -- The compound trigger should evaluate once for the statement and record affected rows.
    UPDATE claims
       SET claimed_amount_rwf = claimed_amount_rwf
     WHERE claim_id = (SELECT MIN(claim_id) FROM claims);

    IF SQL%ROWCOUNT <> 1 THEN
        RAISE_APPLICATION_ERROR(-20683, 'Compound-trigger test did not update exactly one existing claim.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: compound trigger allowed a weekend claim update.');

    -- Weekday INSERT, UPDATE and DELETE must each be denied.
    pkg_phase6_policy.set_test_date(DATE '2026-12-16');

    BEGIN
        INSERT INTO services (service_id, service_name)
        VALUES ('ZP02', 'PHASE6 WEEKDAY INSERT');
        RAISE_APPLICATION_ERROR(-20684, 'Weekday INSERT was not blocked.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20601 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: weekday INSERT denied with -20601.');
            ELSE
                RAISE;
            END IF;
    END;

    BEGIN
        UPDATE services
           SET service_name = 'PHASE6 WEEKDAY UPDATE'
         WHERE service_id = 'ZP01';
        RAISE_APPLICATION_ERROR(-20685, 'Weekday UPDATE was not blocked.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20601 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: weekday UPDATE denied with -20601.');
            ELSE
                RAISE;
            END IF;
    END;

    BEGIN
        DELETE FROM services
         WHERE service_id = 'ZP01';
        RAISE_APPLICATION_ERROR(-20686, 'Weekday DELETE was not blocked.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20601 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: weekday DELETE denied with -20601.');
            ELSE
                RAISE;
            END IF;
    END;

    -- The compound trigger must also block weekday CLAIMS DML at statement level.
    BEGIN
        UPDATE claims
           SET claimed_amount_rwf = claimed_amount_rwf
         WHERE claim_id = (SELECT MIN(claim_id) FROM claims);
        RAISE_APPLICATION_ERROR(-20687, 'Weekday CLAIMS UPDATE was not blocked.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20601 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: compound trigger denied weekday CLAIMS UPDATE.');
            ELSE
                RAISE;
            END IF;
    END;

    -- The holiday is in the next calendar month and falls on a weekend.
    pkg_phase6_policy.set_test_date(DATE '2027-01-02');

    BEGIN
        INSERT INTO services (service_id, service_name)
        VALUES ('ZP03', 'PHASE6 HOLIDAY INSERT');
        RAISE_APPLICATION_ERROR(-20688, 'Holiday INSERT was not blocked.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20601 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: public-holiday INSERT denied with -20601.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Return to a clear weekend: UPDATE and DELETE are permitted.
    pkg_phase6_policy.set_test_date(DATE '2027-01-03');

    UPDATE services
       SET service_name = 'PHASE6 TEST SERVICE UPDATED'
     WHERE service_id = 'ZP01';

    DELETE FROM services
     WHERE service_id = 'ZP01';

    DBMS_OUTPUT.PUT_LINE('PASS: weekend UPDATE and DELETE were allowed.');

    pkg_phase6_policy.clear_test_date();
END;
/

-- Roll back all business/test data. Autonomous audit rows are intentionally retained.
ROLLBACK TO sp_phase6_rule_test;

BEGIN
    pkg_phase6_policy.clear_test_date();
    DBMS_SESSION.CLEAR_IDENTIFIER;
END;
/

PROMPT Audit records for this test must remain after the rollback.
SELECT audit_id,
       attempted_at,
       effective_date,
       db_user,
       table_name,
       operation,
       result,
       reason,
       affected_rows,
       client_identifier
FROM phase6_audit_log
WHERE client_identifier = 'PHASE6_RULE_TEST'
ORDER BY audit_id;

DECLARE
    v_total  PLS_INTEGER;
    v_denied PLS_INTEGER;
    v_allowed PLS_INTEGER;
    v_claim_rows NUMBER;
BEGIN
    SELECT COUNT(*),
           SUM(CASE WHEN result = 'DENIED' THEN 1 ELSE 0 END),
           SUM(CASE WHEN result = 'ALLOWED' THEN 1 ELSE 0 END)
      INTO v_total, v_denied, v_allowed
      FROM phase6_audit_log
     WHERE client_identifier = 'PHASE6_RULE_TEST';

    SELECT NVL(MAX(affected_rows), -1)
      INTO v_claim_rows
      FROM phase6_audit_log
     WHERE client_identifier = 'PHASE6_RULE_TEST'
       AND table_name = 'CLAIMS'
       AND result = 'ALLOWED';

    IF v_total <> 9 OR v_denied <> 5 OR v_allowed <> 4 THEN
        RAISE_APPLICATION_ERROR(
            -20689,
            'Expected 9 audit events (5 DENIED, 4 ALLOWED); got ' ||
            v_total || ' total, ' || v_denied || ' denied, ' || v_allowed || ' allowed.'
        );
    END IF;

    IF v_claim_rows <> 1 THEN
        RAISE_APPLICATION_ERROR(
            -20689,
            'Compound trigger should record one affected claim row; found ' || v_claim_rows
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'PASS: all 9 policy attempts remain audited after ROLLBACK (5 DENIED, 4 ALLOWED).'
    );
END;
/
