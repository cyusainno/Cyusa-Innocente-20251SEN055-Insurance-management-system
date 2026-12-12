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

## Execution boundary

The SQL file is prepared and committed, but it has **not** been executed against your Oracle database from this repository workflow. Run it in your own Oracle environment and keep a screenshot/output showing the generated PDB name and open mode. The next task is to grant the DBA role to `cyusa_admin` inside the new PDB. For Task 5, the required HTTPS port is `5555` (student ID ends in `55`), subject to EM Express availability.
