# Phase VII Innovation — CBHI Security & Operations Dashboard

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Oracle PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema owner:** `CYUSA_ADMIN`

## 1. Innovation selected

This Phase VII implementation uses the **Security Monitoring** option from the assignment's innovation choices. It is a live dashboard that connects to the project's Oracle PDB and displays current membership indicators, contribution and claims activity, plus the Phase VI audit log.

The current GitHub repository does not contain a Phase 0 innovation decision document. This Phase VII choice is therefore recorded as a refinement based on completed Phase VI work: the project now has a persistent audit log and a least-privilege auditor role that the dashboard can use. If the Phase 0 proposal is later added to the repository, this explanation should be reconciled with that original proposal.

## 2. What the dashboard shows

- Total and active/inactive members from `MEMBERS`.
- Contribution count and RWF amount for a selected date range from `CONTRIBUTIONS`.
- Claim count, claimed value and claim status distribution from `CLAIMS`.
- Allowed and denied DML attempts from `PHASE6_AUDIT_LOG`.
- Denied attempts grouped by database user, table and operation.
- Recent audit events, including the reason and affected-row count.
- Current connected PDB, database account and database timestamp.

The dashboard runs new SELECT queries on the live Oracle database whenever Streamlit reruns. It is not a screenshot, mock-up or preloaded CSV dashboard.

## 3. Tools and versions

| Component | Version / mode | Purpose |
|---|---|---|
| Python | 3.11 or later | Application runtime |
| Streamlit | 1.68.0 | Interactive dashboard interface |
| python-oracledb | 26.2.0, Thin mode | Direct Oracle Database connection |
| Oracle Database | 21c XE | Project database |
| pandas | 2.2 or later, below 4.0 | Tabular presentation |

The python-oracledb Thin driver connects directly to Oracle Database and does not require Oracle Instant Client. The dashboard is designed for the project's local Oracle 21c XE PDB.

## 4. Security design

The application connects only as `CBHI_P7_DASH`, a dedicated account created for this dashboard. The Phase VI `CBHI_P6_AUDIT_ROLE` provides SELECT access to the operational tables, HOLIDAYS and PHASE6_AUDIT_LOG. The new account receives CREATE SESSION and this read-only role only.

The dashboard does not issue INSERT, UPDATE, DELETE, DDL or PL/SQL state-changing calls. Date-range filters use Oracle bind variables. SQL statements are fixed in the source code; user input is not concatenated into SQL. The existing Phase VI triggers and audit package remain authoritative for business-rule enforcement. A dashboard user cannot bypass the weekday/holiday restrictions because it has no operational DML privileges.

Never commit a password, connection string containing a password, or a Streamlit secrets file. The database password is entered locally and supplied through environment variables or a local Streamlit secrets file.

## 5. Create the dashboard database account

Prerequisites:
- Phase VI tables and security roles must already exist.
- The PDB `B_20251SEN055_CYUSA_MS_DB` must be open.
- Run the script as `CYUSA_ADMIN`.

From PowerShell in the repository root:

```powershell
sqlplus CYUSA_ADMIN@localhost:1521/B_20251SEN055_CYUSA_MS_DB
```

At the SQL*Plus prompt, run:

```sql
@innovation/01_create_dashboard_user.sql
```

SQL*Plus asks for a local password using a hidden prompt. Use a strong password of at least 12 characters. To avoid SQL*Plus substitution problems, do not include a single quote, double quote or ampersand. Do not share the password or add it to GitHub.

The script checks the active PDB and connected schema, creates or updates `CBHI_P7_DASH`, and grants the Phase VI auditor role. It does not grant DBA, direct DML, or policy-override privileges.

## 6. Install and run the application on Windows

Use Python 3.11 or later. From PowerShell in the repository root:

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r innovation\requirements.txt
```

Set the connection variables in the same PowerShell window. Replace the password placeholder locally; do not paste the actual password into project files:

```powershell
$env:CBHI_DB_USER = "CBHI_P7_DASH"
$env:CBHI_DB_PASSWORD = "<your_password>"
$env:CBHI_DB_DSN = "localhost:1521/B_20251SEN055_CYUSA_MS_DB"
```

Start the dashboard:

```powershell
python -m streamlit run innovation\app.py
```

Streamlit opens the dashboard in a browser, normally at `http://localhost:8501`. Keep the PowerShell window open while demonstrating the dashboard. To stop it, press `Ctrl+C`.

The same settings can be stored in a local `.streamlit/secrets.toml` file if desired, but that file must never be committed.

## 7. Live connection and acceptance checks

The first dashboard banner must show:
- PDB: `B_20251SEN055_CYUSA_MS_DB`
- Database user: `CBHI_P7_DASH`
- Driver version and application version

The dashboard stops if it connects to a different PDB. Before submission, verify that:
1. Member totals are returned from the live `MEMBERS` table.
2. Contribution and claim figures change when the date range changes.
3. Audit counts and recent audit rows match SQL queries in the PDB.
4. A denied Phase VI test appears under “Denied actions requiring attention”.
5. The account remains read-only; the Phase VI employee account and triggers continue to enforce the DML policy.

## 8. Screenshots

Store real screenshots from the running dashboard in `innovation/screenshots/`. Capture the connection banner showing the PDB and `CBHI_P7_DASH`, the KPI charts, and a visible audit-log result. Do not create example screenshots or substitute static images for the live demonstration.

## 9. Files

- `app.py` — Streamlit application and Oracle SELECT queries.
- `requirements.txt` — pinned Streamlit and python-oracledb versions.
- `01_create_dashboard_user.sql` — least-privilege dashboard account setup.
- `screenshots/` — genuine screenshots captured after connecting to the local PDB.

## 10. References

Oracle. (2026). *python-oracledb documentation: Initializing python-oracledb and Thin mode*. https://python-oracledb.readthedocs.io/en/stable/user_guide/initialization.html

Oracle. (2026). *python-oracledb 26.2.0 release notes*. https://python-oracledb.readthedocs.io/en/stable/release_notes.html

Streamlit. (2026). *Install Streamlit using the command line*. https://docs.streamlit.io/get-started/installation/command-line

Streamlit. (2026). *Release notes: Version 1.68.0*. https://docs.streamlit.io/develop/quick-reference/release-notes


## 11. Full management portal

The repository also includes a multi-page staff management interface in `portal.py`. It extends the security dashboard with live Oracle screens for:

- Member search and registration.
- Household listing and registration.
- Coverage enrolment listing and creation.
- Contribution history and contribution recording through `PR_RECORD_CONTRIBUTION`.
- Claims listing, service-line details, submission through `PR_SUBMIT_CLAIM`, review through `PR_REVIEW_CLAIM`, and payout confirmation through `PR_MARK_CLAIM_PAID`.
- Provider directory and provider registration.
- Membership, contribution, enrolment and claims reports, including CSV export.
- Phase VI security audit history.

The database schema does not store member names; the interface therefore identifies members using the existing member and household IDs. It does not invent demographic fields that are absent from the database.

### Create the staff portal account

As `CYUSA_ADMIN` in the assigned PDB, run:

```sql
@innovation/02_create_application_user.sql
```

The script prompts locally for a password. It creates `CBHI_P7_APP`, grants the Phase VI employee and auditor roles, and grants EXECUTE on the project contribution and claims procedures. This account can perform staff operations, subject to all existing database privileges, constraints, PL/SQL validations and Phase VI triggers. It is not a DBA account.

### Run the full portal and sign in

The management portal now displays its own login page. It verifies the submitted username and password by connecting directly to the assigned Oracle PDB. No `CBHI_DB_USER` or `CBHI_DB_PASSWORD` environment variables are needed for `portal.py`.

Optionally set the Oracle service name in PowerShell if the default is different:

```powershell
$env:CBHI_DB_DSN = "localhost:1521/B_20251SEN055_CYUSA_MS_DB"
.\.venv\Scripts\python.exe -m streamlit run innovation\portal.py
```

Open `http://localhost:8501` and sign in with one of these database accounts:

| Username | Access |
|---|---|
| `CBHI_P7_DASH` | Read-only access to member, contribution, claim, provider, report and audit screens. |
| `CBHI_P7_APP` | Staff operations, including registration and claim workflows, subject to assigned database roles and the Phase VI calendar policy. |

The `CBHI_P7_APP` account must first be created using `innovation/02_create_application_user.sql` as `CYUSA_ADMIN`. Passwords are entered in the login form and held in the Streamlit session while the user is signed in. They are not written to project files. Use **Sign out** to clear the session credentials.

Use the original `CBHI_P7_DASH` environment-variable setup only when running the separate read-only dashboard at `innovation/app.py`.

### Operating restrictions

The portal checks the actual connected PDB and database username. Write screens are enabled only for `CBHI_P7_APP` and only on dates permitted by the Phase VI calendar rule. The database triggers remain authoritative: INSERT, UPDATE and DELETE operations are blocked on weekdays and configured public holidays. A read-only dashboard login can browse records and reports but cannot register or process records.

The portal currently provides safe registration and workflow actions; it does not expose destructive delete operations or arbitrary SQL execution.
