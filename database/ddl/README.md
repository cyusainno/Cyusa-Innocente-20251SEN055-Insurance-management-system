# Phase IV — DDL execution guide

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema owner:** `CYUSA_ADMIN`

## Current scripts

1. `01_create_tables.sql` — creates the 11 project tables in `MS_DATA` and names all NOT NULL constraints.
2. `02_constraints.sql` — adds named primary-key, unique, check and foreign-key constraints; it then lists constraint status.

## Execution rules

- Run these scripts in your local Oracle Database 21c XE installation, not in GitHub.
- Connect as `CYUSA_ADMIN` directly to service `B_20251SEN055_CYUSA_MS_DB`.
- Confirm `SHOW USER` returns `CYUSA_ADMIN` and `SHOW CON_NAME` returns `B_20251SEN055_CYUSA_MS_DB`.
- Run `01_create_tables.sql` first. Do not run `02_constraints.sql` until all 11 CREATE TABLE statements finish successfully.
- Run `02_constraints.sql` second. It assumes the tables are empty, which is the planned initial build.
- Do not rerun `01_create_tables.sql` on top of tables that already exist. If the run stops partway, report the exact error and current table list before attempting recovery; do not drop objects blindly.
- Never paste a password into a script or commit it to GitHub.

## Local execution example

At the Windows PowerShell prompt:

```cmd
sqlplus CYUSA_ADMIN@localhost:1521/B_20251SEN055_CYUSA_MS_DB
```

Enter the lab password when SQL*Plus prompts. Alternatively, use your saved SQL Developer connection for this exact user and PDB.

At the `SQL>` prompt:

```sql
SHOW USER;
SHOW CON_NAME;
@C:\Users\CYUSA\Pictures\Cyusa-Innocente-20251SEN055-Insurance-management-system\database\ddl\01_create_tables.sql
```

When Task 3 succeeds, verify the created tables:

```sql
SELECT table_name, tablespace_name
FROM user_tables
ORDER BY table_name;
```

Expected table names: CLAIM_SERVICES, CLAIMS, CONTRIBUTIONS, DISTRICTS, ENROLLMENTS, HOUSEHOLDS, MEMBER_ACCESSIBILITY_NEEDS, MEMBER_LANGUAGES, MEMBERS, PROVIDERS, SERVICES. All should be in `MS_DATA`.

Only after confirming all 11 tables, run:

```sql
@C:\Users\CYUSA\Pictures\Cyusa-Innocente-20251SEN055-Insurance-management-system\database\ddl\02_constraints.sql
```

## Current design decisions

- `ENROLLMENTS.member_id` is unique and required to enforce at most one enrollment per member.
- `ENROLLMENTS.start_date` is nullable because the raw source has one blank value; no date is fabricated.
- `PROVIDERS.district_id` is nullable to support the chosen ON DELETE SET NULL rule.
- `MEMBERS.member_status` defaults to Active because status is not supplied by the 25-column raw CSV.
- `PROVIDERS.provider_type` defaults to Unclassified because provider type is not supplied by the raw CSV.
- The raw contribution text `five thousand` will be normalized to 5000 RWF in the cleaning step and documented.
- `CLAIM_SERVICES.quantity` is not in the raw CSV; its value must be transparently derived or sourced from the normalized teaching file with lineage documented.

The next scripts (indexes, views, staging, cleaning, target loading and tests) will be added in the remaining Phase IV tasks.
