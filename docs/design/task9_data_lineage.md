# Phase IV — Task 9 Normalized Data Loading and Data Lineage

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`

## Loading approach

The original raw CSV was loaded into `STG_MUTUELLE_RAW` (501 rows), cleaned into `STG_MUTUELLE_CLEAN` (500 unique member rows), and preserved unchanged.

The 11 prepared normalized CSVs in `data/normalized/` were imported into temporary all-text `IMP_*` tables using SQL*Loader. The final Oracle tables were then populated using `INSERT INTO ... SELECT` statements from those import tables. All date and numeric conversions are performed during these inserts.

This provides an auditable staging-to-final load while retaining the original text values during CSV import.

## Parent-first insert order

1. `DISTRICTS`
2. `HOUSEHOLDS`
3. `MEMBERS`
4. `PROVIDERS`
5. `SERVICES`
6. `ENROLLMENTS`
7. `CONTRIBUTIONS`
8. `CLAIMS`
9. `CLAIM_SERVICES`
10. `MEMBER_LANGUAGES`
11. `MEMBER_ACCESSIBILITY_NEEDS`

The order ensures referenced parent rows are present before child rows are inserted. The foreign-key constraints remain enabled during loading.

## Expected row counts

| Final table | Source file | Expected rows |
|---|---|---:|
| DISTRICTS | `districts.csv` | 12 |
| HOUSEHOLDS | `households.csv` | 250 |
| MEMBERS | `members.csv` | 500 |
| PROVIDERS | `providers.csv` | 15 |
| ENROLLMENTS | `enrollments.csv` | 500 |
| CONTRIBUTIONS | `contributions.csv` | 800 |
| CLAIMS | `claims.csv` | 320 |
| SERVICES | `services.csv` | 6 |
| CLAIM_SERVICES | `claim_services.csv` | 478 |
| MEMBER_LANGUAGES | `member_languages.csv` | 732 |
| MEMBER_ACCESSIBILITY_NEEDS | `member_accessibility_needs.csv` | 378 |

These are the row counts of the committed normalized CSVs and must be confirmed from the SQL*Loader logs and database count queries.

## Data lineage and supplemental attributes

The 25-column raw file does not carry every attribute used by the final normalized dataset. The prepared normalized teaching dataset supplies additional values and event-level identifiers for the final schema. In particular:

- `MEMBERS.member_status` is present in the normalized members CSV but not the raw CSV.
- `PROVIDERS.provider_type` is present in the normalized providers CSV but not the raw CSV.
- `CONTRIBUTIONS.contribution_id` and the prepared 800 payment-event rows are not represented as such in the raw 25-column file.
- `CLAIMS` includes prepared claim identifiers and provider IDs; it is a normalized teaching dataset, not a one-to-one conversion of only the 229 nonblank raw claim observations.
- `SERVICES` is a prepared reference catalogue.
- `CLAIM_SERVICES.quantity` is supplemental and not a source column in the raw CSV.
- `MEMBER_LANGUAGES` and `MEMBER_ACCESSIBILITY_NEEDS` are the normalized one-value-per-row forms of the source's semicolon-separated attributes.

These supplemental values are not misrepresented as directly imported from the 25-column raw source. The Task 9 audit table records this lineage by target table.

## Integrity checks completed on normalized CSV files before load

A read-only check of the committed CSV files confirmed:
- Expected row counts listed above.
- No duplicate complete rows.
- No duplicate primary or composite keys.
- No missing parent references across the 11 normalized datasets.
- Values fit the final table CHECK domains and data types.

The actual Oracle inserts still need successful execution and database-side validation.

## Supporting scripts

- `database/dml/07_create_import_tables.sql`
- `database/dml/07_load_tables.sql`
- `database/dml/07_*.ctl` (one SQL*Loader control file per normalized CSV)
- `database/dml/06_clean.sql` (previous cleaning stage)
