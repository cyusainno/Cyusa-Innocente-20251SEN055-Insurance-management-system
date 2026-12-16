# Rwanda Mutuelle de Santé — Community-Based Health Insurance Management System

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Instructor:** Eric Maniraguha  
**Oracle Database:** 21c XE  
**Assigned PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema owner:** `CYUSA_ADMIN`  
**GitHub repository:** [Cyusa-Innocente-20251SEN055-Insurance-management-system](https://github.com/cyusainno/Cyusa-Innocente-20251SEN055-Insurance-management-system)

---

## 1. Project overview

This capstone models the core information and workflows of a Community-Based Health Insurance (CBHI) system: households and members, districts, providers, coverage enrolments, contributions, health claims and services. It is implemented as a relational Oracle database with PL/SQL business logic, controlled DML rules, auditing and a live monitoring dashboard.

**Project boundary:** This is an academic database-development project using synthetic teaching data. It is not an official Rwandan government system and is not connected to government or health-provider production systems. No real beneficiaries, patients, facilities, contributions or claims are represented.

### Problem statement

The project needs a consistent way to store and relate member, household, district, enrollment, contribution, provider, claim and service information. Keeping these facts in a single wide dataset creates repeated and multi-valued fields and makes it harder to enforce relationships and validate operations. The project therefore separates the information into normalized relations, uses Oracle constraints to protect data integrity, and places reusable workflows and security rules in PL/SQL.

### Main objective

Design, implement, test and demonstrate an Oracle-based CBHI information system that manages the project's member, coverage, contribution and claim data with database-side business logic, access control and audit monitoring.

### Specific objectives

- Model the CBHI business process and convert the source attributes into a relational design.
- Normalize the data and implement primary keys, foreign keys, unique rules and check constraints.
- Create and populate an Oracle 21c XE PDB with reproducible setup, cleaning, loading and validation scripts.
- Implement procedures, functions, a package, cursor/bulk processing and analytical SQL.
- Enforce the Phase VI weekday/public-holiday DML policy and record allowed and denied attempts.
- Demonstrate the database through a live, read-only Streamlit security and operations dashboard.

## 2. Data source, provenance and licence

The raw input is [`data/raw/mutuelle_raw_synthetic.csv`](data/raw/mutuelle_raw_synthetic.csv). It was generated locally with a Python random-data generator for this academic project; it was not downloaded from NISR or another government source.

| Attribute | Recorded value |
|---|---|
| Format | UTF-8 CSV |
| Raw rows | 501, including one deliberately duplicated record |
| Columns | 25 |
| File size | 91,422 bytes |
| Generated | 9 December 2026 |
| Clean unique member rows | 500 |

See the [dataset card](data/dataset_card.md) for the full provenance, data-quality counts, optional blank values and reuse caveats.

**Licence and reuse:** No external dataset licence applies to these locally generated records. CC0 was suggested for the teaching material but was not formally applied. Redistribution rights should be confirmed with the creator/institution before reusing the dataset. Do not describe the file as an official public dataset.

The NISR Rwanda DHS 2019–20 and EICV7 catalogues are contextual references only:
- [NISR Rwanda DHS 2019–20 microdata catalogue](https://microdata.statistics.gov.rw/index.php/catalog/98)
- [NISR EICV7 data archive](https://microdata.statistics.gov.rw/index.php/catalog/121)

## 3. Business process and database design

### Business process

The Phase I business-process artifacts are published under [docs/business_process/](docs/business_process/):
- [Business-process swimlane diagram (PDF)](docs/business_process/business_process_diagram.pdf)
- [Business-process explanation (PDF)](docs/business_process/business_process_explanation.pdf)

The exact Phase I authoring/modeling tool is not identified in the available repository artifacts. Confirm the tool you actually used and add its name to docs/business_process/README.md before final submission; it should not be guessed.

### Data modelling and normalization

- [Logical ERD](docs/logical/erd.png) and [editable Graphviz source](docs/logical/erd.dot)
- [Normalization walkthrough](docs/logical/normalization.md)
- [Logical data dictionary](docs/logical/data_dictionary.md)
- [Raw field mapping](docs/logical/raw_field_mapping.md)
- [Physical Oracle ERD](docs/design/erd.png) and [source](docs/design/erd.dot)
- [Physical data dictionary](docs/design/data_dictionary.md)
- [Data cleaning report](docs/design/data_cleaning_report.md)
- [Task 9 data lineage](docs/design/task9_data_lineage.md)
- [Task 10 validation report](docs/design/task10_validation_report.md)

The final design has 11 operational relations:
`DISTRICTS`, `HOUSEHOLDS`, `MEMBERS`, `PROVIDERS`, `ENROLLMENTS`, `CONTRIBUTIONS`, `CLAIMS`, `SERVICES`, `CLAIM_SERVICES`, `MEMBER_LANGUAGES` and `MEMBER_ACCESSIBILITY_NEEDS`.

## 4. Oracle implementation and verified data

The project database is hosted in the assigned PDB `B_20251SEN055_CYUSA_MS_DB`, owned by `CYUSA_ADMIN`. The setup uses the `MS_DATA`, `MS_IDX` and `MS_TEMP` tablespaces.

The Phase IV validation report records **3,991 rows across the 11 normalized relations**. This is a sum across different table types, not a count of unique people. Important table counts are:

| Table / measure | Verified rows |
|---|---:|
| Districts | 12 |
| Households | 250 |
| Members | 500 |
| Providers | 15 |
| Enrollments | 500 |
| Contributions | 800 |
| Claims | 320 |
| Services | 6 |
| Claim-services | 478 |
| Member languages | 732 |
| Member accessibility needs | 378 |
| **Total across 11 relations** | **3,991** |

The raw staging table retains 501 rows. The cleaned staging table and final member table each contain 500 rows after one exact duplicate is removed. The Phase IV report also documents one unresolved household-location inconsistency; no records were silently altered to resolve it.

## 5. PL/SQL business logic — Phase V

The source and design rationale are documented in [`plsql/README.md`](plsql/README.md).

### Procedures

- `PR_RECORD_CONTRIBUTION` — records a contribution for an enrollment.
- `PR_SUBMIT_CLAIM` — submits a claim and its service lines as one operation.
- `PR_REVIEW_CLAIM` — moves a submitted claim to approved or rejected.
- `PR_MARK_CLAIM_PAID` — marks an approved claim as paid after payout confirmation.
- `PR_DEACTIVATE_EXPIRED_MEMBERS` — deactivates expired memberships using an explicit cursor, `BULK COLLECT` and `FORALL`.

### Functions, package and analytics

- Four standalone functions calculate member contribution totals, member claim counts, claim service quantities and provider claim totals.
- `PKG_CBHI_RULES` contains the shared coverage-active check and service-line type used by claim submission.
- Four read-only analytics use district `RANK`, monthly `LAG`, running `SUM OVER` and provider `RANK/LEAD`.
- Caller-controlled transactions, savepoints, exception handling and compilation checks are covered by the test scripts.

## 6. Triggers, security and auditing — Phase VI

See [`plsql/triggers/README.md`](plsql/triggers/README.md), [audit-log queries](queries/phase6_audit_log_queries.sql) and the [Phase VI report](docs/phase6_report.pdf).

The implementation includes:
- A `HOLIDAYS` table and `PHASE6_AUDIT_LOG`.
- Ten simple guard triggers and one compound trigger on the claims table.
- Weekday and public-holiday DML restrictions on the 11 operational tables; eligible non-holiday weekend actions are permitted.
- Autonomous audit transactions so denied attempts remain recorded even if the business statement is rejected or rolled back.
- Separate employee, auditor, holiday-administrator and read-only roles.
- A SQL-injection test and a privilege test demonstrating that an account without DML privileges is blocked.

The dashboard account `CBHI_P7_DASH` receives the Phase VI auditor role only. It has query access and does not receive operational `INSERT`, `UPDATE` or `DELETE` privileges.

## 7. Phase VII innovation — live security and operations dashboard

The innovation is a **Streamlit security-monitoring dashboard** connected to the student's own Oracle PDB. It uses Python, Streamlit 1.68.0, python-oracledb 26.2.0 (Thin mode) and pandas.

The dashboard reads live information from `CYUSA_ADMIN` tables through the dedicated `CBHI_P7_DASH` account. It displays:
- Total, active and inactive members.
- Contributions and claims for a selectable date range.
- Monthly contribution trend and claim status counts.
- Active members by district.
- Allowed and denied events from `PHASE6_AUDIT_LOG`, including recent audit history and denial reasons.
- The connected PDB and session user as a connection-safety check.

### Live verification captured

The dashboard was launched locally and the connection banner showed PDB `B_20251SEN055_CYUSA_MS_DB` and user `CBHI_P7_DASH`. The captured dashboard showed 500 members (218 active, 282 inactive), 800 contributions totalling 5,872,000 RWF, 320 claims and 10 audit attempts (4 allowed, 6 denied).

The five genuine dashboard captures are in [`innovation/screenshots/`](innovation/screenshots/). The application uses fixed SQL and bind variables for date filters and issues SELECT statements only. Phase VI PL/SQL triggers remain the authoritative business-rule enforcement layer.

Setup and local run instructions are in [`innovation/README.md`](innovation/README.md). Never commit a password, `.streamlit/secrets.toml` or any other connection secret.

### Full CBHI management portal

A second Streamlit entry point, [`innovation/portal.py`](innovation/portal.py), provides live operational screens for member search and registration, household registration, coverage enrolments, contribution recording, claim submission and review, providers, reports and Phase VI audit history.

- `CBHI_P7_DASH` remains the read-only auditor account.
- `CBHI_P7_APP` is the staff portal account. Its setup script grants the Phase VI employee and auditor roles and EXECUTE access to the existing contribution and claims procedures.
- Contribution and claim workflows call the Phase V PL/SQL procedures. Household, member, enrolment and provider registration use bound INSERT statements against the existing schema.
- The portal checks the connected PDB and database account. Its write forms are available only to `CBHI_P7_APP` and only when the database date is permitted by the Phase VI calendar policy.
- Existing Phase VI triggers remain authoritative and block weekday/public-holiday DML. The portal does not bypass them or expose delete or arbitrary SQL controls.

See [the portal setup and operating guide](innovation/README.md#11-full-management-portal). The existing read-only monitoring dashboard remains available at `innovation/app.py`.

## 8. Data pipeline, challenges and future work

The eight-stage pipeline is available as an [image](docs/pipeline/data_pipeline.png), [editable diagrams.net file](docs/pipeline/data_pipeline.drawio) and [SVG](docs/pipeline/data_pipeline.svg). It follows the data from the local synthetic CSV, through cleaning, normalization and Oracle loading, to PL/SQL, security/auditing, the dashboard and its outputs.

### Challenges encountered and how they were handled

- **Source quality:** one duplicate row, inconsistent district labels, an amount stored as words, optional blanks and multi-valued fields were identified. The raw file was preserved; cleaning and normalization were recorded separately.
- **Relational integrity:** parent and child tables had to be loaded in a safe order. Import staging tables, preflight checks, foreign keys and row-count reconciliation were used.
- **Date-based security testing:** weekday and holiday rules needed repeatable tests without changing the computer clock. A session test-date override and a stored holiday calendar were used.
- **Dashboard access:** the first dashboard queries did not resolve tables in the owner schema. The SQL was corrected to qualify `CYUSA_ADMIN`; the dashboard account remained read-only.
- **Dashboard reporting period:** the initial last-30-days range did not include the 2024–2026 sample transactions. The default date range was extended to include the dataset's reporting period.

### Future improvements

- Confirm the unresolved household-location inconsistency with an authoritative source before making any data correction.
- Replace synthetic teaching records with an approved, properly licensed dataset if a real-world deployment or public research use is intended.
- Add managed role/user administration, password rotation and deployment secrets management.
- Add further dashboard filters and documented refresh/availability monitoring.
- Extend the audit dashboard with alert thresholds and trend views while keeping all business rules in PL/SQL.
- Add the original Phase 0 proposal/research log and confirm the exact Phase I modelling tool in the repository if those artifacts were submitted separately.

## 9. Repository structure

```text
README.md
data/
  raw/
  normalized/
  dataset_card.md
database/
  setup/
  ddl/
  dml/
  tests/
plsql/
  setup/
  packages/
  procedures/
  functions/
  analytics/
  triggers/
queries/
tests/
trace/
docs/
  research/
  proposal/
  business_process/
  logical/
  design/
  pipeline/
  presentation/
  phase6_report.pdf
innovation/
  app.py
  requirements.txt
  README.md
  screenshots/
screenshots/
Docs/
  Business_process/
```

## 10. How to run the project

The scripts are executed locally against Oracle; GitHub stores the source and evidence. Use the order below for a fresh installation. Do not rerun non-idempotent creation/loading scripts over an existing populated database. For an already-built PDB, start from the verification step appropriate to the phase.

### Prerequisites

- Oracle Database 21c XE with a configured CDB and Oracle Managed Files destination.
- SQL*Plus and SQL*Loader.
- TKPROF for the Phase VI trace comparison.
- Python 3.11 or later for the dashboard.
- A local copy of this repository.

### A. Create the PDB and tablespaces — Phase III

1. Connect as `SYS AS SYSDBA` to `CDB$ROOT`.
2. Run `database/setup/01_create_pdb.sql` to create and open the assigned PDB.
3. Run `database/setup/02_create_user.sql` to configure the PDB administrator as directed by the script.
4. Run `database/setup/03_tablespaces.sql` to create/configure `MS_DATA`, `MS_IDX` and `MS_TEMP`.
5. Run `database/setup/04_archive_log.sql` to inspect the CDB archive-log mode and settings.
6. Run `database/setup/05_verify.sql` for the PDB, user, tablespace and environment checks.

Read [database/setup/README.md](database/setup/README.md) before execution. The archive-log script reports the CDB setting; it does not automatically change it.

### B. Build and load the relational schema — Phase IV

Connect as `CYUSA_ADMIN` to service `localhost:1521/B_20251SEN055_CYUSA_MS_DB`.

1. Run `database/ddl/01_create_tables.sql`.
2. Run `database/ddl/02_constraints.sql`.
3. Run `database/ddl/03_indexes.sql`.
4. Run `database/ddl/04_views.sql`.
5. Run `database/dml/05_staging_load.sql` to create `STG_MUTUELLE_RAW`.
6. Use SQL*Loader with `database/dml/05_staging_load.ctl` and `data/raw/mutuelle_raw_synthetic.csv` to load the 501 raw rows.
7. Run `database/dml/06_clean.sql` to preserve the raw stage and build the 500-row clean stage.
8. Run `database/dml/07_create_import_tables.sql`.
9. Use the numbered `database/dml/07_*.ctl` SQL*Loader control files to import the 11 CSVs in `data/normalized/` into their `IMP_*` staging tables.
10. Run `database/dml/07_load_tables.sql` to validate and load the final normalized relations.
11. Run `database/tests/10_validation.sql` and review the row counts, foreign-key checks and constraint status.

The exact prerequisites, SQL*Loader logs and data-lineage details are documented in [database/ddl/README.md](database/ddl/README.md), [docs/design/data_cleaning_report.md](docs/design/data_cleaning_report.md) and [docs/design/task9_data_lineage.md](docs/design/task9_data_lineage.md).

### C. Compile and test PL/SQL — Phase V

Connect as `CYUSA_ADMIN` to the assigned PDB. Run in this order:

1. `plsql/setup/00_verify_environment.sql`
2. `plsql/setup/01_create_sequences.sql`
3. `plsql/packages/01_pkg_cbhi_rules.pks.sql`
4. `plsql/packages/02_pkg_cbhi_rules.pkb.sql`
5. Numbered scripts in `plsql/functions/`
6. Numbered scripts in `plsql/procedures/`
7. Read-only queries in `plsql/analytics/`
8. Test scripts in `tests/01_*.sql` through `tests/05_*.sql`
9. `tests/99_verify_compilation.sql`

See [plsql/README.md](plsql/README.md) for each object's business purpose and design decisions. The tests that perform DML control their transactions and include rollback cases.

### D. Install Phase VI rules and security

As `CYUSA_ADMIN` in the assigned PDB, run the scripts in the documented order in [plsql/triggers/README.md](plsql/triggers/README.md): create holiday/audit tables, seed the initial holiday calendar, create the audit and policy packages, create the context and triggers, then create security packages, roles and test users. The test-user script prompts locally for passwords.

Run:
- `tests/06_phase6_rule_and_audit_tests.sql` and `tests/07_phase6_verify_objects.sql` as `CYUSA_ADMIN`.
- `tests/08_phase6_sql_injection_test.sql` and `tests/10_phase6_employee_weekday_denial.sql` as `CBHI_P6_EMP`.
- `tests/09_phase6_readonly_privilege_test.sql` as `CBHI_P6_READ`.

Run the two trace scripts in separate SQL*Plus sessions and format their raw trace outputs with TKPROF as described in [trace/README.md](trace/README.md). The comparison is in [trace/phase6_tkprof_comparison.md](trace/phase6_tkprof_comparison.md). The report is [docs/phase6_report.pdf](docs/phase6_report.pdf).

### E. Run the live dashboard — Phase VII

1. Ensure the PDB is open and Phase VI security roles exist.
2. Connect as `CYUSA_ADMIN` to the assigned PDB and run `@innovation/01_create_dashboard_user.sql`. Set the dashboard password locally; do not store it in GitHub.
3. From the repository root, create and activate a Python virtual environment, then install the requirements:

   ```powershell
   py -3.11 -m venv .venv
   .\.venv\Scripts\Activate.ps1
   python -m pip install --upgrade pip
   python -m pip install -r innovation\requirements.txt
   ```

   If the Python launcher or PATH is not configured on Windows, use the full path to the installed `python.exe` for the virtual-environment command and use `.venv\Scripts\python.exe` for subsequent commands.
4. Set connection settings in the same local PowerShell window:

   ```powershell
   $env:CBHI_DB_USER = "CBHI_P7_DASH"
   $env:CBHI_DB_PASSWORD = "<your_local_password>"
   $env:CBHI_DB_DSN = "localhost:1521/B_20251SEN055_CYUSA_MS_DB"
   ```

5. Start Streamlit:

   ```powershell
   .\.venv\Scripts\python.exe -m streamlit run innovation\app.py
   ```

6. Open `http://localhost:8501`. Verify that the banner shows the assigned PDB and `CBHI_P7_DASH`. Keep the terminal running during the live demonstration; press `Ctrl+C` to stop the app.

Full details and screenshots are in [innovation/README.md](innovation/README.md). Never commit passwords or local secret files.

- Phase VII completion and handover: [docs/phase7_completion_checklist.md](docs/phase7_completion_checklist.md).

## 11. Tests, evidence and reports

- Phase IV data validation: [database/tests/10_validation.sql](database/tests/10_validation.sql) and [Task 10 report](docs/design/task10_validation_report.md).
- Phase V test results: [tests/Phase_V_Test_Results.md](tests/Phase_V_Test_Results.md).
- Phase VI security, auditing and trace evidence: [screenshots/Phase_VI_Screenshot_Evidence_Cyusa_Innocente/](screenshots/Phase_VI_Screenshot_Evidence_Cyusa_Innocente/).
- Phase VII live dashboard captures: [innovation/screenshots/](innovation/screenshots/).
- Phase VI report: [docs/phase6_report.pdf](docs/phase6_report.pdf).
- Final presentation: [docs/presentation/B_20251SEN055_Cyusa_MutuelleSystem_presentation.pptx](docs/presentation/B_20251SEN055_Cyusa_MutuelleSystem_presentation.pptx).

Screenshots and reports are supporting evidence. The final defence must still run the application and database operations live on the student's own PDB.

## 12. References

- Oracle. (n.d.). *Oracle Database 21c documentation*. https://docs.oracle.com/en/database/oracle/oracle-database/21/
- Oracle. (n.d.). *python-oracledb documentation*. https://python-oracledb.readthedocs.io/en/stable/
- Streamlit. (n.d.). *Streamlit documentation*. https://docs.streamlit.io/
- National Institute of Statistics of Rwanda. (n.d.). *Rwanda DHS 2019–20 microdata catalogue*. https://microdata.statistics.gov.rw/index.php/catalog/98
- National Institute of Statistics of Rwanda. (n.d.). *EICV7 data archive*. https://microdata.statistics.gov.rw/index.php/catalog/121

---

**Before final submission:** Review the [reconstructed Phase 0 proposal draft](docs/proposal/project_proposal_reconstructed.md) against the original project intention; add the original Phase 0 submission if it is available; confirm the Phase I modeling tool name; personalize and validate the pipeline diagram; and email the presentation and repository link to the lecturer before the exam. The reconstructed proposal is not represented as the original submission.
