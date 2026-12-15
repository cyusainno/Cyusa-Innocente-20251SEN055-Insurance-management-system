-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Enforce weekdays and public-holiday restrictions consistently.

SET ECHO ON
SET FEEDBACK ON

CREATE OR REPLACE PACKAGE BODY pkg_phase6_policy AS

    FUNCTION fn_effective_dml_date
        RETURN DATE
    IS
        v_test_date VARCHAR2(8);
    BEGIN
        v_test_date := SYS_CONTEXT('CBHI_PHASE6_CTX', 'TEST_DATE');

        IF v_test_date IS NOT NULL THEN
            RETURN TO_DATE(v_test_date, 'YYYYMMDD');
        END IF;

        RETURN TRUNC(SYSDATE);
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20610,
                'Unable to determine the effective DML date: ' || SQLERRM
            );
    END fn_effective_dml_date;


    FUNCTION fn_dml_restriction_reason (
        p_check_date IN DATE DEFAULT NULL
    ) RETURN VARCHAR2
    IS
        v_check_date   DATE := TRUNC(NVL(p_check_date, fn_effective_dml_date()));
        v_holiday_name holidays.holiday_name%TYPE;
    BEGIN
        SELECT MIN(holiday_name)
          INTO v_holiday_name
          FROM holidays
         WHERE holiday_date = v_check_date
           AND is_public_holiday = 'Y';

        IF v_holiday_name IS NOT NULL THEN
            RETURN 'PUBLIC HOLIDAY: ' || v_holiday_name;
        END IF;

        -- ISO week starts on Monday: offsets 0 through 4 are weekdays.
        IF v_check_date - TRUNC(v_check_date, 'IW') BETWEEN 0 AND 4 THEN
            RETURN 'WEEKDAY (Monday to Friday)';
        END IF;

        RETURN NULL;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20611,
                'Unable to evaluate the weekday/holiday rule: ' || SQLERRM
            );
    END fn_dml_restriction_reason;


    FUNCTION fn_is_dml_prohibited_day (
        p_check_date IN DATE DEFAULT NULL
    ) RETURN NUMBER
    IS
    BEGIN
        IF fn_dml_restriction_reason(p_check_date) IS NOT NULL THEN
            RETURN 1;
        END IF;
        RETURN 0;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20612,
                'Unable to determine whether DML is prohibited: ' || SQLERRM
            );
    END fn_is_dml_prohibited_day;


    PROCEDURE set_test_date (
        p_test_date IN DATE
    )
    IS
    BEGIN
        IF p_test_date IS NULL THEN
            RAISE_APPLICATION_ERROR(-20613, 'A test date is required.');
        END IF;

        -- The trusted package owns this session-only override.
        -- Do not grant package execution to employee roles.
        DBMS_SESSION.SET_CONTEXT(
            'CBHI_PHASE6_CTX',
            'TEST_DATE',
            TO_CHAR(TRUNC(p_test_date), 'YYYYMMDD')
        );
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20614,
                'Unable to set the Phase VI test date: ' || SQLERRM
            );
    END set_test_date;


    PROCEDURE clear_test_date
    IS
    BEGIN
        DBMS_SESSION.SET_CONTEXT(
            'CBHI_PHASE6_CTX',
            'TEST_DATE',
            NULL
        );
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20615,
                'Unable to clear the Phase VI test date: ' || SQLERRM
            );
    END clear_test_date;


    PROCEDURE assert_dml_allowed (
        p_table_name IN  VARCHAR2,
        p_operation  IN  VARCHAR2,
        p_audit_id   OUT phase6_audit_log.audit_id%TYPE
    )
    IS
        v_action_date DATE;
        v_reason      VARCHAR2(1000);
    BEGIN
        IF p_table_name IS NULL
           OR UPPER(p_operation) NOT IN ('INSERT', 'UPDATE', 'DELETE') THEN
            RAISE_APPLICATION_ERROR(-20616, 'Invalid table or DML operation supplied to the policy guard.');
        END IF;

        v_action_date := fn_effective_dml_date();
        v_reason := fn_dml_restriction_reason(v_action_date);

        IF v_reason IS NOT NULL THEN
            pkg_phase6_audit.log_attempt(
                p_effective_date => v_action_date,
                p_table_name     => p_table_name,
                p_operation      => p_operation,
                p_result         => 'DENIED',
                p_reason         => v_reason,
                p_audit_id       => p_audit_id
            );

            RAISE_APPLICATION_ERROR(
                -20601,
                'DML DENIED on ' || UPPER(p_table_name) ||
                ' (' || UPPER(p_operation) || ') for ' ||
                TO_CHAR(v_action_date, 'DD-MON-YYYY') || ': ' || v_reason ||
                '. CBHI data changes are permitted only on weekends that are not public holidays.'
            );
        END IF;

        pkg_phase6_audit.log_attempt(
            p_effective_date => v_action_date,
            p_table_name     => p_table_name,
            p_operation      => p_operation,
            p_result         => 'ALLOWED',
            p_reason         => 'Date policy permits this DML attempt.',
            p_audit_id       => p_audit_id
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20699 AND -20600 THEN
                RAISE;
            END IF;

            RAISE_APPLICATION_ERROR(
                -20617,
                'Phase VI could not safely evaluate or audit this DML attempt: ' || SQLERRM
            );
    END assert_dml_allowed;

END pkg_phase6_policy;
/
SHOW ERRORS PACKAGE BODY pkg_phase6_policy;
