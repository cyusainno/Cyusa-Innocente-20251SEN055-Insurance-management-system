# Phase III — Database Setup

## Task 1: Create the pluggable database

Run `01_create_pdb.sql` from SQL Developer or SQL*Plus while connected to the container database as `SYSDBA`, with the current container set to `CDB$ROOT`.

The script asks for:
- Your assigned group letter (A, B, C or D).
- Your first name, used in the required local admin username.

It creates the PDB using this naming pattern:

`<group>_20251sen055_<first_name>_ms_db`

The project short code `ms` means Mutuelle System. The script checks Oracle's 30-character PDB-name limit and will stop rather than create a name that exceeds it.

### Prerequisite: Oracle Managed Files

The CDB must have `DB_CREATE_FILE_DEST` configured so Oracle can create the PDB data files without a server-specific path being hard-coded into GitHub.

Check it from `CDB$ROOT` as a privileged user:

```sql
SHOW PARAMETER db_create_file_dest;
```

If it is blank, ask the database administrator to configure the approved OMF destination for your Oracle installation. Do not guess a file-system path or change a shared lab server setting.

### Expected result

The script creates the PDB and the local administrative user `<first_name>_admin`, opens the PDB in READ WRITE mode, and saves its open state so it opens automatically after a CDB restart.

The Phase III lab brief uses the first name as the lab-only password. The script substitutes that value at runtime; no literal password is committed to this repository. Do not use this weak-password convention in a real system.

## Execution boundary

The SQL file is prepared and committed, but it has **not** been executed against your Oracle database from this repository workflow. Run it in your own Oracle environment and keep a screenshot/output showing the generated PDB name and open mode. The next task is to grant the DBA role to the local admin user inside the new PDB.
