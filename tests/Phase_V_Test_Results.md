# Phase V — Test Results Register

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`

This register is prepared for the required Phase V evidence. The scripts have been authored, but their execution results must be captured from the student's local Oracle PDB. No test is marked PASS until the SQL*Plus or SQL Developer output has been reviewed.

| Test script | Coverage | Expected result | Actual result / evidence |
|---|---|---|---|
| `01_test_phase5_functions.sql` | Four functions; coverage date boundaries; independent aggregate comparisons; invalid IDs and date range | Function values match the comparison queries; invalid inputs raise documented errors | Pending local Oracle execution |
| `02_test_phase5_workflows.sql` | Contribution insert; claim submission; review; payment transition; bulk expiry process | Each procedure returns expected IDs/status/count; outer rollback leaves existing rows unchanged | Pending local Oracle execution |
| `03_test_phase5_invalid_and_rollback.sql` | Zero contribution; invalid state transitions; pending coverage; duplicate service line | Invalid input is rejected; failed claim leaves CLAIMS and CLAIM_SERVICES counts unchanged | Pending local Oracle execution |
| `04_test_phase5_bulk_processing.sql` | No-expired-member boundary and large expiry batch | 1900 date updates zero rows; 2099 test updates at least one eligible member; changes rolled back | Pending local Oracle execution |
| `05_test_caller_commit.sql` | Caller-controlled COMMIT and compensating cleanup | Contribution is committed, verified, removed, and cleanup committed | Pending local Oracle execution |
| `99_verify_compilation.sql` | Package, functions and procedures | All expected objects are VALID; USER_ERRORS returns no rows for Phase V objects | Pending local Oracle execution |

## Evidence required

For each run, retain SQL*Plus or SQL Developer output showing:

- Connected user `CYUSA_ADMIN`.
- Connected PDB `B_20251SEN055_CYUSA_MS_DB`.
- The test script name.
- Expected and actual values or clear PASS messages.
- No unreviewed compilation errors.

Store screenshots in `screenshots/Phase_V_Screenshot_Evidence_Cyusa_Innocente/`. Replace the pending entries in this register only after reviewing the actual output. Keep any failure output alongside the correction and successful rerun so the testing history remains auditable.
