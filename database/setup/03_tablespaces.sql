-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: entered at runtime using the exact assigned GroupName
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase III - Task 3: Create and configure project tablespaces
--
-- Run as SYSDBA from CDB$ROOT after Tasks 1 and 2.
-- The project short code is "ms" (Mutuelle System).
-- Required: ms_data 100M / next 10M / max 1G;
--           ms_idx 50M / next 10M / max 500M;
--           ms_temp 50M / next 10M / max 500M.
-- Uses Oracle Managed Files; DB_CREATE_FILE_DEST must be configured.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

ACCEPT group_name CHAR PROMPT 'Enter the same assigned GroupName used in Task 1: '
ACCEPT first_name CHAR PROMPT 'Enter the same first name used in Task 1: '

DECLARE
    v_group_name VARCHAR2(20) := LOWER(TRIM('&&group_name'));
    v_first_name VARCHAR2(10) := LOWER(TRIM('&&first_name'));
    v_pdb_name   VARCHAR2(30);
BEGIN
    IF NOT REGEXP_LIKE(v_group_name, '^[a-z][a-z0-9_]*$') THEN
        RAISE_APPLICATION_ERROR(-20001, 'GroupName must start with a letter and contain only lowercase letters, digits and underscores.');
    END IF;
    IF NOT REGEXP_LIKE(v_first_name, '^[a-z][a-z0-9]*$') THEN
        RAISE_APPLICATION_ERROR(-20002, 'FirstName must start with a letter and contain only letters or digits.');
    END IF;
    v_pdb_name := v_group_name || '_20251sen055_' || v_first_name || '_ms_db';
    IF LENGTH(v_pdb_name) > 30 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Generated PDB name exceeds 30 characters: ' || v_pdb_name);
    END IF;
END;
/
COLUMN generated_pdb_name NEW_VALUE pdb_name NOPRINT
COLUMN generated_admin_user NEW_VALUE admin_user NOPRINT
SELECT LOWER('&&group_name' || '_20251sen055_' || '&&first_name' || '_ms_db') AS generated_pdb_name,
       LOWER('&&first_name' || '_admin') AS generated_admin_user
  FROM dual;

ALTER SESSION SET CONTAINER = &&pdb_name;

DECLARE
    v_omf_dest   VARCHAR2(4000);
    v_count      PLS_INTEGER;
    v_admin_user VARCHAR2(30) := DBMS_ASSERT.SIMPLE_SQL_NAME(LOWER('&&first_name' || '_admin'));
BEGIN
    IF SYS_CONTEXT('USERENV', 'CON_NAME') = 'CDB$ROOT' THEN
        RAISE_APPLICATION_ERROR(-20010, 'This script must run inside the target PDB.');
    END IF;

    SELECT value
      INTO v_omf_dest
      FROM v$parameter
     WHERE name = 'db_create_file_dest';

    IF v_omf_dest IS NULL OR TRIM(v_omf_dest) IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20011,
            'DB_CREATE_FILE_DEST is not configured for this PDB. Configure OMF through your DBA or use the approved local datafile paths.'
        );
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM dba_tablespaces
     WHERE tablespace_name = 'MS_DATA';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TABLESPACE ms_data DATAFILE SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G';
        DBMS_OUTPUT.PUT_LINE('Created MS_DATA.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('MS_DATA already exists; it was not recreated.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM dba_tablespaces
     WHERE tablespace_name = 'MS_IDX';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TABLESPACE ms_idx DATAFILE SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M';
        DBMS_OUTPUT.PUT_LINE('Created MS_IDX.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('MS_IDX already exists; it was not recreated.');
    END IF;

    SELECT COUNT(*) INTO v_count
      FROM dba_tablespaces
     WHERE tablespace_name = 'MS_TEMP';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE
            'CREATE TEMPORARY TABLESPACE ms_temp TEMPFILE SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M';
        DBMS_OUTPUT.PUT_LINE('Created MS_TEMP.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('MS_TEMP already exists; it was not recreated.');
    END IF;

    EXECUTE IMMEDIATE
        'ALTER USER ' || v_admin_user ||
        ' DEFAULT TABLESPACE ms_data TEMPORARY TABLESPACE ms_temp';

    EXECUTE IMMEDIATE
        'ALTER USER ' || v_admin_user ||
        ' QUOTA UNLIMITED ON ms_data';

    EXECUTE IMMEDIATE
        'ALTER USER ' || v_admin_user ||
        ' QUOTA UNLIMITED ON ms_idx';

    DBMS_OUTPUT.PUT_LINE('Default and temporary tablespaces configured for ' || v_admin_user || '.');
    DBMS_OUTPUT.PUT_LINE('Unlimited quota granted on MS_DATA and MS_IDX.');
END;
/

PROMPT Verify the user's tablespace defaults:
SELECT username, default_tablespace, temporary_tablespace
  FROM dba_users
 WHERE username = UPPER('&&admin_user');

PROMPT Verify the three project tablespaces:
SELECT tablespace_name, contents, status
  FROM dba_tablespaces
 WHERE tablespace_name IN ('MS_DATA', 'MS_IDX', 'MS_TEMP')
 ORDER BY tablespace_name;

UNDEFINE group_name
UNDEFINE first_name
UNDEFINE pdb_name
UNDEFINE admin_user
