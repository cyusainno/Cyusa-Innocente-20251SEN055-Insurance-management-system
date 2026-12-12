-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: entered at runtime using the exact assigned GroupName
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase III - Task 2: Configure the PDB administrative user
--
-- Run as SYSDBA from CDB$ROOT after Task 1 has created the PDB.
-- Task 1 creates <first_name>_admin as the PDB ADMIN USER.
-- This task grants the required DBA role inside that PDB and verifies it.
-- Filename follows the instructor's exact required name: 02_create_user.sql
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

PROMPT Granting DBA role to the PDB administrative user...
GRANT DBA TO &&admin_user;

PROMPT Verifying the local administrative user and granted role...
SELECT username,
       account_status,
       default_tablespace,
       temporary_tablespace
  FROM dba_users
 WHERE username = UPPER('&&admin_user');

SELECT grantee,
       granted_role,
       admin_option
  FROM dba_role_privs
 WHERE grantee = UPPER('&&admin_user')
   AND granted_role = 'DBA';

PROMPT Next: connect directly to the PDB as &&admin_user and capture the required screenshot.
UNDEFINE group_name
UNDEFINE first_name
UNDEFINE pdb_name
UNDEFINE admin_user
