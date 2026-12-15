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

## Exact sequence values captured

| Sequence | Increment | LAST_NUMBER reported by Oracle | Next generated identifier |
|---|---:|---:|---|
| `SEQ_CBHI_CLAIM_ID` | 1 | 321 | `CLM00321` |
| `SEQ_CBHI_CONTRIBUTION_ID` | 1 | 801 | `CON00801` |

Oracle reports `LAST_NUMBER` as the next sequence value for these NOCACHE sequences, not as the last identifier already used.

## Remaining execution record

Continue appending results here after each local run. Record the command, relevant SQL*Plus output, expected result, actual result, and whether a screenshot has been captured. Do not mark a procedure, function, package, analytics query or test as passed until its actual Oracle output is reviewed.

Pending next:
- Five procedures
- Four window-function analytics scripts
- Functional, invalid-input, rollback, bulk-processing and compilation tests
- Screenshots showing `B_20251SEN055_CYUSA_MS_DB`
