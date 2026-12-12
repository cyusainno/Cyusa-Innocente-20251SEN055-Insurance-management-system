-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase III - Task 4: Check ARCHIVELOG mode
--
-- Run as SYSDBA from CDB$ROOT.
-- ARCHIVELOG mode is a CDB-level setting; individual PDBs do not have separate redo log modes.
-- All PDBs in this CDB share the CDB redo log infrastructure.
-- Enabling or disabling ARCHIVELOG requires SYSDBA and a whole-CDB mount/restart.
-- Run the optional commands below only on your own local database, never on a shared lab server.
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

-- If LOG_MODE is NOARCHIVELOG, first confirm that an archive destination is configured
-- and that the local disk has enough free space. Only on your own local installation,
-- and only after planning for the whole-CDB restart, the DBA may use this sequence:
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
--
-- Do not run the commented commands on the shared university/lab server.
