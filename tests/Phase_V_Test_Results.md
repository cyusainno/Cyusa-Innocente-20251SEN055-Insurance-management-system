# Phase V — Test Results Register

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema:** `CYUSA_ADMIN`

This register records the Oracle test results confirmed during the local Phase V run.

## Test execution summary

| Test script | Coverage | Actual result | Status |
|---|---|---|---|
| `01_test_phase5_functions.sql` | Coverage cases; four independent SQL aggregate comparisons; invalid member/enrollment and reversed date-range inputs | Both invalid-input messages were observed: reversed date range rejected with `-20121`; unknown enrollment rejected with `-20113`. All four numeric comparisons matched: member contributions 27,000 RWF; member claim count 1; claim service quantity 5; provider claim total 3,442,462 RWF. | Passed |
| `02_test_phase5_workflows.sql` | Contribution insert; claim header and service-line submission; claim review; claim payment; bulk expiry workflow; caller savepoint rollback | PL/SQL test block completed successfully. Its assertions cover each workflow and raise an application error on failure. The calling session then rolled back to the test savepoint. | Passed; test changes rolled back |
| `03_test_phase5_invalid_and_rollback.sql` | Invalid contribution, invalid claim transitions, pending enrollment, duplicate service line and atomic claim rollback | PL/SQL test block completed successfully; invalid-input and unchanged-row-count assertions did not raise errors. `ROLLBACK TO sp_phase5_invalid_test` completed. | Passed; test changes rolled back |
| `04_test_phase5_bulk_processing.sql` | Empty-result boundary; explicit cursor, `BULK COLLECT` and `FORALL` expiry operation | PASS: no-expired-member boundary returned zero updates. PASS: bulk expiry updated 218 members for the 2099 test date. Savepoint rollback completed. | Passed; test changes rolled back |
| `05_test_caller_commit.sql` | Caller-controlled COMMIT and temporary contribution cleanup | PASS message confirmed that the temporary contribution was removed and cleanup committed; PL/SQL block completed successfully. | Passed |
| `99_verify_compilation.sql` | Package specification/body, four functions and five procedures | `USER_OBJECTS` grouped status: 11 VALID. `USER_ERRORS`: no rows selected. | Passed |

## Analytics execution and interpretation

| Script | Rows returned | Verified result |
|---|---:|---|
| `01_district_active_member_ranking.sql` | 12 | Kicukiro ranked first with 26 active members. Bugesera and Nyagatare tied at rank 2 with 23 each. |
| `02_monthly_contribution_comparison.sql` | 91 | Bank: 2,040,000 RWF across 31 months; Cash: 1,812,000 RWF across 29 months; Mobile Money: 2,020,000 RWF across 31 months. Mobile Money had the highest monthly peak (207,000 RWF) and most month-to-month increases (16). Total: 5,872,000 RWF. |
| `03_running_contribution_total.sql` | 800 | Bank: 280 contributions / 2,040,000 RWF; Cash: 254 / 1,812,000 RWF; Mobile Money: 266 / 2,020,000 RWF. Each final running total equals its payment-method total. |
| `04_provider_claim_ranking.sql` | 320 claim rows; 15 provider summary rows | PRV007 led total claimed value at 3,449,150 RWF (24 claims); PRV011 had the most claims (29); PRV002 had the highest individual claim (249,074 RWF); PRV003 had the longest average interval (55.3 days); PRV001 had the shortest (27.5 days). Total claimed value: 40,142,165 RWF. |

### Four function result comparisons

All four independent SQL calculations matched the corresponding function outputs:

| Function | Test record | Expected | Actual | Result |
|---|---|---:|---:|---|
| `FN_MEMBER_CONTRIBUTION_TOTAL` | MBR00001 | 27,000 RWF | 27,000 RWF | Match |
| `FN_MEMBER_CLAIM_COUNT` | MBR00003 | 1 | 1 | Match |
| `FN_CLAIM_SERVICE_QUANTITY_TOTAL` | CLM00005 | 5 | 5 | Match |
| `FN_PROVIDER_CLAIM_TOTAL` | PRV011 | 3,442,462 RWF | 3,442,462 RWF | Match |

The coverage test script also includes checks for paid coverage, the final valid coverage date, a date after coverage expiry, and a pending enrollment. The two invalid-input checks described above were observed in SQL*Plus output.

## Evidence submitted

The Phase V visual evidence pack is committed under:

`screenshots/Phase_V_Screenshot_Evidence_Cyusa_Innocente/Visual_Summaries/`

It contains 11 SVG summaries covering object validation, function comparisons, successful workflows, invalid-input and rollback checks, bulk processing, caller-controlled commit, and all four analytics. The lecturer has indicated that these visual summaries are acceptable evidence for this submission.

For transparency, the SVGs are designed summaries of the Oracle results supplied during testing, not raw screenshots of the SQL*Plus interface. Their values are documented in this register and in `Phase_V_Execution_Log.md`.
