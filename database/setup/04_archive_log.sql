-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: confirm and fill your exact assigned GroupName in this header
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase III - Task 4: Check ARCHIVELOG mode
--
-- Run as SYSDBA from CDB$ROOT.
-- ARCHIVELOG mode is configured for the whole CDB, not for an individual PDB.
-- The CDB's redo log files are shared by all containers in that CDB.
-- Changing the mode requires SYSDBA privileges and restarting the whole CDB.
-- Do not change ARCHIVELOG mode on the shared lab server.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

PROMPT Current container and database archive log mode:
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS current_container,
       name AS database_name,
       log_mode
  FROM v$database;

PROMPT Current archive destination settings (read-only check):
SHOW PARAMETER log_archive_dest

-- Only on your own local Oracle installation, and only when you are authorized,
-- the DBA may enable ARCHIVELOG mode with the following maintenance sequence:
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
--
-- Do not run the commented commands on the shared university/lab server.
