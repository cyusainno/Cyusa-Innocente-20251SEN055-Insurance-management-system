# Phase IV — Task 8: Data Cleaning Report

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`

## 1. Source and preservation

The source file is `data/raw/mutuelle_raw_synthetic.csv`. It contains 501 data rows and 25 columns. SQL*Loader imported all 501 rows into `STG_MUTUELLE_RAW`, with all source fields stored as text.

The raw staging table is preserved. Cleaning is performed into a separate typed work table named `STG_MUTUELLE_CLEAN`; no rows are updated or deleted in `STG_MUTUELLE_RAW`.

## 2. Observed data-quality findings

The committed raw CSV was inspected before writing the cleaning rules.

| Finding | Observed count |
|---|---:|
| Raw data rows | 501 |
| Exact duplicate excess rows | 1 |
| Distinct member IDs | 500 |
| Distinct district labels before standardization | 14 |
| Noncanonical district labels to merge | 2 |
| Gasabo district/province mismatch | 1 |
| Contribution amount written as words | 1 |
| Rows with leading/trailing whitespace | 0 |
| Other invalid numeric values | 0 |
| Malformed nonblank date strings | 0 |

The duplicate is a repeated complete record for `MBR00001`. The two district labels requiring consolidation are `GASABO` and `Gasabo District`; both are standardized to `Gasabo`.

One record uses `GASABO` with province `Western`. Since Gasabo is associated with Kigali in the project's district reference data, the cleaned record's province is corrected to `Kigali`. This correction is recorded separately from the district spelling consolidation.

One contribution amount, for member `MBR00034`, contains the literal `five thousand`. It is converted to numeric `5000` RWF.

## 3. District label frequencies in the raw source

| Raw district label | Rows |
|---|---:|
| Bugesera | 46 |
| Gasabo | 33 |
| GASABO | 1 |
| Gasabo District | 1 |
| Gicumbi | 46 |
| Huye | 46 |
| Kicukiro | 54 |
| Muhanga | 40 |
| Musanze | 30 |
| Nyagatare | 55 |
| Nyarugenge | 32 |
| Rubavu | 38 |
| Rusizi | 37 |
| Rwamagana | 42 |
| **Total** | **501** |

After standardization, the clean work table contains the 12 canonical district names.

## 4. Cleaning actions and row counts

The following are the expected source-derived counts. The execution of `database/dml/06_clean.sql` records the runtime counts in `DATA_CLEANING_AUDIT`.

| Cleaning action | Rows / values affected | Treatment |
|---|---:|---|
| Exact duplicate removal | 1 row | Retain one copy of the complete `MBR00001` record |
| District label standardization | 2 rows | `GASABO` and `Gasabo District` → `Gasabo` |
| Province correction | 1 row | Gasabo / Western → Gasabo / Kigali |
| Contribution text correction | 1 row | `five thousand` → numeric 5000 RWF |
| Outer-whitespace rows | 0 rows | No source rows contained outer whitespace; text fields are still trimmed on insertion |
| Household size conversion | 501 values | VARCHAR2 → NUMBER |
| Age conversion | 501 values | VARCHAR2 → NUMBER |
| Contribution amount conversion | 392 values | VARCHAR2 → NUMBER(12,2), including the corrected amount |
| Claimed amount conversion | 229 values | VARCHAR2 → NUMBER(12,2) |
| Start-date conversion | 500 values | ISO text → DATE |
| End-date conversion | 501 values | ISO text → DATE |
| Payment-date conversion | 392 values | ISO text → DATE |
| Claim-date conversion | 229 values | ISO text → DATE |

The blank dates are retained as NULL, rather than having dates invented:

| Date column | Blank source rows |
|---|---:|
| `start_date` | 1 |
| `end_date` | 0 |
| `payment_date` | 109 |
| `claim_date` | 272 |

These blank values are expected for optional or inapplicable dates. They are not malformed date strings.

## 5. Cleaned work-table design

`STG_MUTUELLE_CLEAN` contains the same 25 logical source attributes, but values have been trimmed and converted to appropriate Oracle types:

- `household_size`, `age_years`, `contribution_amount`, and `claimed_amount_rwf` use NUMBER types.
- `start_date`, `end_date`, `payment_date`, and `claim_date` use DATE types.
- Identifiers and descriptive attributes remain VARCHAR2.
- Semicolon-separated `services`, `languages`, and `accessibility_needs` are retained in the clean work table and will be split into normalized rows during Task 9.

## 6. Expected row-count outcome

| Table | Expected rows |
|---|---:|
| `STG_MUTUELLE_RAW` | 501 |
| `STG_MUTUELLE_CLEAN` | 500 |
| Distinct `member_id` values in clean table | 500 |

The cleaning script creates `DATA_CLEANING_AUDIT`, which stores each action name, affected row/value count, explanatory details and execution timestamp. The audit table is the runtime record of the cleaning process.

## 7. Data-lineage notes for Task 9

The raw CSV does not contain `member_status` or `provider_type`; the final schema defaults these to `Active` and `Unclassified`, respectively.

The raw CSV does not contain service quantity. Any `CLAIM_SERVICES.quantity` value inserted during Task 9 must be documented as a project derivation rule, not represented as a directly sourced CSV value.
