-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: entered at runtime using the exact assigned GroupName
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase III - Task 6: Verification and Phase III Task 5: EM Express
--
-- Run as SYSDBA from CDB$ROOT after Tasks 1, 2 and 3.
-- Student ID 20251SEN055 ends with 55, so the requested 55xx port is 5555.
-- The script configures HTTPS for the PDB, then verifies the PDB,
-- user tablespaces, datafile/tempfile sizes and CDB ARCHIVELOG mode.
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

PROMPT Verify that the PDB exists and is open:
SELECT name, open_mode
  FROM v$pdbs
 WHERE name = UPPER('&&pdb_name');

ALTER SESSION SET CONTAINER = &&pdb_name;

PROMPT Configure the PDB HTTPS port for Enterprise Manager Express:
BEGIN
    DBMS_XDB_CONFIG.SETHTTPSPORT(5555);
    DBMS_OUTPUT.PUT_LINE('HTTPS port configured to 5555.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Could not configure EM Express HTTPS port on this Oracle installation.');
        DBMS_OUTPUT.PUT_LINE('Use SQL Developer DBA panel as permitted by the Phase III instructions.');
        DBMS_OUTPUT.PUT_LINE('Oracle message: ' || SQLERRM);
        RAISE;
END;
/

PROMPT Verify Enterprise Manager Express HTTPS port:
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS https_port
  FROM dual;

PROMPT Verify the PDB admin user's default and temporary tablespaces:
SELECT username,
       account_status,
       default_tablespace,
       temporary_tablespace
  FROM dba_users
 WHERE username = UPPER('&&admin_user');

PROMPT Verify permanent tablespace size, autoextend and maximum size:
SELECT tablespace_name,
       file_name,
       ROUND(bytes / 1024 / 1024, 2) AS allocated_mb,
       autoextensible,
       ROUND(maxbytes / 1024 / 1024, 2) AS max_size_mb,
       ROUND(increment_by *
             (SELECT TO_NUMBER(value)
                FROM v$parameter
               WHERE name = 'db_block_size') / 1024 / 1024, 2) AS next_increment_mb
  FROM dba_data_files
 WHERE tablespace_name IN ('MS_DATA', 'MS_IDX')
 ORDER BY tablespace_name, file_name;

PROMPT Verify temporary tablespace size, autoextend and maximum size:
SELECT tablespace_name,
       file_name,
       ROUND(bytes / 1024 / 1024, 2) AS allocated_mb,
       autoextensible,
       ROUND(maxbytes / 1024 / 1024, 2) AS max_size_mb,
       ROUND(increment_by *
             (SELECT TO_NUMBER(value)
                FROM v$parameter
               WHERE name = 'db_block_size') / 1024 / 1024, 2) AS next_increment_mb
  FROM dba_temp_files
 WHERE tablespace_name = 'MS_TEMP'
 ORDER BY file_name;

PROMPT Verify tablespace definitions:
SELECT tablespace_name, contents, status
  FROM dba_tablespaces
 WHERE tablespace_name IN ('MS_DATA', 'MS_IDX', 'MS_TEMP')
 ORDER BY tablespace_name;

ALTER SESSION SET CONTAINER = CDB$ROOT;

PROMPT Verify the CDB archive log mode:
SELECT name AS database_name, log_mode
  FROM v$database;

PROMPT Verify that the PDB saved state is present:
SELECT con_name, state
  FROM dba_pdb_saved_states
 WHERE con_name = UPPER('&&pdb_name');

PROMPT Expected EM Express URL: https://localhost:5555/em
PROMPT If EM Express is not available in this Oracle version, use the SQL Developer DBA panel and capture the requested evidence.

UNDEFINE group_name
UNDEFINE first_name
UNDEFINE pdb_name
UNDEFINE admin_user
