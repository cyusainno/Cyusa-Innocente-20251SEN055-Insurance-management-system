-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Run while connected as CBHI_P6_READ to prove missing DML privileges block changes.

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

DECLARE
    v_count PLS_INTEGER;
BEGIN
    SELECT COUNT(*)
      INTO v_count
      FROM CYUSA_ADMIN.services;

    DBMS_OUTPUT.PUT_LINE('PASS: read-only account can SELECT from SERVICES.');

    BEGIN
        EXECUTE IMMEDIATE
            'UPDATE CYUSA_ADMIN.services SET service_name = service_name WHERE 1 = 0';

        RAISE_APPLICATION_ERROR(
            -20660,
            'Read-only account unexpectedly had UPDATE privilege.'
        );
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -1031 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: read-only account was denied UPDATE with ORA-01031.');
            ELSE
                RAISE;
            END IF;
    END;
END;
/
