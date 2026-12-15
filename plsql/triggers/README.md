# Phase VI — Triggers, Security and Auditing

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema:** `CYUSA_ADMIN`

## Execution order

Run these scripts as `CYUSA_ADMIN` while connected to the assigned PDB:

1. `01_create_holidays_and_audit_tables.sql`
2. `09_seed_rwanda_january_2027_holidays.sql` (initial calendar load for the current upcoming month)
3. `02_pkg_phase6_audit.pks.sql`
4. `03_pkg_phase6_audit.pkb.sql`
5. `04_pkg_phase6_policy.pks.sql`
6. `05_pkg_phase6_policy.pkb.sql`
7. `06_create_phase6_context.sql`
8. `07_create_simple_guard_triggers.sql`
9. `08_create_claims_compound_trigger.sql`
10. `10_pkg_phase6_security.pks.sql`
11. `11_pkg_phase6_security.pkb.sql`
12. `12_create_phase6_security_roles.sql`
13. `13_create_phase6_test_users.sql` (prompts locally for temporary passwords; do not commit or share them)

The Phase IV tables are not recreated or modified. The triggers protect the 11 existing operational tables. `HOLIDAYS` is maintained by an authorized calendar administrator, while `PHASE6_AUDIT_LOG` is written only through the autonomous audit package.

## Rule implementation

A DML action is denied when its effective action date is Monday through Friday, or when that date is marked as a public holiday in `HOLIDAYS`. Weekend dates that are not public holidays are allowed. The weekday calculation uses ISO week boundaries rather than language-dependent weekday abbreviations.

The policy package defaults to the database session date. It also provides a session-only test-date override so weekday, weekend and holiday trigger behaviour can be tested without changing the computer clock. Do not grant execution of the policy package to employee roles; the override is for the schema owner/test operator only.

Audit rows are written in autonomous transactions. Therefore, a denied DML statement can be rolled back while its DENIED audit record remains committed. An ALLOWED record means the date policy permitted the attempt; it does not claim that the caller's later transaction was committed.

## Upcoming-month holiday window

The upcoming month begins at `ADD_MONTHS(TRUNC(SYSDATE,'MM'),1)` and ends before `ADD_MONTHS(TRUNC(SYSDATE,'MM'),2)`. This half-open date range correctly handles December-to-January and leap-year transitions. See `queries/phase6_audit_log_queries.sql` for the upcoming holiday calendar query.

## Security model

- `CBHI_P6_EMP_ROLE`: SELECT/INSERT/UPDATE/DELETE on the 11 operational tables, SELECT on `HOLIDAYS`, and EXECUTE on the safe member-lookup package. It receives no DML on `HOLIDAYS` and no direct privileges on the audit table or date-override package.
- `CBHI_P6_AUDIT_ROLE`: SELECT on business tables, `HOLIDAYS` and `PHASE6_AUDIT_LOG`.
- `CBHI_P6_HOLIDAY_ROLE`: SELECT/INSERT/UPDATE/DELETE on `HOLIDAYS`; used only by an authorized calendar maintainer.
- `CBHI_P6_READ_ROLE`: SELECT-only access to operational tables and `HOLIDAYS`.

The user-creation script creates `CBHI_P6_EMP` and `CBHI_P6_READ` for demonstration. Passwords are entered through hidden SQL*Plus prompts and are not stored in repository files. The read-only account is used to verify that missing DML privileges produce ORA-01031.

The initial January 2027 calendar seed records New Year's Day (1 January), the Day after New Year's Day (2 January), and the observed holiday on 4 January. Presidential Order No. 062/01 of 19/10/2022 lists 1 and 2 January in Article 27 and provides the following-working-day rule in Article 28. The dates should be maintained by an authorized calendar administrator when future official dates are announced.

## Test execution

Run `tests/06_phase6_rule_and_audit_tests.sql` and `tests/07_phase6_verify_objects.sql` as `CYUSA_ADMIN`. Connect as `CBHI_P6_EMP` to run `tests/08_phase6_sql_injection_test.sql` and `tests/10_phase6_employee_weekday_denial.sql` (the latter must be run on a weekday). Connect as `CBHI_P6_READ` to run `tests/09_phase6_readonly_privilege_test.sql`. After the employee weekday-denial test, review its independent audit entry as `CYUSA_ADMIN` or an auditor using `queries/phase6_audit_log_queries.sql`.

SQL Trace scripts are in `trace/`; run them in two separate SQL*Plus sessions and format each trace with TKPROF as described in `trace/README.md`.
