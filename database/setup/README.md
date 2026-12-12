# Phase III — Database Setup
## Task 1: Create the pluggable database
Run `01_create_pdb.sql` from SQL Developer or SQL*Plus while connected to the container database as `SYSDBA`, with the current container set to `CDB$ROOT`.

The assigned identity for this repository is:
- Name: Cyusa Innocente
- Student ID: `20251SEN055`
- Group: `B`
- First name used in the PDB/admin username: `cyusa`

The exact PDB name is:

`b_20251sen055_cyusa_ms_db`

This follows `GroupName_StudentID_FirstName_ProjectName_DB`. The group letter and identifiers are lowercase, the name uses only letters/digits/underscores, begins with a letter, and is 25 characters long (within Oracle's 30-character limit). The project short code `ms` means Mutuelle System. When the script prompts, enter `B` as the group and `Cyusa` as the first name.

### Prerequisite: Oracle Managed Files

The CDB must have `DB_CREATE_FILE_DEST` configured so Oracle can create the PDB data files without a server-specific path being hard-coded into GitHub.

Check it from `CDB$ROOT` as a privileged user:

```sql
SHOW PARAMETER db_create_file_dest;
```

If it is blank, ask the database administrator to configure the approved OMF destination for your Oracle installation. Do not guess a file-system path or change a shared lab server setting.

### Expected result

The script creates the PDB `b_20251sen055_cyusa_ms_db` and local administrative user `cyusa_admin`, opens the PDB in READ WRITE mode, and saves its open state so it opens automatically after a CDB restart.

The Phase III lab brief uses the first name as the lab-only password. The script substitutes that value at runtime; no literal password is committed to this repository. Do not use this weak-password convention in a real system.


## Task 2: Grant DBA privileges and connect as the PDB admin

Task 1's `CREATE PLUGGABLE DATABASE ... ADMIN USER` clause creates the local account `cyusa_admin`. Run [02_create_user.sql](02_create_user.sql) as SYSDBA from `CDB$ROOT` after Task 1 succeeds. The script switches into `b_20251sen055_cyusa_ms_db`, grants the `DBA` role to `cyusa_admin`, and queries the data dictionary to verify the account and role.

Then create a separate SQL Developer connection:
- Username: `cyusa_admin`
- Password: the lab-only first-name password required by the Phase III brief (enter it in SQL Developer; it is not stored in GitHub).
- Connection type: Basic; use your local Oracle host and listener port.
- Service name: `b_20251sen055_cyusa_ms_db`

Connect and capture a screenshot showing the successful connection and PDB name. Do not assume a listener port; use the port configured by your local Oracle installation or lab instructions.

## Task 3: Create and configure tablespaces

Task 1 and Task 2 have been confirmed in the student's local Oracle 21c XE environment. The PDB is open in READ WRITE mode with saved state OPEN; the account `cyusa_admin` has the DBA role and a direct connection has been confirmed.

Run [03_tablespaces.sql](03_tablespaces.sql) as `SYS AS SYSDBA` from `CDB$ROOT`. The script switches into `b_20251sen055_cyusa_ms_db`, creates the tablespaces only when they do not already exist, then sets the admin user's defaults and quotas.

| Tablespace | Initial size | Autoextend increment | Maximum size |
|---|---:|---:|---:|
| `MS_DATA` | 100 MB | 10 MB | 1 GB |
| `MS_IDX` | 50 MB | 10 MB | 500 MB |
| `MS_TEMP` | 50 MB | 10 MB | 500 MB |

The script sets `MS_DATA` as `CYUSA_ADMIN`'s default tablespace, `MS_TEMP` as its temporary tablespace, and grants unlimited quota on `MS_DATA` and `MS_IDX`. The assigned identity is already fixed in the script; no prompts are required.

From PowerShell, use SQL*Plus as SYSDBA, then run the file from the repository directory. For the current local folder, the command is:

```cmd
sqlplus / as sysdba
```

Then at `SQL>` (from the project root):

```sql
@database\setup\03_tablespaces.sql
```

Alternatively, use the full path to the SQL file. The script requires the CDB-level `DB_CREATE_FILE_DEST` Oracle Managed Files setting that was configured during Task 1.

## Task 4: Check CDB ARCHIVELOG mode

Task 3 has been executed and verified in the student's local Oracle XE database: `MS_DATA` is 100 MB / next 10 MB / max 1,024 MB; `MS_IDX` is 50 MB / next 10 MB / max 500 MB; `MS_TEMP` is 50 MB / next 10 MB / max 500 MB. All are online, autoextend is enabled, and `CYUSA_ADMIN` has `MS_DATA` as its default tablespace, `MS_TEMP` as its temporary tablespace, and unlimited quota (`MAX_BYTES = -1`) on `MS_DATA` and `MS_IDX`.

Run [04_archive_log.sql](04_archive_log.sql) as `SYS AS SYSDBA` from `CDB$ROOT`. It reports the current database `LOG_MODE` and archive destination settings. It does not automatically change the mode.

The reason is that ARCHIVELOG is configured at the CDB/database level: PDBs share the CDB redo log infrastructure, so one PDB cannot independently turn archive logging on or off. Changing the mode requires a whole-CDB maintenance operation while mounted and a restart.

If your local XE database reports `NOARCHIVELOG`, first check the configured archive destination and available disk space. Your instructor permits enabling ARCHIVELOG on your own local installation only. Do not run the optional maintenance commands on a shared university/lab server. If it already reports `ARCHIVELOG`, no mode change is needed.

From PowerShell:

```cmd
sqlplus / as sysdba
```

At `SQL>`, confirm `CDB$ROOT`, then run:

```sql
@C:\Users\CYUSA\Pictures\Cyusa-Innocente-20251SEN055-Insurance-management-system\database\setup\04_archive_log.sql
```

Keep a screenshot showing `LOG_MODE` and the archive destination output.

## Task 5: Enterprise Manager Express (EM Express)

The student ID `20251SEN055` ends with `55`, so the HTTPS port specified by the assignment is `5555`. The port configuration is included in [05_verify.sql](05_verify.sql). Run that script as `SYS AS SYSDBA` from `CDB$ROOT`; it switches into the PDB `B_20251SEN055_CYUSA_MS_DB` and calls:

```sql
ALTER SESSION SET CONTAINER = B_20251SEN055_CYUSA_MS_DB;
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5555);
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() FROM dual;
```

If EM Express is available in this Oracle installation, open `https://localhost:5555/em` in a browser and sign in as `CYUSA_ADMIN`. Capture evidence showing the PDB name, username and tablespaces page.

Oracle Database 21c marks EM Express as deprecated, although it is retained for backward compatibility. If it is unavailable or does not work in this XE installation, the Phase III assignment explicitly permits the SQL Developer DBA panel as the alternative. Capture the same PDB/user/tablespace evidence there.

## Task 6: Final verification

Run [05_verify.sql](05_verify.sql) as `SYS AS SYSDBA` from `CDB$ROOT`. It verifies:
- PDB existence and `READ WRITE` open mode.
- HTTPS port configuration (when supported).
- `CYUSA_ADMIN` account status, DBA role, default and temporary tablespaces.
- Unlimited quotas on `MS_DATA` and `MS_IDX`.
- Permanent and temporary tablespace sizes, autoextend increments and maximum sizes.
- CDB `ARCHIVELOG` mode and the saved PDB state.
- Fast Recovery Area and archive destination.

Keep the SQL*Plus output as screenshots or spooled text in `screenshots/`. Screenshots should show the student's own PDB name, and include date/time where possible.

## Execution boundary

The GitHub repository contains the scripts and instructions; Oracle execution occurs locally on the student's Oracle XE installation. Keep screenshots of successful execution and query output in `screenshots/`. For Task 5, the required HTTPS port is `5555` (student ID ends in `55`), subject to EM Express availability; SQL Developer's DBA panel is the assignment-approved alternative.
