-- ================================================================
-- Student: Cyusa Innocente (confirm official name order for final submission)
-- Student ID: 20251SEN055
-- Group: entered interactively at runtime (use your assigned group A, B, C or D)
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase III - Task 1: Create the Oracle Pluggable Database (PDB)
--
-- Run this script while connected AS SYSDBA to CDB$ROOT.
-- Oracle Managed Files (DB_CREATE_FILE_DEST) must be configured in the CDB.
-- The PDB name follows:
--   <group>_20251sen055_<first_name>_ms_db
-- The group code and first name are prompted; no password is stored here.
-- This is a lab-only setup. Do not reuse the lab password convention in production.
-- ================================================================

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

ACCEPT group_code CHAR PROMPT 'Enter your assigned group letter (A, B, C or D): '
ACCEPT first_name CHAR PROMPT 'Enter your first name in letters only (maximum 10 characters): '

DECLARE
    v_group_code   VARCHAR2(1)  := LOWER(TRIM('&&group_code'));
    v_first_name   VARCHAR2(10) := LOWER(TRIM('&&first_name'));
    v_student_id   CONSTANT VARCHAR2(11) := '20251sen055';
    v_project_code CONSTANT VARCHAR2(2)  := 'ms';
    v_pdb_name     VARCHAR2(30);
    v_admin_user   VARCHAR2(30);
    v_omf_dest     VARCHAR2(4000);
    v_exists       PLS_INTEGER;
    v_sql          VARCHAR2(4000);
BEGIN
    -- Validate the assigned group code from the course's A-D groups.
    IF v_group_code NOT IN ('a', 'b', 'c', 'd') THEN
        RAISE_APPLICATION_ERROR(-20001, 'Group must be A, B, C or D.');
    END IF;

    -- A valid first name is required because it forms the admin username.
    IF NOT REGEXP_LIKE(v_first_name, '^[a-z][a-z0-9]{0,9}$') THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'First name must start with a letter and contain 1-10 letters or digits.'
        );
    END IF;

    v_pdb_name   := v_group_code || '_' || v_student_id || '_' ||
                    v_first_name || '_' || v_project_code || '_db';
    v_admin_user := v_first_name || '_admin';

    IF LENGTH(v_pdb_name) > 30 THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'Generated PDB name exceeds Oracle''s 30-character limit: ' || v_pdb_name
        );
    END IF;

    -- Creating the PDB requires CDB root and SYSDBA-level privileges.
    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'Connect as SYSDBA to CDB$ROOT before running this script.'
        );
    END IF;

    -- Use Oracle Managed Files so this script does not hard-code server paths.
    SELECT value
      INTO v_omf_dest
      FROM v$parameter
     WHERE name = 'db_create_file_dest';

    IF v_omf_dest IS NULL OR TRIM(v_omf_dest) IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'DB_CREATE_FILE_DEST is not configured. Ask the DBA to configure an Oracle Managed Files destination in CDB$ROOT, or adapt the script with the server-specific FILE_NAME_CONVERT paths.'
        );
    END IF;

    SELECT COUNT(*)
      INTO v_exists
      FROM v$pdbs
     WHERE name = UPPER(v_pdb_name);

    IF v_exists > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'PDB already exists: ' || UPPER(v_pdb_name) ||
            '. This script will not overwrite or recreate it.'
        );
    END IF;

    -- The lab brief specifies the first name as the lab-only password.
    -- The value is supplied at runtime through SQL*Plus substitution and is
    -- not written as a literal password in this repository.
    v_sql := 'CREATE PLUGGABLE DATABASE ' ||
             DBMS_ASSERT.SIMPLE_SQL_NAME(v_pdb_name) ||
             ' ADMIN USER ' ||
             DBMS_ASSERT.SIMPLE_SQL_NAME(v_admin_user) ||
             ' IDENTIFIED BY "' || v_first_name || '"';

    EXECUTE IMMEDIATE v_sql;

    EXECUTE IMMEDIATE
        'ALTER PLUGGABLE DATABASE ' ||
        DBMS_ASSERT.SIMPLE_SQL_NAME(v_pdb_name) ||
        ' OPEN READ WRITE';

    EXECUTE IMMEDIATE
        'ALTER PLUGGABLE DATABASE ' ||
        DBMS_ASSERT.SIMPLE_SQL_NAME(v_pdb_name) ||
        ' SAVE STATE';

    DBMS_OUTPUT.PUT_LINE('PDB created and opened successfully.');
    DBMS_OUTPUT.PUT_LINE('PDB name: ' || UPPER(v_pdb_name));
    DBMS_OUTPUT.PUT_LINE('Admin username: ' || v_admin_user);
    DBMS_OUTPUT.PUT_LINE('PDB open mode: READ WRITE');
    DBMS_OUTPUT.PUT_LINE('PDB state: saved for automatic opening after CDB restart.');
    DBMS_OUTPUT.PUT_LINE('Next: complete Phase III Task 2 by granting DBA inside this PDB.');
END;
/

UNDEFINE group_code
UNDEFINE first_name
