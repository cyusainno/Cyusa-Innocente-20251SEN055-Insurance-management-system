-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: entered at runtime using the exact assigned GroupName
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase III - Task 1: Create the Oracle Pluggable Database (PDB)
--
-- Run while connected AS SYSDBA to CDB$ROOT.
-- Required name pattern: <GroupName>_20251sen055_<FirstName>_ms_db
-- Name rules: lowercase letters, digits and underscores only;
-- first character must be a letter; total name must not exceed 30
-- characters. "ms" is the shortened project code for Mutuelle System.
-- Oracle Managed Files (DB_CREATE_FILE_DEST) must be configured.
-- No database password is stored in this repository.
-- ================================================================

SET ECHO OFF
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

ACCEPT group_name CHAR PROMPT 'Enter your exact assigned GroupName (e.g. mon, A, group_a): '
ACCEPT first_name CHAR PROMPT 'Enter your first name in letters only: '

DECLARE
    v_group_name VARCHAR2(20) := LOWER(TRIM('&&group_name'));
    v_first_name VARCHAR2(10) := LOWER(TRIM('&&first_name'));
    v_pdb_name   VARCHAR2(30);
    v_admin_user VARCHAR2(30);
    v_omf_dest   VARCHAR2(4000);
    v_exists     PLS_INTEGER;
    v_sql        VARCHAR2(4000);
BEGIN
    IF NOT REGEXP_LIKE(v_group_name, '^[a-z][a-z0-9_]*$') THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'GroupName must start with a letter and contain only lowercase letters, digits and underscores.'
        );
    END IF;

    IF NOT REGEXP_LIKE(v_first_name, '^[a-z][a-z0-9]*$') THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'First name must start with a letter and contain only letters or digits.'
        );
    END IF;

    v_pdb_name   := v_group_name || '_20251sen055_' || v_first_name || '_ms_db';
    v_admin_user := v_first_name || '_admin';

    IF LENGTH(v_pdb_name) > 30 THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'Generated PDB name exceeds Oracle''s 30-character limit: ' ||
            v_pdb_name || ' (' || LENGTH(v_pdb_name) || ' characters). Shorten GroupName or FirstName.'
        );
    END IF;

    IF SYS_CONTEXT('USERENV', 'CON_NAME') <> 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'Connect as SYSDBA to CDB$ROOT before running this script.'
        );
    END IF;

    SELECT value
      INTO v_omf_dest
      FROM v$parameter
     WHERE name = 'db_create_file_dest';

    IF v_omf_dest IS NULL OR TRIM(v_omf_dest) IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'DB_CREATE_FILE_DEST is not configured. Ask the DBA to configure an Oracle Managed Files destination in CDB$ROOT, or adapt the script using approved server-specific file paths.'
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

    v_sql := 'CREATE PLUGGABLE DATABASE ' ||
             DBMS_ASSERT.SIMPLE_SQL_NAME(v_pdb_name) ||
             ' ADMIN USER ' ||
             DBMS_ASSERT.SIMPLE_SQL_NAME(v_admin_user) ||
             ' IDENTIFIED BY ' || DBMS_ASSERT.SIMPLE_SQL_NAME(v_first_name);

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
    DBMS_OUTPUT.PUT_LINE('PDB state saved for automatic opening after CDB restart.');
END;
/

UNDEFINE group_name
UNDEFINE first_name
