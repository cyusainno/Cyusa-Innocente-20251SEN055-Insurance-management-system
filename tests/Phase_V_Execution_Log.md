# Phase V — Oracle Execution Log

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema:** `CYUSA_ADMIN`

This log records only execution results supplied and confirmed during the local Oracle Phase V run. A result is not marked as tested merely because a script exists in GitHub.

## Confirmed execution record

| Order | Script / object | Observed result | Status |
|---:|---|---|---|
| 1 | `plsql/setup/00_verify_environment.sql` | `PL/SQL procedure successfully completed.` The validation block accepted the expected PDB and schema. | Confirmed |
| 2 | `plsql/setup/01_create_sequences.sql` | Two sequences returned: `SEQ_CBHI_CLAIM_ID` with `LAST_NUMBER = 321`, and `SEQ_CBHI_CONTRIBUTION_ID` with `LAST_NUMBER = 801`. | Confirmed |
| 3 | `plsql/packages/01_pkg_cbhi_rules.pks.sql` | `SHOW ERRORS PACKAGE pkg_cbhi_rules;` returned `No errors.` | No compile errors reported |
| 4 | `plsql/packages/02_pkg_cbhi_rules.pkb.sql` | `SHOW ERRORS PACKAGE BODY pkg_cbhi_rules;` returned `No errors.` (The same check was run twice.) | No compile errors reported |
| 5 | `plsql/functions/01_fn_member_contribution_total.sql` | `Function created.`; `SHOW ERRORS FUNCTION fn_member_contribution_total;` returned `No errors.` (The check was run twice.) | Confirmed |
| 6 | `plsql/functions/02_fn_member_claim_count.sql` | `Function created.`; `SHOW ERRORS FUNCTION fn_member_claim_count;` returned `No errors.` (The check was run twice.) | Confirmed |
| 7 | `plsql/functions/03_fn_claim_service_quantity_total.sql` | `SHOW ERRORS FUNCTION fn_claim_service_quantity_total;` returned `No errors.` (The check was run twice.) | No compilation errors reported |
| 8 | `plsql/functions/04_fn_provider_claim_total.sql` | `SHOW ERRORS FUNCTION fn_provider_claim_total;` returned `No errors.` (The check was run twice.) | No compilation errors reported |
| 9 | `plsql/procedures/01_pr_record_contribution.sql` | `SHOW ERRORS PROCEDURE pr_record_contribution;` returned `No errors.` (The check was run twice.) | No compilation errors reported |
| 10 | `plsql/procedures/02_pr_submit_claim.sql` | `SHOW ERRORS PROCEDURE pr_submit_claim;` returned `No errors.` (The check was run twice.) | No compilation errors reported |
| 11 | `plsql/procedures/03_pr_review_claim.sql` | `SHOW ERRORS PROCEDURE pr_review_claim;` returned `No errors.` (The check was run twice.) | No compilation errors reported |
| 12 | `plsql/procedures/04_pr_mark_claim_paid.sql` | `SHOW ERRORS PROCEDURE pr_mark_claim_paid;` returned `No errors.` (The check was run twice.) | No compilation errors reported |
| 13 | `plsql/procedures/05_pr_deactivate_expired_members.sql` | `SHOW ERRORS PROCEDURE pr_deactivate_expired_members;` returned `No errors.` (The check was run twice.) | No compilation errors reported |
| 14 | `plsql/analytics/01_district_active_member_ranking.sql` | Executed successfully; Oracle returned 12 district rows. Kicukiro led with 26 active members (rank 1); Bugesera and Nyagatare tied with 23 (rank 2); remaining districts ranked through 9. | Executed; result reviewed |
| 15 | `plsql/analytics/02_monthly_contribution_comparison.sql` | Executed successfully; SQL*Plus reported `91 rows selected.` Detailed result rows were not included in the message, so trend interpretation remains pending. | Executed; row count confirmed |
| 16 | `plsql/analytics/03_running_contribution_total.sql` | Executed successfully; SQL*Plus reported `800 rows selected.` Detailed result rows were not included in the message, so running-total interpretation remains pending. | Executed; row count confirmed |
| 17 | `plsql/analytics/04_provider_claim_ranking.sql` | Executed successfully; SQL*Plus reported `320 rows selected.` Detailed result rows were not included in the message, so provider ranking and next-claim interpretation remain pending. | Executed; row count confirmed |
| 18 | `tests/01_test_phase5_functions.sql` | SQL*Plus displayed `PASS: reversed date range rejected with -20121.` and `PASS: unknown enrollment rejected with -20113.`, followed by `PL/SQL procedure successfully completed.` The four numerical expected-versus-actual SELECT outputs were not included in the shared transcript and remain to be reviewed. | Invalid-input checks passed; numeric comparisons pending |
| 19 | `tests/02_test_phase5_workflows.sql` | SQL*Plus reported `PL/SQL procedure successfully completed.` and later displayed `Successful-workflow test data rolled back by the calling session.` The block raises an error if the contribution insert, claim/service insertion, Submitted-to-Approved review, Approved-to-Paid transition, or bulk expiry assertion fails. Successful block completion confirms those assertions completed; the caller then rolled back to the test savepoint. | Passed; test data rolled back |
| 20 | `tests/03_test_phase5_invalid_and_rollback.sql` | SQL*Plus reported `PL/SQL procedure successfully completed.`, then `ROLLBACK TO sp_phase5_invalid_test;` returned `Rollback complete.` and the cleanup prompt was displayed. The PL/SQL block raises an unhandled application error if any invalid-input or atomic row-count assertion fails; its successful completion confirms those assertions passed. | Passed; savepoint rollback confirmed |
| 21 | `tests/04_test_phase5_bulk_processing.sql` | SQL*Plus displayed `PASS: no-expired-member boundary returned zero updates.` and `PASS: bulk expiry updated 218 member(s).`, followed by `PL/SQL procedure successfully completed.` The subsequent `ROLLBACK TO sp_phase5_bulk_test;` returned `Rollback complete.` and the cleanup prompt confirmed rollback. | Passed; 218 updates demonstrated and test changes rolled back |
| 22 | `tests/05_test_caller_commit.sql` | SQL*Plus displayed `PASS: temporary test contribution was removed and cleanup committed.` followed by `PL/SQL procedure successfully completed.` The script raises an application error if the committed contribution cannot be found, and only prints the cleanup PASS after deletion and COMMIT. | Passed; caller COMMIT and cleanup confirmed |

## Analytics 1 — District active-member ranking

**Script:** `plsql/analytics/01_district_active_member_ranking.sql`  
**Observed:** 12 rows selected. The result ranked districts by active-member count using the displayed `ACTIVE_MEMBER_RANK` values.

| District | Province | Registered members | Active members | Rank |
|---|---|---:|---:|---:|
| Kicukiro | Kigali | 54 | 26 | 1 |
| Bugesera | Eastern | 46 | 23 | 2 |
| Nyagatare | Eastern | 54 | 23 | 2 |
| Rwamagana | Eastern | 42 | 20 | 3 |
| Gicumbi | Northern | 46 | 19 | 4 |
| Gasabo | Kigali | 34 | 18 | 5 |
| Nyarugenge | Kigali | 32 | 17 | 6 |
| Huye | Southern | 46 | 16 | 7 |
| Rubavu | Western | 38 | 16 | 7 |
| Muhanga | Southern | 40 | 14 | 8 |
| Rusizi | Western | 38 | 14 | 8 |
| Musanze | Northern | 30 | 12 | 9 |

The tied values in this output share ranks (Bugesera/Nyagatare; Huye/Rubavu; Muhanga/Rusizi), consistent with a ranking that does not assign distinct ordinal positions to tied counts.

## Analytics 2 — Monthly contribution comparison

**Script:** `plsql/analytics/02_monthly_contribution_comparison.sql`  
**Observed:** SQL*Plus reported `91 rows selected.` The individual output rows have not yet been reviewed, so no month-to-month trend or `LAG` interpretation is recorded at this stage.

## Analytics 3 — Running contribution total

**Script:** `plsql/analytics/03_running_contribution_total.sql`  
**Observed:** SQL*Plus reported `800 rows selected.` Individual rows have not yet been reviewed, so the numerical running-total interpretation is not recorded.

## Analytics 4 — Provider claim ranking and next-claim timing

**Script:** `plsql/analytics/04_provider_claim_ranking.sql`  
**Original execution:** 320 claim rows selected.  
**Provider summary:** 15 providers returned.

| Provider ID | Claim count | Total claimed (RWF) | Highest claim (RWF) | Highest-ranked claims | Average days between claims |
|---|---:|---:|---:|---:|---:|
| PRV007 | 24 | 3,449,150 | 248,240 | 1 | 32.4 |
| PRV011 | 29 | 3,442,462 | 238,891 | 1 | 32.9 |
| PRV005 | 25 | 3,145,021 | 243,653 | 1 | 37.6 |
| PRV014 | 23 | 3,097,422 | 247,807 | 1 | 31.5 |
| PRV009 | 23 | 2,854,782 | 235,135 | 1 | 34.1 |
| PRV012 | 22 | 2,734,323 | 227,025 | 1 | 34.2 |
| PRV001 | 24 | 2,687,849 | 242,723 | 1 | 27.5 |
| PRV006 | 20 | 2,634,275 | 238,807 | 1 | 38.2 |
| PRV013 | 21 | 2,603,702 | 248,220 | 1 | 40.8 |
| PRV002 | 19 | 2,591,798 | 249,074 | 1 | 48.9 |
| PRV004 | 19 | 2,534,821 | 230,290 | 1 | 37.6 |
| PRV008 | 18 | 2,348,289 | 241,908 | 1 | 44.8 |
| PRV010 | 18 | 2,181,591 | 244,535 | 1 | 41.6 |
| PRV003 | 17 | 2,011,642 | 235,547 | 1 | 55.3 |
| PRV015 | 18 | 1,825,038 | 225,587 | 1 | 45.0 |
| **Total** | **320** | **40,142,165** | — | **15** | — |

**Business interpretation:** PRV007 has the highest aggregate claimed value (3,449,150 RWF) from 24 claims, narrowly ahead of PRV011 (3,442,462 RWF from 29 claims). PRV011 has the largest claim count (29). PRV002 has the highest single claim amount (249,074 RWF). PRV003 has the longest average interval between successive claims (55.3 days), while PRV001 has the shortest (27.5 days). Every provider has one highest-ranked claim in this dataset. The 320 claim rows total 40,142,165 RWF. These results describe this capstone dataset only.

## Analytics execution summary

| Analytics script | Rows selected |
|---|---:|
| District active-member ranking | 12 |
| Monthly contribution comparison | 91 |
| Running contribution total | 800 |
| Provider claim ranking | 320 |

## Function test script 1 — Function and coverage checks

**Script:** `tests/01_test_phase5_functions.sql`  
**Observed:** SQL*Plus reported `PL/SQL procedure successfully completed.` The invalid-input checks passed: reversed date range rejected with `-20121`, and unknown enrollment rejected with `-20113`. All four independent SQL-versus-function numeric comparisons also matched: MBR00001 contributions 27,000 RWF; MBR00003 claim count 1; CLM00005 service quantity 5; PRV011 claim total 3,442,462 RWF.

## Workflow test script 2 — Successful workflow and savepoint rollback

**Script:** `tests/02_test_phase5_workflows.sql`  
**Observed:** SQL*Plus reported `PL/SQL procedure successfully completed.` followed by `Successful-workflow test data rolled back by the calling session.` Because each workflow check raises an unhandled application error on failure, successful block completion confirms the contribution insert, claim and service-line insertion, review transition, payment transition, and bulk-expiry assertion all completed. The script then rolled back to its test savepoint.

Workflow assertions confirmed by successful completion:
- Contribution inserted with generated contribution ID.
- Claim and service line inserted with generated claim ID.
- Claim reviewed from Submitted to Approved.
- Payment confirmed from Approved to Paid.
- Bulk procedure updated one or more expired members.

## Invalid-input and rollback test script 3

**Script:** `tests/03_test_phase5_invalid_and_rollback.sql`  
**Observed:** SQL*Plus reported `PL/SQL procedure successfully completed.` for the anonymous PL/SQL test block. It then reported `Rollback complete.` for `ROLLBACK TO sp_phase5_invalid_test;` and displayed `Invalid-input and rollback tests left no persistent test data.` The block raises an unhandled application error if a required invalid-input check is not rejected as expected or if the failed claim submission changes the `CLAIMS` or `CLAIM_SERVICES` row counts. Successful completion therefore confirms the scripted assertions passed, and the savepoint rollback completed.

Expected assertions include rejecting a zero contribution, rejecting invalid claim-state transitions, rejecting claims for a pending enrollment, rejecting a duplicate claim-service line, and proving that failed claim submission leaves `CLAIMS` and `CLAIM_SERVICES` row counts unchanged.

## Bulk-processing test script 4

**Script:** `tests/04_test_phase5_bulk_processing.sql`  
**Observed:** SQL*Plus displayed `PASS: no-expired-member boundary returned zero updates.` and `PASS: bulk expiry updated 218 member(s).`, followed by `PL/SQL procedure successfully completed.` The subsequent `ROLLBACK TO sp_phase5_bulk_test;` returned `Rollback complete.` and the final prompt confirmed that the bulk-processing test changes were rolled back. Thus the boundary case, bulk expiry process and test cleanup all passed.

## Caller-controlled commit test script 5

**Script:** `tests/05_test_caller_commit.sql`  
**Observed:** SQL*Plus displayed `PASS: temporary test contribution was removed and cleanup committed.` followed by `PL/SQL procedure successfully completed.` The script inserts a contribution through the procedure, explicitly commits in the caller, checks that the row is present, deletes the temporary row, commits the cleanup, and prints the PASS message. Successful block completion confirms the committed row check and cleanup completed without an unhandled exception.

## Exact sequence values captured

| Sequence | Increment | LAST_NUMBER reported by Oracle | Next generated identifier |
|---|---:|---:|---|
| `SEQ_CBHI_CLAIM_ID` | 1 | 321 | `CLM00321` |
| `SEQ_CBHI_CONTRIBUTION_ID` | 1 | 801 | `CON00801` |

Oracle reports `LAST_NUMBER` as the next sequence value for these NOCACHE sequences, not as the last identifier already used.

## Remaining execution record

Continue appending results here after each local run. Record the command, relevant SQL*Plus output, expected result, actual result, and whether a screenshot has been captured. Do not mark a procedure, function, package, analytics query or test as passed until its actual Oracle output is reviewed.

Pending next:
- Capture genuine screenshots in `screenshots/Phase_V_Screenshot_Evidence_Cyusa_Innocente/`, showing `B_20251SEN055_CYUSA_MS_DB`
- Final consistency review of the execution log and test-results register


## Final compilation script correction

Before the final object-status check, `tests/99_verify_compilation.sql` was corrected to include `FN_PROVIDER_CLAIM_TOTAL` in the `USER_ERRORS` query as well as the `USER_OBJECTS` status query. Pull the latest `main` branch before executing this final verification so the local script includes the correction.


## Final USER_ERRORS verification

**Script:** `tests/99_verify_compilation.sql`  
**Observed:** The `USER_ERRORS` query for `PKG_CBHI_RULES`, all four standalone functions, and all five procedures returned `no rows selected`. This confirms Oracle currently reports no stored compilation errors for the listed objects. The separate `USER_OBJECTS` result still needs to be reviewed to confirm each expected object is present and has `STATUS = VALID`.


## Final USER_OBJECTS inventory

**Script:** `tests/99_verify_compilation.sql`  
**Observed:** The `USER_OBJECTS` query returned `11 rows selected.` This matches the expected inventory of one package specification, one package body, four standalone functions and five procedures. The individual `STATUS` column values were not included in the shared output, so the inventory count is confirmed but all-objects-`VALID` status remains pending a status summary.


## Final object validity summary

**Script:** `tests/99_verify_compilation.sql`  
**Observed:** The grouped `USER_OBJECTS` status query returned:

| Status | Object count |
|---|---:|
| VALID | 11 |

This confirms all 11 expected stored objects (package specification, package body, four functions and five procedures) are present with `STATUS = VALID`. Combined with the earlier `USER_ERRORS` query returning `no rows selected`, final compilation verification is complete.


## Function numerical comparison — Provider claim total

**Test:** `FN_PROVIDER_CLAIM_TOTAL('PRV011')`  
**Independent SQL expected value:** 3,442,462 RWF  
**Function actual value:** 3,442,462 RWF  
**Observed:** Expected and actual values match exactly.  
**Status:** Verified.


## Function numerical comparison — Member contribution total

**Test:** `FN_MEMBER_CONTRIBUTION_TOTAL('MBR00001')`  
**Independent SQL expected value:** 27,000 RWF  
**Function actual value:** 27,000 RWF  
**Observed:** Expected and actual values match exactly.  
**Status:** Verified.


## Function numerical comparison — Member claim count

**Test:** `FN_MEMBER_CLAIM_COUNT('MBR00003')`  
**Independent SQL expected value:** 1 claim  
**Function actual value:** 1 claim  
**Observed:** Expected and actual values match exactly.  
**Status:** Verified.


## Function numerical comparison — Claim service quantity total

**Test:** `FN_CLAIM_SERVICE_QUANTITY_TOTAL('CLM00005')`  
**Independent SQL expected value:** 5 units  
**Function actual value:** 5 units  
**Observed:** Expected and actual values match exactly.  
**Status:** Verified.

## Function comparison summary

| Function | Test record | Expected | Actual | Result |
|---|---|---:|---:|---|
| `FN_MEMBER_CONTRIBUTION_TOTAL` | MBR00001 | 27,000 RWF | 27,000 RWF | Match |
| `FN_MEMBER_CLAIM_COUNT` | MBR00003 | 1 | 1 | Match |
| `FN_CLAIM_SERVICE_QUANTITY_TOTAL` | CLM00005 | 5 | 5 | Match |
| `FN_PROVIDER_CLAIM_TOTAL` | PRV011 | 3,442,462 RWF | 3,442,462 RWF | Match |


## Analytics 2 — Monthly contribution comparison by payment method

**Script:** `plsql/analytics/02_monthly_contribution_comparison.sql`  
**Original execution:** 91 rows selected.  
**Summary query output:**

| Payment method | Months reported | Total collected (RWF) | Highest monthly total (RWF) | Months increased | Months decreased |
|---|---:|---:|---:|---:|---:|
| Bank | 31 | 2,040,000 | 130,000 | 13 | 16 |
| Cash | 29 | 1,812,000 | 141,000 | 13 | 13 |
| Mobile Money | 31 | 2,020,000 | 207,000 | 16 | 14 |
| **Total** | **91** | **5,872,000** | — | **42** | **43** |

**Business interpretation:** Bank has the highest total contribution collection at 2,040,000 RWF, narrowly ahead of Mobile Money at 2,020,000 RWF. Mobile Money has the highest monthly peak (207,000 RWF) and the greatest number of month-to-month increases (16). Cash has the lowest total (1,812,000 RWF). These figures describe this project's stored dataset and do not establish a general trend outside it.


## Analytics 3 — Running contribution totals by payment method

**Script:** `plsql/analytics/03_running_contribution_total.sql`  
**Original execution:** 800 contribution rows selected.  
**Summary query output:**

| Payment method | Contribution count | Total collected (RWF) | Final running total (RWF) | First payment | Last payment |
|---|---:|---:|---:|---|---|
| Bank | 280 | 2,040,000 | 2,040,000 | 31-Jan-2024 | 30-Jul-2026 |
| Cash | 254 | 1,812,000 | 1,812,000 | 08-Feb-2024 | 23-Aug-2026 |
| Mobile Money | 266 | 2,020,000 | 2,020,000 | 22-Feb-2024 | 04-Sep-2026 |
| **Total** | **800** | **5,872,000** | — | — | — |

**Business interpretation:** Bank has the most contribution events (280) and the highest cumulative collections (2,040,000 RWF), narrowly above Mobile Money (2,020,000 RWF from 266 events). Cash has 254 events and 1,812,000 RWF. The final running total in each payment-method partition equals that method's total collected, which is the expected behaviour of the cumulative `SUM OVER` calculation. Records span January 2024 through September 2026.


## Analytics 4 — Provider claim ranking and next-claim timing

**Script:** `plsql/analytics/04_provider_claim_ranking.sql`  
**Original execution:** 320 claim rows selected.  
**Provider summary execution:** 15 rows selected. The user-shared output included the first visible provider record only:

| Provider ID | Provider name | Claim count | Total claimed (RWF) | Highest claim (RWF) | Highest-ranked claims | Average days between claims |
|---|---|---:|---:|---:|---:|---:|
| PRV015 | Health Facility 15 | 18 | 1,825,038 | 225,587 | 1 | 45 |

The remaining 14 provider rows were not included in the shared transcript. Full provider comparison and business interpretation remain pending until the compact 15-row output is reviewed.
