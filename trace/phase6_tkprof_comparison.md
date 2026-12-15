# Phase VI — TKPROF Performance Comparison

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Oracle:** 21c XE

## Trace workloads

- **Transaction A:** Member profile and coverage lookup, followed by contribution history for `MBR00001`.
- **Transaction B:** Claim aggregation by provider/status, followed by service utilisation aggregation by provider.

Both workloads were traced in separate SQL*Plus sessions and formatted using TKPROF with `sys=no sort=exeela,fchela`.

## Measured overall totals

Values below are transcribed from the two TKPROF sections titled `OVERALL TOTALS FOR ALL NON-RECURSIVE STATEMENTS`.

| Metric | Transaction A — Member lookup | Transaction B — Provider aggregation |
|---|---:|---:|
| Parse calls | 3 | 3 |
| Execute calls | 3 | 3 |
| Fetch calls | 4 | 12 |
| **Total calls** | **10** | **18** |
| CPU time (seconds) | 0.02 | 0.05 |
| Elapsed time (seconds) | 0.01 | 0.05 |
| Disk reads | 0 | 0 |
| Query buffer gets | 38 | 44 |
| Current gets | 0 | 5 |
| Rows processed | 4 | 150 |

## Comparison and interpretation

### Parse, execute and fetch

Both transactions performed three parse calls and three execute calls. Transaction B made 12 fetch calls compared with four for Transaction A. The difference is consistent with the returned row volume: Transaction A processed four rows, while Transaction B processed 150 rows across its aggregate result sets.

### CPU and elapsed time

Transaction B consumed 0.05 seconds of CPU and elapsed time, compared with 0.02 seconds CPU and 0.01 seconds elapsed for Transaction A. In this captured run, Transaction B used 2.5 times the CPU and five times the elapsed time. The absolute times are still small, and a single short trace is not enough to establish a general workload trend.

### Disk reads and buffer gets

Both transactions recorded zero physical disk reads. Transaction A used 38 query buffer gets and no current gets. Transaction B used 44 query buffer gets and five current gets. The measured buffer activity is low for both workloads; Transaction B was slightly higher, in line with its larger aggregation and result set.

### Performance decision

The measurements do not justify adding an index or changing join order at this stage. Both workloads completed with zero physical disk reads and low logical buffer activity. The sensible next steps are to retain the existing primary-key and foreign-key indexes, keep selective predicates on member/provider identifiers, and have an application fetch only the rows it needs when displaying large result sets.

For Transaction B, returning 150 rows and performing 12 fetch calls is not inherently a problem for this capstone data volume. If the dataset grows or the report becomes interactive, consider pagination or a narrower date/provider filter, then trace the revised query and compare the results again. Any index recommendation should be based on a larger representative dataset and an execution plan showing a measurable benefit.

## Limitations

- These are single captured runs on the local Oracle 21c XE environment.
- The workloads are different by design: one is a selective member lookup, the other performs provider/status and service aggregations.
- The times are small and can vary due to cache state, host activity and trace overhead.
- The TKPROF comparison describes the observed capstone test run; it is not a general benchmark of the CBHI system.

## Evidence files

- Raw SQL Trace A: `xe_ora_1840_CBHI_P6_TX_A.trc`
- Raw SQL Trace B: `xe_ora_14604_CBHI_P6_TX_B.trc`
- TKPROF A: `phase6_transaction_a.prf`
- TKPROF B: `phase6_transaction_b.prf`

The raw `.trc` files are created in the local Oracle diagnostic directory. The formatted `.prf` reports should be committed beside this comparison after verifying that the two files exist in the repository's local `trace/` directory.
