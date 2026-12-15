-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Create separate employee and read-only test accounts without storing passwords in GitHub.

SET ECHO OFF
SET VERIFY OFF
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

ACCEPT p_emp_password CHAR PROMPT 'Enter a strong temporary password for CBHI_P6_EMP: ' HIDE
ACCEPT p_read_password CHAR PROMPT 'Enter a strong temporary password for CBHI_P6_READ: ' HIDE

DECLARE
    v_emp_password  VARCHAR2(128) := '&p_emp_password';
    v_read_password VARCHAR2(128) := '&p_read_password';
    v_count         PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM dba_users
    WHERE username = 'CBHI_P6_EMP';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE USER CBHI_P6_EMP IDENTIFIED BY "' ||
            REPLACE(v_emp_password, '"', '""') ||
            '" DEFAULT TABLESPACE MS_DATA TEMPORARY TABLESPACE MS_TEMP';
        DBMS_OUTPUT.PUT_LINE('Created CBHI_P6_EMP.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('CBHI_P6_EMP already exists; password was not changed.');
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM dba_users
    WHERE username = 'CBHI_P6_READ';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE USER CBHI_P6_READ IDENTIFIED BY "' ||
            REPLACE(v_read_password, '"', '""') ||
            '" DEFAULT TABLESPACE MS_DATA TEMPORARY TABLESPACE MS_TEMP';
        DBMS_OUTPUT.PUT_LINE('Created CBHI_P6_READ.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('CBHI_P6_READ already exists; password was not changed.');
    END IF;

    EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO CBHI_P6_EMP';
    EXECUTE IMMEDIATE 'GRANT CBHI_P6_EMP_ROLE TO CBHI_P6_EMP';

    EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO CBHI_P6_READ';
    EXECUTE IMMEDIATE 'GRANT CBHI_P6_READ_ROLE TO CBHI_P6_READ';
END;
/

UNDEFINE p_emp_password
UNDEFINE p_read_password

SET ECHO ON
PROMPT Test users created or verified. Passwords were prompted locally and are not stored in this repository.
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username IN ('CBHI_P6_EMP', 'CBHI_P6_READ')
ORDER BY username;
