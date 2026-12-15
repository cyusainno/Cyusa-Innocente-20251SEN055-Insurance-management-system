# Phase IV — Task 10: Final Validation and Testing Report

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`

## 1. Validation scope

Task 10 requires:
1. Compare row counts between staging and final tables and explain any difference.
2. Confirm no child row is missing its parent.
3. Confirm all constraints remain ENABLED and VALIDATED.
4. Test with joins, GROUP BY and subqueries.
5. Demonstrate that the main tables contain the required 100–500+ rows where applicable.

The read-only execution script is `database/tests/10_validation.sql`. Additional join, aggregate, subquery and view queries are in `queries/14_task10_validation_queries.sql`.

## 2. Expected row counts and row-count reconciliation

### Raw-to-clean member reconciliation

| Stage / table | Expected rows | Explanation |
|---|---:|---|
| STG_MUTUELLE_RAW | 501 | All original source rows loaded as text |
| STG_MUTUELLE_CLEAN | 500 | One exact duplicate removed; columns trimmed and converted to typed values |
| MEMBERS | 500 | One row per distinct member; matches cleaned member population |

The difference between raw staging and cleaned members is one row, explained by the deliberate exact duplicate. The raw source table was preserved without updates/deletes.

### Normalized import-to-final reconciliation

Each prepared normalized CSV was loaded into its corresponding all-text `IMP_*` table. The final target table is expected to contain the same number of records as its import table.

| Final table | Import table | Expected rows |
|---|---|---:|
| DISTRICTS | IMP_DISTRICTS | 12 |
| HOUSEHOLDS | IMP_HOUSEHOLDS | 250 |
| MEMBERS | IMP_MEMBERS | 500 |
| PROVIDERS | IMP_PROVIDERS | 15 |
| ENROLLMENTS | IMP_ENROLLMENTS | 500 |
| CONTRIBUTIONS | IMP_CONTRIBUTIONS | 800 |
| CLAIMS | IMP_CLAIMS | 320 |
| SERVICES | IMP_SERVICES | 6 |
| CLAIM_SERVICES | IMP_CLAIM_SERVICES | 478 |
| MEMBER_LANGUAGES | IMP_MEMBER_LANGUAGES | 732 |
| MEMBER_ACCESSIBILITY_NEEDS | IMP_MEMBER_ACCESSIBILITY_NEEDS | 378 |
| **Total across 11 normalized tables** | | **3,991** |

This 3,991 total represents rows across 11 different normalized relations; it is not a count of distinct people. The normalized CSV set includes split repeating-group relations and prepared supplemental teaching data, as documented in `task9_data_lineage.md`. Therefore the correct row-count proof is import-table-to-corresponding-final-table, not a direct comparison of all 3,991 rows to the 501-row raw file.

## 3. Foreign-key integrity / orphan checks

The validation script checks all 11 foreign-key relationships:
- HOUSEHOLDS → DISTRICTS
- MEMBERS → HOUSEHOLDS
- PROVIDERS → DISTRICTS (only non-NULL provider district references)
- ENROLLMENTS → MEMBERS
- CONTRIBUTIONS → ENROLLMENTS
- CLAIMS → ENROLLMENTS
- CLAIMS → PROVIDERS
- CLAIM_SERVICES → CLAIMS
- CLAIM_SERVICES → SERVICES
- MEMBER_LANGUAGES → MEMBERS
- MEMBER_ACCESSIBILITY_NEEDS → MEMBERS

Expected orphan count for every relationship: **0**.

## 4. Constraint validation

The script queries Oracle `USER_CONSTRAINTS` for all 11 final tables. Required status:
- `STATUS = ENABLED`
- `VALIDATED = VALIDATED`

It returns both a grouped summary and the full named constraint list.

## 4A. Read-only view constraint note

Oracle lists the `WITH READ ONLY` protection on `VW_ACTIVE_MEMBERS_READONLY` in `USER_CONSTRAINTS` as a view constraint of type `O`. Oracle's data dictionary defines type `O` as a read-only view constraint. This is not one of the relational table constraints on the 11 project tables. It is expected to appear as ENABLED / NOT VALIDATED in the schema-wide constraint query because view constraints are not enforced in the same manner as base-table constraints.

For Task 10 table-integrity validation, the constraint checks are therefore scoped to the 11 project tables. The verified output reports 85 project-table constraints, all ENABLED and VALIDATED, with zero project-table constraint issues. The read-only view remains protected by its `WITH READ ONLY` clause.

## 5. SQL test coverage

The validation script and companion query file demonstrate:
- Multi-table JOIN across MEMBERS, HOUSEHOLDS, DISTRICTS and ENROLLMENTS.
- JOIN across CLAIMS, ENROLLMENTS, MEMBERS and PROVIDERS.
- GROUP BY member counts and average age by district/province.
- GROUP BY claim counts, total claimed amounts and average amounts by claim status.
- Scalar subquery selecting members above the overall average age.
- Correlated EXISTS subquery selecting enrollments with contribution events.
- Querying all three project views: the member coverage report, claims summary and protected active-members view.
- Index status and tablespace verification.

The main population tables contain 250 households, 500 members, 500 enrollments, 800 contributions and 320 claims.

## 6. Execution evidence still required

The expected counts above are design/load targets. They become verified Task 10 results only after the user executes `database/tests/10_validation.sql` in the local Oracle PDB and captures:
- all 11 import-to-final count comparisons showing PASS / difference 0;
- 11 orphan checks showing 0;
- constraint summary and detailed status showing ENABLED / VALIDATED;
- join, GROUP BY and subquery results;
- three valid project views;
- final validation summary.

Do not state Task 10 is complete until the live Oracle output has been reviewed.
