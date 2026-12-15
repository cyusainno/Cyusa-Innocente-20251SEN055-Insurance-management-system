-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Create least-privilege roles and grant object access by job function.

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
    v_count    PLS_INTEGER;

    PROCEDURE create_role_if_missing(p_role_name IN VARCHAR2) IS
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM dba_roles
         WHERE role = UPPER(p_role_name);

        IF v_count = 0 THEN
            EXECUTE IMMEDIATE 'CREATE ROLE ' || DBMS_ASSERT.SIMPLE_SQL_NAME(p_role_name);
            DBMS_OUTPUT.PUT_LINE('Created role ' || p_role_name);
        ELSE
            DBMS_OUTPUT.PUT_LINE('Role already exists: ' || p_role_name);
        END IF;
    END create_role_if_missing;
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB'
       OR v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(
            -20620,
            'Run the Phase VI security setup as CYUSA_ADMIN in the assigned PDB.'
        );
    END IF;

    create_role_if_missing('CBHI_P6_EMP_ROLE');
    create_role_if_missing('CBHI_P6_AUDIT_ROLE');
    create_role_if_missing('CBHI_P6_HOLIDAY_ROLE');
    create_role_if_missing('CBHI_P6_READ_ROLE');
END;
/

PROMPT Employee role: read and change operational data; triggers enforce the calendar rule.
GRANT SELECT, INSERT, UPDATE, DELETE ON districts TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON households TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON members TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON providers TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON enrollments TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON contributions TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON claims TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON services TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON claim_services TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON member_languages TO cbhi_p6_emp_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON member_accessibility_needs TO cbhi_p6_emp_role;
GRANT SELECT ON holidays TO cbhi_p6_emp_role;
GRANT EXECUTE ON pkg_phase6_security TO cbhi_p6_emp_role;

PROMPT Auditor role: read-only access to business data, calendar and audit history.
GRANT SELECT ON districts TO cbhi_p6_audit_role;
GRANT SELECT ON households TO cbhi_p6_audit_role;
GRANT SELECT ON members TO cbhi_p6_audit_role;
GRANT SELECT ON providers TO cbhi_p6_audit_role;
GRANT SELECT ON enrollments TO cbhi_p6_audit_role;
GRANT SELECT ON contributions TO cbhi_p6_audit_role;
GRANT SELECT ON claims TO cbhi_p6_audit_role;
GRANT SELECT ON services TO cbhi_p6_audit_role;
GRANT SELECT ON claim_services TO cbhi_p6_audit_role;
GRANT SELECT ON member_languages TO cbhi_p6_audit_role;
GRANT SELECT ON member_accessibility_needs TO cbhi_p6_audit_role;
GRANT SELECT ON holidays TO cbhi_p6_audit_role;
GRANT SELECT ON phase6_audit_log TO cbhi_p6_audit_role;

PROMPT Holiday administrator role: only this role receives DML on HOLIDAYS.
GRANT SELECT, INSERT, UPDATE, DELETE ON holidays TO cbhi_p6_holiday_role;
GRANT SELECT ON phase6_audit_log TO cbhi_p6_holiday_role;

PROMPT Read-only role: query access only; no operational DML or audit-log access.
GRANT SELECT ON districts TO cbhi_p6_read_role;
GRANT SELECT ON households TO cbhi_p6_read_role;
GRANT SELECT ON members TO cbhi_p6_read_role;
GRANT SELECT ON providers TO cbhi_p6_read_role;
GRANT SELECT ON enrollments TO cbhi_p6_read_role;
GRANT SELECT ON contributions TO cbhi_p6_read_role;
GRANT SELECT ON claims TO cbhi_p6_read_role;
GRANT SELECT ON services TO cbhi_p6_read_role;
GRANT SELECT ON claim_services TO cbhi_p6_read_role;
GRANT SELECT ON member_languages TO cbhi_p6_read_role;
GRANT SELECT ON member_accessibility_needs TO cbhi_p6_read_role;
GRANT SELECT ON holidays TO cbhi_p6_read_role;

PROMPT No employee/read-only role receives direct privileges on PHASE6_AUDIT_LOG or the policy override package.
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee IN (
    'CBHI_P6_EMP_ROLE',
    'CBHI_P6_AUDIT_ROLE',
    'CBHI_P6_HOLIDAY_ROLE',
    'CBHI_P6_READ_ROLE'
)
ORDER BY grantee, granted_role;

SELECT grantee, table_name, privilege
FROM user_tab_privs_made
WHERE grantee LIKE 'CBHI_P6_%'
ORDER BY grantee, table_name, privilege;
