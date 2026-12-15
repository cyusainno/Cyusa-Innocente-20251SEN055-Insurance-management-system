-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VII: Create a dedicated read-only account for the live Streamlit dashboard.

SET ECHO OFF
SET VERIFY OFF
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name  VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user      VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
    v_role_count PLS_INTEGER;
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB' THEN
        RAISE_APPLICATION_ERROR(
            -20701,
            'Connect to B_20251SEN055_CYUSA_MS_DB before running Phase VII setup.'
        );
    END IF;

    IF v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(
            -20702,
            'Run this script as CYUSA_ADMIN. Current user: ' || v_user
        );
    END IF;

    SELECT COUNT(*)
      INTO v_role_count
      FROM dba_roles
     WHERE role = 'CBHI_P6_AUDIT_ROLE';

    IF v_role_count = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20703,
            'CBHI_P6_AUDIT_ROLE is missing. Complete the Phase VI security setup first.'
        );
    END IF;
END;
/

ACCEPT p7_dash_password CHAR PROMPT 'Set a strong local password for CBHI_P7_DASH (do not use quotes or ampersand): ' HIDE

DECLARE
    v_password VARCHAR2(128) := '&&p7_dash_password';
    v_count PLS_INTEGER;
    v_quoted_password VARCHAR2(300);
BEGIN
    v_quoted_password := '"' || REPLACE(v_password, '"', '""') || '"';

    SELECT COUNT(*)
      INTO v_count
      FROM dba_users
     WHERE username = 'CBHI_P7_DASH';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE USER CBHI_P7_DASH IDENTIFIED BY ' || v_quoted_password ||
            ' DEFAULT TABLESPACE MS_DATA TEMPORARY TABLESPACE MS_TEMP';
        DBMS_OUTPUT.PUT_LINE('Created CBHI_P7_DASH.');
    ELSE
        EXECUTE IMMEDIATE
            'ALTER USER CBHI_P7_DASH IDENTIFIED BY ' || v_quoted_password;
        DBMS_OUTPUT.PUT_LINE('Updated the local password for CBHI_P7_DASH.');
    END IF;

    EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO CBHI_P7_DASH';
    EXECUTE IMMEDIATE 'GRANT CBHI_P6_AUDIT_ROLE TO CBHI_P7_DASH';
END;
/

UNDEFINE p7_dash_password

SET ECHO ON
PROMPT Verify the dedicated dashboard account and its role.
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'CBHI_P7_DASH';

SELECT grantee, granted_role, default_role
FROM dba_role_privs
WHERE grantee = 'CBHI_P7_DASH';

SELECT grantee, privilege
FROM dba_sys_privs
WHERE grantee = 'CBHI_P7_DASH'
ORDER BY privilege;

PROMPT The dashboard account receives business/audit SELECT grants through CBHI_P6_AUDIT_ROLE.
PROMPT No direct INSERT, UPDATE, DELETE, DBA or policy-override privileges are granted.
