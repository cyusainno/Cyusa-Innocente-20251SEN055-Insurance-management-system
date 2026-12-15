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
