# Phase V — Test Results Register

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema:** `CYUSA_ADMIN`

This register reflects the local Oracle outputs shared and reviewed so far. Screenshots still need to be captured and added to the evidence folder.

## Test execution summary

| Test script | Coverage | Actual result | Status |
|---|---|---|---|
| `01_test_phase5_functions.sql` | Coverage boundary checks; independent SQL aggregate comparisons for all four standalone functions; invalid member/enrollment and reversed date-range inputs | Both invalid-input PASS messages were observed; the PL/SQL block completed successfully. All four numerical comparisons matched: 27,000 RWF; 1; 5; and 3,442,462 RWF respectively. | Passed |
| `02_test_phase5_workflows.sql` | Contribution insert; claim submission and service line; claim review; claim payment; bulk expiry workflow; caller savepoint rollback | PL/SQL block completed successfully; workflow assertions are guarded by application errors; caller savepoint rollback and final cleanup prompt were observed. | Passed |
| `03_test_phase5_invalid_and_rollback.sql` | Zero contribution; invalid claim transitions; pending enrollment; duplicate service line; atomic row-count rollback | PL/SQL block completed successfully; invalid-input and unchanged-row-count assertions are guarded by application errors; `ROLLBACK TO` completed. | Passed |
| `04_test_phase5_bulk_processing.sql` | 1900 boundary case; bulk expiry processing using explicit cursor, `BULK COLLECT` and `FORALL` | PASS: zero updates for 1900; PASS: 218 members updated for 2099; PL/SQL block completed; savepoint rollback completed. | Passed |
| `05_test_caller_commit.sql` | Caller-controlled COMMIT and removal of temporary contribution | PASS message confirmed temporary contribution removal and cleanup COMMIT; PL/SQL block completed successfully. | Passed |
| `99_verify_compilation.sql` | Package, four functions and five procedures | `USER_OBJECTS` summary: 11 VALID; `USER_ERRORS`: no rows selected. | Passed |

## Analytics execution summary

| Script | SQL*Plus result | Review status |
|---|---:|---|
| `01_district_active_member_ranking.sql` | 12 rows selected | Detailed output reviewed and recorded. Kicukiro ranked first with 26 active members; Bugesera and Nyagatare tied at rank 2 with 23 each. |
| `02_monthly_contribution_comparison.sql` | 91 rows selected | Reviewed by payment method: Bank 2,040,000 RWF (31 months); Cash 1,812,000 RWF (29); Mobile Money 2,020,000 RWF (31). Mobile Money had the largest monthly peak (207,000 RWF) and most increases (16). Total across methods: 5,872,000 RWF. |
| `03_running_contribution_total.sql` | 800 rows selected | Reviewed: Bank 280 contributions / 2,040,000 RWF; Cash 254 / 1,812,000 RWF; Mobile Money 266 / 2,020,000 RWF. Final running totals equal each method's total. Data spans Jan-2024 to Sep-2026. |
| `04_provider_claim_ranking.sql` | 320 claim rows; provider summary returned 15 rows | Reviewed all providers: PRV007 leads total claimed value with 3,449,150 RWF (24 claims); PRV011 has the most claims (29); PRV002 has the highest single claim (249,074 RWF); PRV003 has the longest average interval between claims (55.3 days); PRV001 has the shortest (27.5 days). Combined claimed amount: 40,142,165 RWF. |

## Function numerical comparisons — verified

The function test script completed successfully. All four independent SQL calculations were compared with their function outputs, and every expected value matched its actual value:
- Member contribution total — **verified** for member `MBR00001`: expected 27,000 RWF; actual 27,000 RWF.
- Member claim count — **verified** for member `MBR00003`: expected 1; actual 1.
- Claim service quantity total — **verified** for claim `CLM00005`: expected 5; actual 5.
- Provider claim total — **verified** for provider `PRV011`: expected 3,442,462 RWF; actual 3,442,462 RWF.

Also retain the coverage test output and the two invalid-input PASS messages (reversed date range and unknown enrollment) in the screenshot evidence.

## Screenshot evidence still required

Capture genuine SQL*Plus or SQL Developer screenshots in `screenshots/Phase_V_Screenshot_Evidence_Cyusa_Innocente/`. Each screenshot should show the relevant script/output and the connected user/PDB where practical:
- Environment and object validity (11 VALID, no USER_ERRORS).
- Four function test outputs, including expected-versus-actual values.
- Successful workflow and rollback.
- Invalid-input and atomic rollback checks.
- Bulk boundary and 218-member update followed by rollback.
- Caller-controlled COMMIT and cleanup.
- Four analytics result sets (the detailed outputs, not only row counts).

Do not mark screenshots complete until the image files are actually captured and committed to the repository.
