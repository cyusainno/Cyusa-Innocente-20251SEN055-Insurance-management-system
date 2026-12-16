-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VII: Create a dedicated staff account for the CBHI management portal.

SET ECHO OFF
SET VERIFY OFF
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
    v_role_count PLS_INTEGER;
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB' THEN
        RAISE_APPLICATION_ERROR(-20710,
            'Connect to B_20251SEN055_CYUSA_MS_DB before running this script.');
    END IF;

    IF v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20711,
            'Run this script as CYUSA_ADMIN. Current user: ' || v_user);
    END IF;

    SELECT COUNT(*) INTO v_role_count
    FROM dba_roles
    WHERE role = 'CBHI_P6_EMP_ROLE';

    IF v_role_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20712,
            'CBHI_P6_EMP_ROLE is missing. Complete the Phase VI security setup first.');
    END IF;

    SELECT COUNT(*) INTO v_role_count
    FROM dba_roles
    WHERE role = 'CBHI_P6_AUDIT_ROLE';

    IF v_role_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20713,
            'CBHI_P6_AUDIT_ROLE is missing. Complete the Phase VI security setup first.');
    END IF;
END;
/

ACCEPT p7_app_password CHAR PROMPT 'Set a strong local password for CBHI_P7_APP (12+ characters; no quotes or ampersand): ' HIDE

DECLARE
    v_password VARCHAR2(128) := '&&p7_app_password';
    v_count PLS_INTEGER;
    v_quoted_password VARCHAR2(300);
BEGIN
    IF LENGTH(v_password) < 12 THEN
        RAISE_APPLICATION_ERROR(-20714, 'Use a password with at least 12 characters.');
    END IF;

    v_quoted_password := '"' || REPLACE(v_password, '"', '""') || '"';

    SELECT COUNT(*)
      INTO v_count
      FROM dba_users
     WHERE username = 'CBHI_P7_APP';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE USER CBHI_P7_APP IDENTIFIED BY ' || v_quoted_password ||
            ' DEFAULT TABLESPACE MS_DATA TEMPORARY TABLESPACE MS_TEMP';
        DBMS_OUTPUT.PUT_LINE('Created CBHI_P7_APP.');
    ELSE
        EXECUTE IMMEDIATE
            'ALTER USER CBHI_P7_APP IDENTIFIED BY ' || v_quoted_password;
        DBMS_OUTPUT.PUT_LINE('Updated the local password for CBHI_P7_APP.');
    END IF;

    EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO CBHI_P7_APP';
    EXECUTE IMMEDIATE 'GRANT CBHI_P6_EMP_ROLE TO CBHI_P7_APP';
    EXECUTE IMMEDIATE 'GRANT CBHI_P6_AUDIT_ROLE TO CBHI_P7_APP';

    EXECUTE IMMEDIATE 'GRANT EXECUTE ON pkg_cbhi_rules TO CBHI_P7_APP';
    EXECUTE IMMEDIATE 'GRANT EXECUTE ON pr_record_contribution TO CBHI_P7_APP';
    EXECUTE IMMEDIATE 'GRANT EXECUTE ON pr_submit_claim TO CBHI_P7_APP';
    EXECUTE IMMEDIATE 'GRANT EXECUTE ON pr_review_claim TO CBHI_P7_APP';
    EXECUTE IMMEDIATE 'GRANT EXECUTE ON pr_mark_claim_paid TO CBHI_P7_APP';
END;
/

UNDEFINE p7_app_password

SET ECHO ON
PROMPT Verify the application account.
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'CBHI_P7_APP';

SELECT grantee, granted_role, default_role
FROM dba_role_privs
WHERE grantee = 'CBHI_P7_APP'
ORDER BY granted_role;

SELECT grantee, table_name, privilege
FROM user_tab_privs_made
WHERE grantee = 'CBHI_P7_APP'
ORDER BY table_name, privilege;

PROMPT CBHI_P7_APP has the Phase VI employee/auditor roles and required PL/SQL execute grants.
PROMPT Phase VI triggers continue to enforce weekday and public-holiday restrictions.
PROMPT Do not commit or share the password.
