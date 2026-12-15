# Phase V — Oracle Execution Log

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema:** `CYUSA_ADMIN`

This log records the Oracle execution results supplied and confirmed during the local Phase V run.

## 1. Environment and sequence setup

| Script | Observed result | Status |
|---|---|---|
| `plsql/setup/00_verify_environment.sql` | Environment validation block completed successfully and accepted the expected PDB and schema. | Confirmed |
| `plsql/setup/01_create_sequences.sql` | `SEQ_CBHI_CLAIM_ID` reported `LAST_NUMBER = 321`; `SEQ_CBHI_CONTRIBUTION_ID` reported `LAST_NUMBER = 801`. | Confirmed |

The next generated identifiers are `CLM00321` and `CON00801` respectively. Oracle's `LAST_NUMBER` for these NOCACHE sequences is the next sequence value, not the last identifier already used.

## 2. Compilation results

The package specification and package body each returned `No errors` from `SHOW ERRORS`. The four standalone functions and five procedures also returned `No errors` from their respective `SHOW ERRORS` checks.

The final `tests/99_verify_compilation.sql` check returned:

- `USER_ERRORS`: no rows selected for the Phase V package, four functions and five procedures.
- `USER_OBJECTS`: 11 rows, matching one package specification, one package body, four functions and five procedures.
- Grouped object status: `VALID = 11`.

**Final compilation result: all 11 expected stored objects are VALID, with no reported compilation errors.**

## 3. Function test results

`tests/01_test_phase5_functions.sql` completed successfully. SQL*Plus displayed:

- `PASS: reversed date range rejected with -20121.`
- `PASS: unknown enrollment rejected with -20113.`

The four independent SQL-versus-function comparisons matched exactly:

| Function | Test record | Expected | Actual |
|---|---|---:|---:|
| `FN_MEMBER_CONTRIBUTION_TOTAL` | MBR00001 | 27,000 RWF | 27,000 RWF |
| `FN_MEMBER_CLAIM_COUNT` | MBR00003 | 1 | 1 |
| `FN_CLAIM_SERVICE_QUANTITY_TOTAL` | CLM00005 | 5 | 5 |
| `FN_PROVIDER_CLAIM_TOTAL` | PRV011 | 3,442,462 RWF | 3,442,462 RWF |

The script also queries four coverage scenarios: paid enrollment within its period, the final valid coverage date, a date after expiry, and a pending enrollment.

## 4. Workflow and transaction tests

| Script | Observed SQL*Plus result | Conclusion |
|---|---|---|
| `tests/02_test_phase5_workflows.sql` | PL/SQL block completed successfully; `Successful-workflow test data rolled back by the calling session.` | Contribution creation, claim and service-line submission, Submitted-to-Approved review, Approved-to-Paid transition and the bulk-expiry assertion completed without a failed assertion. Test data was rolled back to the caller's savepoint. |
| `tests/03_test_phase5_invalid_and_rollback.sql` | PL/SQL block completed successfully; `ROLLBACK TO sp_phase5_invalid_test` returned `Rollback complete.` | Invalid-input and unchanged-row-count assertions passed, including the atomic claim-submission rollback check. |
| `tests/04_test_phase5_bulk_processing.sql` | `PASS: no-expired-member boundary returned zero updates.`; `PASS: bulk expiry updated 218 member(s).`; subsequent rollback completed. | Explicit cursor, BULK COLLECT and FORALL processing demonstrated the zero-update boundary and updated 218 members in the future-date test. Test changes were rolled back. |
| `tests/05_test_caller_commit.sql` | `PASS: temporary test contribution was removed and cleanup committed.`; PL/SQL block completed successfully. | Caller-controlled COMMIT was demonstrated; the temporary contribution was then deleted and cleanup committed. |

## 5. Analytics results

### 5.1 District active-member ranking

**Script:** `plsql/analytics/01_district_active_member_ranking.sql`  
**Rows selected:** 12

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

Kicukiro ranked first. Bugesera and Nyagatare tied at rank 2; Huye and Rubavu tied at rank 7; Muhanga and Rusizi tied at rank 8.

### 5.2 Monthly contribution comparison using LAG

**Script:** `plsql/analytics/02_monthly_contribution_comparison.sql`  
**Rows selected:** 91

| Payment method | Months reported | Total collected (RWF) | Highest monthly total (RWF) | Months increased | Months decreased |
|---|---:|---:|---:|---:|---:|
| Bank | 31 | 2,040,000 | 130,000 | 13 | 16 |
| Cash | 29 | 1,812,000 | 141,000 | 13 | 13 |
| Mobile Money | 31 | 2,020,000 | 207,000 | 16 | 14 |
| **Total** | **91** | **5,872,000** | — | **42** | **43** |

Bank had the highest aggregate collections at 2,040,000 RWF. Mobile Money was close behind at 2,020,000 RWF and had the highest monthly peak and greatest number of month-to-month increases. These results describe this capstone dataset only.

### 5.3 Running contribution totals

**Script:** `plsql/analytics/03_running_contribution_total.sql`  
**Rows selected:** 800

| Payment method | Contribution count | Total collected (RWF) | Final running total (RWF) | First payment | Last payment |
|---|---:|---:|---:|---|---|
| Bank | 280 | 2,040,000 | 2,040,000 | 31-Jan-2024 | 30-Jul-2026 |
| Cash | 254 | 1,812,000 | 1,812,000 | 08-Feb-2024 | 23-Aug-2026 |
| Mobile Money | 266 | 2,020,000 | 2,020,000 | 22-Feb-2024 | 04-Sep-2026 |
| **Total** | **800** | **5,872,000** | — | — | — |

The final running total in each payment-method partition equals the total collected for that method, as expected from the cumulative SUM OVER calculation. Records span January 2024 through September 2026.

### 5.4 Provider claim ranking and next-claim timing

**Script:** `plsql/analytics/04_provider_claim_ranking.sql`  
**Rows selected:** 320 claim rows; provider summary returned 15 rows.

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

PRV007 had the highest aggregate claimed amount (3,449,150 RWF). PRV011 had the most claims (29). PRV002 had the highest single claim amount (249,074 RWF). PRV003 had the longest average interval between successive claims (55.3 days), while PRV001 had the shortest (27.5 days). The 320 claim rows total 40,142,165 RWF.

## 6. Evidence folder

The repository contains 11 SVG visual summaries in `screenshots/Phase_V_Screenshot_Evidence_Cyusa_Innocente/Visual_Summaries/`, covering object validation, function comparisons, workflow tests, invalid-input and rollback checks, bulk processing, caller-controlled commit and all four analytics.

The lecturer has indicated that these visual summaries are acceptable evidence for this submission. They are designed summaries based on the reported Oracle results, not original screenshots of the SQL*Plus or SQL Developer interface. The evidence pack README states this distinction.

## 7. Final status

- Required Phase V setup, package, function, procedure, analytics and test scripts are present in the GitHub repository.
- All 11 Phase V stored objects are VALID; USER_ERRORS returned no rows.
- The four function comparisons matched their independent SQL calculations.
- Workflow, invalid-input, rollback, bulk-processing and caller-commit tests completed successfully.
- All four analytics queries executed and their reported summary results have been reviewed.
- The 11 visual evidence summaries are committed to the Phase V evidence folder and are accepted by the lecturer, as confirmed by the student.
