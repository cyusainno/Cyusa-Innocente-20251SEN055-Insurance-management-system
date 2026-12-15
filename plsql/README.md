# Phase V — PL/SQL Development

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Santé / Community-Based Health Insurance Management System  
**Course:** INSY 8311 — Database Development with PL/SQL  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`  
**Schema owner:** `CYUSA_ADMIN`

## 1. Purpose and Phase IV foundation

Phase V adds database-side business logic to the 11 relational tables created and populated in Phase IV. It does not recreate the Phase IV tables.

The design uses the existing `MEMBERS`, `HOUSEHOLDS`, `DISTRICTS`, `PROVIDERS`, `ENROLLMENTS`, `CONTRIBUTIONS`, `CLAIMS`, `SERVICES`, `CLAIM_SERVICES`, `MEMBER_LANGUAGES` and `MEMBER_ACCESSIBILITY_NEEDS` tables. The Phase IV design already constrains membership status to `Active/Inactive`, enrollment payment status to `Paid/Pending/Waived`, claim status to `Submitted/Approved/Rejected/Paid`, and payment methods to `Bank/Cash/Mobile Money`.

The current normalized files contain 800 contribution events with IDs through `CON00800`, and 320 claims with IDs through `CLM00320`. Phase V sequences will therefore start at 801 and 321 respectively, preserving the existing identifiers.

## 2. Planned PL/SQL objects

The selected subprograms solve concrete operations on the existing CBHI tables.

### 2.1 Procedures

| Object | Business problem solved | Parameters and expected effect |
|---|---|---|
| `PR_RECORD_CONTRIBUTION` | Records a contribution event against an existing enrollment. | Enrollment, amount, method and payment date are IN; generated contribution ID is OUT. It inserts one row into `CONTRIBUTIONS`. It does not automatically change enrollment payment status because the project has no approved premium threshold or contribution-to-coverage calculation. |
| `PR_SUBMIT_CLAIM` | Submits a claim for an enrollment and records its requested service lines. | Enrollment, provider, claim date, amount and service-line collection are IN; generated claim ID is OUT. The claim header and all service lines form one atomic operation. |
| `PR_REVIEW_CLAIM` | Records a review decision on a submitted claim. | Claim ID is IN; decision is IN OUT so the routine can normalize it to the allowed title case; previous status is OUT. Only `Submitted → Approved` or `Submitted → Rejected` is allowed. |
| `PR_MARK_CLAIM_PAID` | Records that an approved claim has been paid after payout confirmation. | Claim ID is IN; previous status is OUT. Only `Approved → Paid` is allowed. This changes the claim status; it does not claim to create a bank-disbursement record because Phase IV has no payout ledger table. |
| `PR_DEACTIVATE_EXPIRED_MEMBERS` | Marks members inactive when their only enrollment has passed its coverage end date. | As-of date is IN; number of changed members is OUT. It uses an explicit cursor, `BULK COLLECT` in batches and `FORALL` for updates. The end date itself remains a covered date; deactivation applies only when `end_date < p_as_of_date`. |

### 2.2 Functions

| Object | Business question answered | Return value / use |
|---|---|---|
| `PKG_CBHI_RULES.FN_IS_COVERAGE_ACTIVE` | Was this enrollment paid or waived and within its coverage dates on a specified date? | Returns 1 for active coverage and 0 otherwise. Used by claim submission and by tests. A missing enrollment raises a clear application error rather than being treated as inactive. |
| `FN_MEMBER_CONTRIBUTION_TOTAL` | How much contribution has been recorded for a member in a selected date range? | Returns the sum in RWF; returns zero when no contribution exists. |
| `FN_MEMBER_CLAIM_COUNT` | How many claims are associated with a member's enrollment? | Returns the claim count. |
| `FN_CLAIM_SERVICE_QUANTITY_TOTAL` | What total service quantity is recorded across a claim's service lines? | Returns the sum of quantities; returns zero when the claim has no service lines. |
| `FN_PROVIDER_CLAIM_TOTAL` | What value of claims has been submitted to a provider during a selected date range? | Returns the sum of claim amounts in RWF; returns zero when no claims exist. |

### 2.3 Package and visibility

`PKG_CBHI_RULES` groups reusable enrollment-eligibility logic and the PL/SQL service-line collection type used by claim submission. Its specification exposes the coverage-check function and the service-line type required by the claim procedure. Its body keeps the enrollment-existence assertion private so callers cannot bypass or depend on an internal implementation detail.

The public interface is deliberately small. Contribution totals, claim counts and service-quantity totals remain standalone functions because they are independent reporting lookups. Data-changing workflows remain standalone procedures so each can be executed and tested separately.

## 3. Answers to the design questions

### 1. Which business problem does each procedure and function solve, and why should that logic live in the database rather than in the application?

The procedures record contribution events, submit claims with service lines, review claims, confirm claim payment and deactivate expired memberships. The functions validate coverage, total contribution events, count claims and total claim service quantities.

These operations belong close to the data because they enforce rules across related rows, use the existing primary and foreign keys, and can be called consistently by any future application or reporting interface. For example, claim submission must check the enrollment dates and payment state and insert a claim with its service lines as one operation. Implementing that validation only in a user interface would allow another application or direct SQL session to bypass it.

### 2. How will your code keep working if the data type or size of a column changes later?

Subprogram parameters and local variables will use the table's `%TYPE` attributes, such as `ENROLLMENTS.ENROLLMENT_ID%TYPE` and `CLAIMS.CLAIMED_AMOUNT_RWF%TYPE`. Where a complete row is needed, code will use `%ROWTYPE`. This avoids repeating the current `VARCHAR2` sizes or numeric precision in multiple declarations. The service-line collection fields will also derive their types from `CLAIM_SERVICES` columns.

### 3. Which values in your code might change in the future, and how will you avoid writing them directly into the code?

The as-of date, payment date, claim date, amounts, IDs, provider, decision and requested services are supplied as parameters rather than relying on hidden assumptions. Generated numeric identifiers use Oracle sequences; the established `CON` and `CLM` prefixes are centralized in the ID-generation routines. The batch-fetch size is declared once as a named constant rather than repeated throughout the cursor loop.

Allowed statuses and payment methods must match the existing Phase IV CHECK constraints. They will be validated in one place in the PL/SQL logic and kept consistent with those constraints. A change to an allowed domain must be made deliberately in both the table constraint and the relevant PL/SQL validation.

### 4. Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?

The code will handle expected Oracle exceptions including `NO_DATA_FOUND`, `DUP_VAL_ON_INDEX`, `VALUE_ERROR`, `INVALID_NUMBER` where applicable, and `TOO_MANY_ROWS` where a lookup expects one row. Constraint failures such as `ORA-02291` (missing parent), `ORA-02290` (CHECK violation) and `ORA-00001` (duplicate key) will be translated to concise messages explaining which enrollment, provider, service, claim or contribution rule failed. User-defined errors in the `-20000` range will distinguish invalid amounts, missing records, inactive coverage and invalid claim transitions. Unexpected errors will be re-raised with the operation name and original SQL error text so technical detail is not lost.

Every public standalone subprogram and every public package subprogram will have an `EXCEPTION` section. The package's private helper will also handle and report its expected lookup failure.

### 5. Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?

The procedures will not issue `COMMIT` on success. The calling program or SQL*Plus test controls the transaction boundary so several related operations can be accepted together or rolled back together. `PR_SUBMIT_CLAIM` will establish a savepoint before inserting the claim header and service lines; if any line fails, it rolls back to that savepoint so no partial claim remains. The bulk deactivation procedure will also use a savepoint so a failed batch is not partly applied. Tests will show both successful commit and explicit rollback behaviour.

### 6. What does each window-function result tell you about your business, and what decision could someone make from it?

Four read-only analytics are planned:

1. **District member ranking:** ranks districts by active member population. Managers can identify districts with lower member reach and investigate enrollment outreach.
2. **Monthly contributions by payment method:** uses `LAG` to compare each month's total with the previous month for the same payment method. Finance staff can identify material changes in collection patterns.
3. **Running contribution total:** uses a cumulative `SUM OVER` partitioned by payment method and ordered by payment date and contribution ID. Finance staff can track accumulated collections during a period.
4. **Provider claim ranking and next-claim timing:** ranks claim amounts per provider and uses `LEAD` to show the next claim date for that provider. Reviewers can identify high-value claims and examine claim frequency.

These are analysis queries only; they do not modify project data.

### 7. How will you prove that every object you created compiled without errors?

After running scripts in numbered order, the verification script will query `USER_OBJECTS` and `USER_ERRORS` for all Phase V procedures, functions and package objects. The expected result is that every object is `VALID` and that `USER_ERRORS` returns no rows for the Phase V objects. The test evidence will also show `SHOW ERRORS` output where appropriate and the active PDB name.

### 8. What naming convention will you use for procedures, functions, packages, cursors, exceptions, parameters and variables, and why does a convention matter?

| Object | Convention | Example |
|---|---|---|
| Standalone procedures | `pr_<verb>_<noun>` | `pr_record_contribution` |
| Standalone functions | `fn_<noun_or_question>` | `fn_member_claim_count` |
| Packages | `pkg_<domain>_<purpose>` | `pkg_cbhi_rules` |
| Explicit cursors | `c_<purpose>` | `c_expired_members` |
| Exceptions | `e_<condition>` | `e_invalid_claim_transition` |
| IN parameters | `p_<name>` | `p_enrollment_id` |
| OUT parameters | `p_<name>` | `p_claim_id` |
| Local variables | `v_<name>` | `v_previous_status` |
| Constants | `c_<name>` | `c_batch_limit` |
| Sequences | `seq_<entity>_id` | `seq_cbhi_claim_id` |

Consistent names make object purpose and parameter direction obvious, simplify testing, and reduce ambiguity when reading SQL and PL/SQL together.

## 4. Business-rule assumptions and safeguards

The following are implementation rules for this capstone dataset, not claims about every operational rule of Rwanda's national CBHI programme:

- A claim may be submitted only when its enrollment is within its start/end dates and its payment status is `Paid` or `Waived`.
- A claim begins with status `Submitted`; review changes it to `Approved` or `Rejected`; payment confirmation changes `Approved` to `Paid`.
- A member's single enrollment is expired only when its `end_date` is earlier than the supplied as-of date.
- Contributions are stored as individual payment events. The procedure will not infer that an enrollment is fully paid from a contribution amount because no required premium/threshold is defined in the Phase IV schema.
- Claim payout confirmation changes the claim status only. Phase IV does not contain a separate payment-disbursement ledger.
- The existing dataset includes supplemental teaching records. Procedures will validate new operations against the Phase IV constraints and will not rewrite historical rows to make them conform to new workflow assumptions.

## 5. Transaction and testing plan

Every procedure and function will receive a test script or a clearly identified test section. Test coverage will include:

- Normal inputs that should succeed.
- Boundary cases such as a claim on the first or last coverage date, a coverage date immediately outside the period, zero amount, and a batch with no expired members.
- Invalid inputs such as unknown enrollment/member/provider/service IDs, invalid payment method, invalid claim decision, duplicate service line and invalid status transition.
- Expected result versus actual result recorded in the test output.
- A transaction-failure test that causes a claim service-line insert to fail after the claim header and an earlier service line have been inserted; the savepoint rollback must leave neither the claim nor its service lines in the tables.
- A separate caller-controlled `ROLLBACK` test proving that a successful procedure call can still be undone by the calling transaction.

The tests will use controlled dates and existing IDs confirmed in the Phase IV dataset. Any test that performs DML will finish with an explicit `ROLLBACK` unless it is a deliberate setup step.

## 6. Execution order

1. `plsql/setup/00_verify_environment.sql`
2. `plsql/setup/01_create_sequences.sql`
3. `plsql/packages/01_pkg_cbhi_rules.pks.sql`
4. `plsql/packages/02_pkg_cbhi_rules.pkb.sql`
5. Numbered standalone function scripts in `plsql/functions/`
6. Numbered procedure scripts in `plsql/procedures/`
7. Window queries in `plsql/analytics/`
8. Test scripts in `tests/`, followed by `tests/99_verify_compilation.sql`

Every SQL/PLSQL script will begin with the identity header required by the Phase V brief: student name, student ID, group and project name. Code comments will explain non-obvious business rules, transaction boundaries and bulk-processing steps.

