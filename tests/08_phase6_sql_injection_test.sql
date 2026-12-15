-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Demonstrate that a SQL-injection string is treated as data, not executable SQL.

SET SERVEROUTPUT ON
SET FEEDBACK ON

SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS connected_pdb
FROM dual;

DECLARE
    v_valid_member NUMBER;
    v_injection    NUMBER;
BEGIN
    v_valid_member := CYUSA_ADMIN.pkg_phase6_security.fn_member_exists_safe('MBR00001');

    IF v_valid_member <> 1 THEN
        RAISE_APPLICATION_ERROR(-20650, 'Known member lookup did not return 1.');
    END IF;

    -- The input is the literal text: ' OR '1'='1
    -- Static SQL compares it with MEMBER_ID; it cannot change the SQL statement.
    v_injection := CYUSA_ADMIN.pkg_phase6_security.fn_member_exists_safe(q'[' OR '1'='1]');

    IF v_injection <> 0 THEN
        RAISE_APPLICATION_ERROR(-20651, 'SQL-injection test input unexpectedly matched a member.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('PASS: valid member lookup returned 1.');
    DBMS_OUTPUT.PUT_LINE('PASS: SQL-injection string was treated as a literal and returned 0.');
END;
/
