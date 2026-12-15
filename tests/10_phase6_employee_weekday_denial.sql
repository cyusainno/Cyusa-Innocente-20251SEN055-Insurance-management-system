-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Run as CBHI_P6_EMP on a weekday to test trigger enforcement and independent auditing.

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb,
       TRUNC(SYSDATE) AS database_date
FROM dual;

BEGIN
    DBMS_SESSION.SET_IDENTIFIER('PHASE6_EMPLOYEE_WEEKDAY_TEST');

    BEGIN
        INSERT INTO CYUSA_ADMIN.services (service_id, service_name)
        VALUES ('ZP10', 'PHASE6 EMPLOYEE TEST');
        RAISE_APPLICATION_ERROR(
            -20670,
            'Employee INSERT unexpectedly succeeded on a prohibited date.'
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20601 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: employee INSERT denied by the weekday trigger.');
            ELSE
                RAISE;
            END IF;
    END;

    DBMS_SESSION.CLEAR_IDENTIFIER;
END;
/

SELECT audit_id,
       attempted_at,
       db_user,
       table_name,
       operation,
       result,
       reason
FROM CYUSA_ADMIN.phase6_audit_log
WHERE client_identifier = 'PHASE6_EMPLOYEE_WEEKDAY_TEST'
ORDER BY audit_id;
