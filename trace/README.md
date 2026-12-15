# Phase VI — SQL Trace and TKPROF

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema:** `CYUSA_ADMIN`

## Capture two independent trace files

Use two separate SQL*Plus windows, each connected to the assigned PDB. Run one script per window so the two SQL Trace files are unambiguous.

**Window A**
1. Run `@trace/01_trace_transaction_a.sql`.
2. Copy the returned `Default Trace File` path.

**Window B**
1. Run `@trace/02_trace_transaction_b.sql`.
2. Copy the returned `Default Trace File` path.

The scripts set a distinct `TRACEFILE_IDENTIFIER`, enable SQL Trace for the session, execute a representative workload, disable tracing and display the trace path. If a script stops before the disable command, run `ALTER SESSION SET SQL_TRACE = FALSE;` before continuing.

## Format the trace files

Run TKPROF on the database host (the computer where Oracle XE writes the trace files). From PowerShell, use the exact trace paths returned by the scripts:

```powershell
where.exe tkprof
tkprof "FULL_PATH_TO_TRANSACTION_A.trc" "FULL_REPOSITORY_PATH\trace\phase6_transaction_a.prf" sys=no sort=exeela,fchela
tkprof "FULL_PATH_TO_TRANSACTION_B.trc" "FULL_REPOSITORY_PATH\trace\phase6_transaction_b.prf" sys=no sort=exeela,fchela
```

Replace the placeholders with the actual paths. Do not invent trace paths. Commit both generated `.prf` files to this folder after reviewing them.

## Completed comparison

The measured comparison is recorded in [phase6_tkprof_comparison.md](phase6_tkprof_comparison.md). It includes parse, execute and fetch counts, CPU/elapsed time, disk reads, query/current buffer gets, rows processed, interpretation and limitations. Both formatted TKPROF reports, `phase6_transaction_a.prf` and `phase6_transaction_b.prf`, have been committed to this folder on the `main` branch.
