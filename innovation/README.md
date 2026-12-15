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
