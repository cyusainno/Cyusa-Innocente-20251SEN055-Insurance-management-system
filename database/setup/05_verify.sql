-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase III - Task 5: Configure EM Express HTTPS port
-- Phase III - Task 6: Verify PDB, user, tablespaces and ARCHIVELOG
--
-- Run as SYS AS SYSDBA from CDB$ROOT after Tasks 1-4.
-- PDB: B_20251SEN055_CYUSA_MS_DB
-- Admin user: CYUSA_ADMIN
-- HTTPS port: 5555 (last two student-ID digits are 55).
-- Oracle Database 21c marks EM Express as deprecated, but retains it
-- for backward compatibility. If unavailable, use SQL Developer's
-- DBA panel as expressly permitted by the Phase III assignment.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET SERVEROUTPUT ON
SET VERIFY OFF
SET LINESIZE 220
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

PROMPT ================================================================
PROMPT IDENTITY AND CONNECTION
PROMPT ================================================================
SHOW USER
SHOW CON_NAME

PROMPT Task 6: Verify PDB exists and is open.
SELECT name, open_mode
  FROM v$pdbs
 WHERE name = 'B_20251SEN055_CYUSA_MS_DB';

PROMPT Task 5: Switch into the project PDB and configure HTTPS port 5555.
ALTER SESSION SET CONTAINER = B_20251SEN055_CYUSA_MS_DB;

BEGIN
    DBMS_XDB_CONFIG.SETHTTPSPORT(5555);
    DBMS_OUTPUT.PUT_LINE('HTTPS port 5555 configured for this PDB.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('EM Express HTTPS port could not be configured on this installation.');
        DBMS_OUTPUT.PUT_LINE('Use the SQL Developer DBA panel as allowed by the assignment.');
        DBMS_OUTPUT.PUT_LINE('Oracle error: ' || SQLERRM);
END;
/

PROMPT Verify the configured HTTPS port (5555 is expected if EM Express is available).
DECLARE
    v_port NUMBER;
BEGIN
    v_port := DBMS_XDB_CONFIG.GETHTTPSPORT();
    DBMS_OUTPUT.PUT_LINE('Current PDB HTTPS port: ' || NVL(TO_CHAR(v_port), '0'));
    IF v_port = 5555 THEN
        DBMS_OUTPUT.PUT_LINE('EM Express URL: https://localhost:5555/em');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Port is not 5555. Use SQL Developer DBA panel if EM Express is unavailable.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('HTTPS port lookup failed: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('Use SQL Developer DBA panel as allowed by the assignment.');
END;
/

PROMPT ================================================================
PROMPT TASK 6: VERIFY ADMIN USER, DBA ROLE AND TABLESPACE DEFAULTS
PROMPT ================================================================
SELECT username,
       account_status,
       default_tablespace,
       temporary_tablespace
  FROM dba_users
 WHERE username = 'CYUSA_ADMIN';

SELECT grantee, granted_role, admin_option
  FROM dba_role_privs
 WHERE grantee = 'CYUSA_ADMIN'
   AND granted_role = 'DBA';

PROMPT Verify unlimited quotas on MS_DATA and MS_IDX (MAX_BYTES = -1 means unlimited).
SELECT username, tablespace_name, max_bytes
  FROM dba_ts_quotas
 WHERE username = 'CYUSA_ADMIN'
   AND tablespace_name IN ('MS_DATA', 'MS_IDX')
 ORDER BY tablespace_name;

PROMPT Verify permanent tablespace files, sizes, autoextend and maximum sizes.
SELECT df.tablespace_name,
       ROUND(df.bytes / 1024 / 1024, 2) AS size_mb,
       df.autoextensible,
       ROUND(df.increment_by * ts.block_size / 1024 / 1024, 2) AS next_mb,
       ROUND(df.maxbytes / 1024 / 1024, 2) AS max_mb,
       df.file_name
  FROM dba_data_files df
  JOIN dba_tablespaces ts
    ON ts.tablespace_name = df.tablespace_name
 WHERE df.tablespace_name IN ('MS_DATA', 'MS_IDX')
 ORDER BY df.tablespace_name;

PROMPT Verify temporary tablespace file, size, autoextend and maximum size.
SELECT tf.tablespace_name,
       ROUND(tf.bytes / 1024 / 1024, 2) AS size_mb,
       tf.autoextensible,
       ROUND(tf.increment_by * ts.block_size / 1024 / 1024, 2) AS next_mb,
       ROUND(tf.maxbytes / 1024 / 1024, 2) AS max_mb,
       tf.file_name
  FROM dba_temp_files tf
  JOIN dba_tablespaces ts
    ON ts.tablespace_name = tf.tablespace_name
 WHERE tf.tablespace_name = 'MS_TEMP';

PROMPT Verify tablespace contents and status.
SELECT tablespace_name, contents, status
  FROM dba_tablespaces
 WHERE tablespace_name IN ('MS_DATA', 'MS_IDX', 'MS_TEMP')
 ORDER BY tablespace_name;

ALTER SESSION SET CONTAINER = CDB$ROOT;

PROMPT ================================================================
PROMPT TASK 6: VERIFY CDB ARCHIVELOG MODE AND PDB SAVED STATE
PROMPT ================================================================
SELECT name AS database_name, log_mode
  FROM v$database;

SELECT con_name, state
  FROM dba_pdb_saved_states
 WHERE con_name = 'B_20251SEN055_CYUSA_MS_DB';

PROMPT Verify Fast Recovery Area and archive destination.
SELECT name,
       ROUND(space_limit / 1024 / 1024) AS limit_mb,
       ROUND(space_used / 1024 / 1024) AS used_mb
  FROM v$recovery_file_dest;

SELECT dest_id, status, destination, error
  FROM v$archive_dest
 WHERE dest_id = 1;

PROMPT ================================================================
PROMPT EXPECTED EM EXPRESS URL (if supported): https://localhost:5555/em
PROMPT Capture screenshots showing the PDB name, CYUSA_ADMIN and tablespaces.
PROMPT If EM Express is unavailable, use SQL Developer DBA panel.
PROMPT ================================================================
