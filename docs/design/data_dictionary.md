# Phase IV — Physical Data Dictionary and Design Justification
## Mutuelle de Santé / Community-Based Health Insurance Management System

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**PDB:** `B_20251SEN055_CYUSA_MS_DB`

This is the physical Oracle design that Phase IV DDL must implement. It extends the Phase II logical dictionary with Oracle types, sizes, nullability, named constraints, defaults, delete actions and a reason for every column. The physical ERD source is `erd.dot`; its rendered image is `erd.png`.

## 1. Design conventions and assumptions

- Oracle identifiers are uppercase in the database; scripts and constraint names use lowercase naming prefixes as required by the brief.
- All project tables are created in `MS_DATA`; all explicitly-created indexes are stored in `MS_IDX`; the admin user's temporary tablespace remains `MS_TEMP`.
- Existing source identifiers are alphanumeric (for example `MBR00001`, `HH0001`, `ENR00001`, `PRV001`, `CLM00005`, `SV01`). They are retained as `VARCHAR2` keys rather than converted to numbers, preserving the source identifiers and avoiding artificial ID remapping.
- The raw CSV contains 501 rows, including one exact duplicate. The expected deduplicated member population is 500.
- Source observations used to choose checks and sizes: residence type Urban/Rural; sex Female/Male; relationship Head/Child/Other/Spouse; payment status Paid/Pending/Waived; payment method Bank/Cash/Mobile Money; claim status Approved/Rejected/Submitted/Paid; provider names up to 18 characters; household sizes 1–7; age values 1–85; contribution amounts 3,000–15,000 RWF apart from the literal `five thousand`.
- District labels `Gasabo`, `GASABO`, and `Gasabo District` are standardized to `Gasabo`; the district lookup contains 12 standard districts.
- The raw CSV has one blank enrollment `start_date`. The physical column is therefore nullable to preserve the source fact without inventing a date. The date-order CHECK applies whenever both dates are present.
- The raw CSV does not contain `member_status` or `provider_type`. `MEMBERS.member_status` is an operational field defaulting to `Active`; `PROVIDERS.provider_type` defaults to `Unclassified` until verified classification is available. The teaching normalized CSV contains values for these fields, but they are not represented as sourced raw attributes.
- The raw CSV does not contain service quantity. `CLAIM_SERVICES.quantity` is retained as a project design attribute; the loading/cleaning log must identify the assignment or derivation rule used. Do not describe it as a value directly supplied in the raw CSV.
- The one nonnumeric contribution literal `five thousand` is normalized to 5000 RWF during cleaning and recorded in the cleaning log. Other nonnumeric values must be rejected to a review/reject log rather than silently coerced.
- A child foreign key is nullable only where explicitly shown below. In particular, `PROVIDERS.district_id` is nullable to support the chosen `ON DELETE SET NULL` action. All other foreign keys are NOT NULL.

## 2. Physical table purposes, 3NF and key decisions

| Table | Purpose | 3NF / why the table exists | Primary-key choice and unique rules |
|---|---|---|---|
| DISTRICTS | Standard district and province reference data. | Keeps district name and province facts in one row instead of repeating them in households and providers. | Preserve source-like district code as PK; `district_name` is unique after standardization. |
| HOUSEHOLDS | Registered household, location and household characteristics. | Separates household facts from individual member facts; multiple members share one household row. | Preserve `household_id` as PK. |
| MEMBERS | Individual Mutuelle members and operational membership status. | Stores attributes that describe one member; household, enrollment, language and accessibility facts are represented by related relations. | Preserve `member_id` as PK. |
| PROVIDERS | Healthcare facilities and optional district classification. | Provider identity/type is stored once and referenced by claims; district facts stay in DISTRICTS. | Preserve `provider_id` as PK; provider name is unique and also protected case-insensitively by a function-based unique index. |
| ENROLLMENTS | Coverage period and payment status for one member. | Enrollment facts are separated from member profile facts and financial/claim event records. | `enrollment_id` is PK; `member_id` is a required FK and UNIQUE to enforce at most one enrollment per member. |
| CONTRIBUTIONS | Contribution/payment events. | Each payment is a separate event dependent on its contribution ID and associated with one enrollment. | Preserve `contribution_id` as PK; repeated payments per enrollment are allowed. |
| CLAIMS | Healthcare claims submitted against an enrollment by a provider. | Claim events are distinct from member/enrollment descriptive attributes. | Preserve `claim_id` as PK. |
| SERVICES | Controlled service catalogue. | Service name is stored once and referenced through the claim-service junction. | Preserve `service_id` as PK; `service_name` is unique. |
| CLAIM_SERVICES | Services and quantities recorded against claims. | Resolves CLAIMS↔SERVICES many-to-many; quantity depends on the complete claim/service pair. | Composite PK `(claim_id, service_id)` prevents duplicate service association within a claim. |
| MEMBER_LANGUAGES | One language fact per member-language row. | Splits the raw semicolon-separated languages value into atomic values and removes repeating groups. | Composite PK `(member_id, language)` prevents duplicate language rows for one member. |
| MEMBER_ACCESSIBILITY_NEEDS | One accessibility fact per member-need row. | Splits accessibility values into atomic rows and removes repeating groups. | Composite PK `(member_id, accessibility_need)` prevents duplicate need rows for one member. |

## 3. Column-by-column physical data dictionary

### DISTRICTS

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| district_id | VARCHAR2(3) | NOT NULL | PK `pk_districts` | Stable district code (D01–D12), referenced by HOUSEHOLDS and PROVIDERS. Text preserves the D prefix. |
| district_name | VARCHAR2(40) | NOT NULL | UQ `uq_districts_name` | Standardized district name; uniqueness prevents duplicate district lookup entries after spelling variants are merged. |
| province | VARCHAR2(20) | NOT NULL | CK `ck_districts_province` | Province label; constrained to the five observed Rwanda province labels in this dataset. |

### HOUSEHOLDS

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| household_id | VARCHAR2(6) | NOT NULL | PK `pk_households` | Preserves the source HH identifier and identifies one household. |
| district_id | VARCHAR2(3) | NOT NULL | FK `fk_households_districts`; index `idx_households_district_id`; NO ACTION | Required district reference for the household; indexed for joins and parent-delete checks. |
| residence_type | VARCHAR2(10) | NOT NULL | CK `ck_households_residence` | Controlled residence classification: Urban or Rural. |
| household_size | NUMBER(2) | NOT NULL | CK `ck_households_size` | Number of people in the household; must be from 1 through 30. The wider business limit avoids constraining future data to the current sample maximum of 7. |

### MEMBERS

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| member_id | VARCHAR2(8) | NOT NULL | PK `pk_members` | Preserves the MBR identifier and uniquely identifies one person. |
| household_id | VARCHAR2(6) | NOT NULL | FK `fk_members_households`; index `idx_members_household_id`; NO ACTION | Identifies the member's household; required so every member belongs to an existing household. |
| sex | VARCHAR2(10) | NOT NULL | CK `ck_members_sex` | Recorded category; constrained to Female or Male, matching the supplied dataset values. |
| age_years | NUMBER(3) | NOT NULL | CK `ck_members_age` | Age in completed years; constrained to 0–120 to reject impossible values while allowing infants. |
| relationship_to_head | VARCHAR2(20) | NOT NULL | CK `ck_members_relation` | Relationship within the household: Head, Child, Other or Spouse. |
| member_status | VARCHAR2(10) | NOT NULL | DEFAULT 'Active'; CK `ck_members_status` | Operational membership state. The raw CSV has no status field, so new raw-loaded members receive Active by default; authorised staff may later change it to Inactive. |

### PROVIDERS

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| provider_id | VARCHAR2(6) | NOT NULL | PK `pk_providers` | Preserves the PRV identifier used by CLAIMS. |
| provider_name | VARCHAR2(60) | NOT NULL | UQ `uq_providers_name`; unique function-based index `uq_providers_name_upper` | Facility name; normal uniqueness plus case-insensitive uniqueness prevents duplicates such as different letter casing. |
| district_id | VARCHAR2(3) | NULL | FK `fk_providers_districts`; index `idx_providers_district_id`; ON DELETE SET NULL | Optional district classification. If a district lookup row is retired, the provider record is preserved and its district reference is cleared for later reassignment. |
| provider_type | VARCHAR2(30) | NOT NULL | DEFAULT 'Unclassified'; CK `ck_providers_type` | Facility category. The raw CSV does not supply this attribute, so it is not falsely inferred; the default marks it for later verified classification. Permitted values: Clinic, District Hospital, Health Centre, Unclassified. |

### ENROLLMENTS

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| enrollment_id | VARCHAR2(8) | NOT NULL | PK `pk_enrollments` | Preserves the ENR identifier and identifies one coverage record. |
| member_id | VARCHAR2(8) | NOT NULL | FK `fk_enrollments_members`; UQ `uq_enrollments_member`; index `idx_enrollments_member_id`; NO ACTION | Identifies the covered member; UNIQUE enforces the approved rule that each member may have at most one enrollment. |
| coverage_period | VARCHAR2(12) | NOT NULL | CK `ck_enrollments_period` | Coverage-cycle label; validates the CBHI-YYYY pattern. |
| start_date | DATE | NULL | — | Coverage start date. One raw record is blank; NULL preserves that missing source value rather than inventing a date. |
| end_date | DATE | NOT NULL | CK `ck_enrollments_dates` | Coverage end date; if start_date is present, the end date must not precede it. |
| payment_status | VARCHAR2(10) | NOT NULL | CK `ck_enrollments_status` | Enrollment payment state: Paid, Pending or Waived. |

### CONTRIBUTIONS

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| contribution_id | VARCHAR2(8) | NOT NULL | PK `pk_contributions` | Preserves the CON identifier and identifies one payment event. |
| enrollment_id | VARCHAR2(8) | NOT NULL | FK `fk_contributions_enrollments`; index `idx_contributions_enrollment_id`; NO ACTION | Enrollment receiving the contribution; required to preserve financial traceability. |
| payment_date | DATE | NOT NULL | — | Date the payment was recorded; converted from source ISO date text. |
| amount_rwf | NUMBER(12,2) | NOT NULL | CK `ck_contributions_amount` | Contribution amount in RWF; must be greater than zero. Literal source text `five thousand` is explicitly cleaned to 5000 RWF. |
| payment_method | VARCHAR2(20) | NOT NULL | CK `ck_contributions_method` | Payment channel: Bank, Cash or Mobile Money. |

### CLAIMS

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| claim_id | VARCHAR2(8) | NOT NULL | PK `pk_claims` | Preserves the CLM identifier and identifies one healthcare claim. |
| enrollment_id | VARCHAR2(8) | NOT NULL | FK `fk_claims_enrollments`; index `idx_claims_enrollment_id`; NO ACTION | Coverage record against which the claim is submitted; required for coverage traceability. |
| provider_id | VARCHAR2(6) | NOT NULL | FK `fk_claims_providers`; index `idx_claims_provider_id`; NO ACTION | Provider associated with the claim; required to preserve provider attribution. |
| claim_date | DATE | NOT NULL | — | Date claim was submitted/recorded; stored as DATE for range and chronological queries. |
| claim_status | VARCHAR2(12) | NOT NULL | CK `ck_claims_status` | Claim processing state: Approved, Paid, Rejected or Submitted. |
| claimed_amount_rwf | NUMBER(12,2) | NOT NULL | CK `ck_claims_amount` | Amount requested in RWF; must be greater than zero. |

### SERVICES

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| service_id | VARCHAR2(4) | NOT NULL | PK `pk_services` | Preserves the SV identifier and identifies one controlled service type. |
| service_name | VARCHAR2(40) | NOT NULL | UQ `uq_services_name` | Unique service label; one service name resolves to one service code. |

### CLAIM_SERVICES

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| claim_id | VARCHAR2(8) | NOT NULL | Composite PK `pk_claim_services`; FK `fk_claim_services_claims`; index `idx_claim_services_claim_id`; ON DELETE CASCADE | Identifies the claim in this service association; deleting a claim removes its dependent service lines. |
| service_id | VARCHAR2(4) | NOT NULL | Composite PK `pk_claim_services`; FK `fk_claim_services_services`; index `idx_claim_services_service_id`; NO ACTION | Identifies the service in the association; service catalogue rows referenced by history cannot be deleted. |
| quantity | NUMBER(4) | NOT NULL | CK `ck_claim_services_quantity` | Number of units for the claim/service pair; must be a positive whole number. Its derivation/source rule is documented during cleaning because raw CSV has no quantity field. |

### MEMBER_LANGUAGES

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| member_id | VARCHAR2(8) | NOT NULL | Composite PK `pk_member_languages`; FK `fk_member_languages_members`; index `idx_member_languages_member_id`; ON DELETE CASCADE | Member that owns the language fact; language rows have no independent meaning after the member is deleted. |
| language | VARCHAR2(30) | NOT NULL | Composite PK `pk_member_languages`; CK `ck_member_languages_value` | One atomic language value; permitted values are English, French, Kinyarwanda and Swahili. |

### MEMBER_ACCESSIBILITY_NEEDS

| Column | Oracle data type | NULL? | Constraint / default | Why / description |
|---|---|---|---|---|
| member_id | VARCHAR2(8) | NOT NULL | Composite PK `pk_member_accessibility`; FK `fk_member_accessibility_members`; index `idx_man_member_id`; ON DELETE CASCADE | Member that owns the accessibility fact; child rows are removed with their member. |
| accessibility_need | VARCHAR2(40) | NOT NULL | Composite PK `pk_member_accessibility`; CK `ck_member_accessibility_value` | One atomic accommodation requirement; allowed values: Large Print, Sign Language or Wheelchair Access. |

## 4. Foreign-key decision table — referential actions

Oracle supports `ON DELETE CASCADE` and `ON DELETE SET NULL`. Omitting a delete clause gives the default NO ACTION behaviour. Oracle does not support `ON UPDATE CASCADE`; primary-key changes must be handled explicitly in a controlled transaction, or preferably avoided by using stable identifiers.

| Foreign-key constraint | Child table | Parent table | Delete rule | What happens to child rows | Why this rule is appropriate |
|---|---|---|---|---|---|
| fk_households_districts | HOUSEHOLDS | DISTRICTS | NO ACTION | District deletion is rejected while households reference it. | Household location history must not be orphaned. |
| fk_members_households | MEMBERS | HOUSEHOLDS | NO ACTION | Household deletion is rejected while members reference it. | A household with registered people must not be removed accidentally. |
| fk_providers_districts | PROVIDERS | DISTRICTS | ON DELETE SET NULL | Provider rows remain, but district_id becomes NULL. | Retains provider identity if a district lookup is retired/merged; district classification can be reassigned. |
| fk_enrollments_members | ENROLLMENTS | MEMBERS | NO ACTION | Member deletion is rejected while an enrollment exists. | Protects membership and coverage history. |
| fk_contributions_enrollments | CONTRIBUTIONS | ENROLLMENTS | NO ACTION | Enrollment deletion is rejected while payment rows exist. | Financial transaction history must be preserved. |
| fk_claims_enrollments | CLAIMS | ENROLLMENTS | NO ACTION | Enrollment deletion is rejected while claims exist. | Health claim history must remain linked to its coverage record. |
| fk_claims_providers | CLAIMS | PROVIDERS | NO ACTION | Provider deletion is rejected while claims reference it. | Preserves provider attribution for historical claims. |
| fk_claim_services_claims | CLAIM_SERVICES | CLAIMS | ON DELETE CASCADE | Service association rows are deleted with their claim. | A claim-service line cannot exist without its owning claim. |
| fk_claim_services_services | CLAIM_SERVICES | SERVICES | NO ACTION | Service deletion is rejected while a claim uses it. | Service definitions referenced by claim history must remain available. |
| fk_member_languages_members | MEMBER_LANGUAGES | MEMBERS | ON DELETE CASCADE | Language rows are deleted with their member. | These are dependent member attributes, not independent history records. |
| fk_member_accessibility_members | MEMBER_ACCESSIBILITY_NEEDS | MEMBERS | ON DELETE CASCADE | Need rows are deleted with their member. | These are dependent member attributes, not independent history records. |

**ON UPDATE note (3–5 lines):** Oracle has no `ON UPDATE CASCADE` clause for foreign keys. The project therefore treats primary keys as stable identifiers that are not edited in normal operations. If a key correction is unavoidable, the DBA must use an explicit controlled transaction to update dependent child keys in a safe order (or use a temporary deferrable strategy designed and tested for that change). Normal application changes should update descriptive attributes, not surrogate/source identifiers.

## 5. Constraint naming and status requirements

All constraints will be explicitly named; scripts must not leave system-generated `SYS_C...` names. Use `pk_<table>`, `fk_<child>_<parent>`, `uq_<table>_<column>`, and `ck_<table>_<column>`. Named NOT NULL constraints use `nn_<table>_<column>`. Every constraint must finish `ENABLED` and `VALIDATED`.

The planned named constraints are:

- Primary keys: `pk_districts`, `pk_households`, `pk_members`, `pk_providers`, `pk_enrollments`, `pk_contributions`, `pk_claims`, `pk_services`, `pk_claim_services`, `pk_member_languages`, `pk_member_accessibility`.
- Foreign keys: all 11 entries in Section 4.
- Unique: `uq_districts_name`, `uq_providers_name`, `uq_enrollments_member`, `uq_services_name`.
- Checks: `ck_districts_province`, `ck_households_residence`, `ck_households_size`, `ck_members_sex`, `ck_members_age`, `ck_members_relation`, `ck_members_status`, `ck_providers_type`, `ck_enrollments_period`, `ck_enrollments_dates`, `ck_enrollments_status`, `ck_contributions_amount`, `ck_contributions_method`, `ck_claims_status`, `ck_claims_amount`, `ck_claim_services_quantity`, `ck_member_languages_value`, `ck_member_accessibility_value`.

## 6. Index design commitments

All indexes will be created in `MS_IDX`. Every foreign-key column receives an index. The composite index `idx_claims_status_date` supports status/date filtering and reporting. The unique function-based index `uq_providers_name_upper` on `UPPER(provider_name)` prevents duplicate facility names that differ only by case. The required index script will include a one-line reason for every index and an execution-plan comparison for a representative claim query.

## 7. Raw-data cleaning decisions to implement in Part C

| Raw issue | Observed condition | Phase IV handling |
|---|---|---|
| Exact duplicate | 501 raw rows; one exact duplicate | Retain one copy for entity loads; record 1 duplicate removed. Preserve original staging unchanged. |
| District spelling | Gasabo, GASABO, Gasabo District | Trim and standardize all to Gasabo before district matching. |
| Contribution amount | One value is the literal `five thousand` | Convert this exact known phrase to 5000; log one corrected value. Other invalid numerics go to reject/review records. |
| Enrollment start date | One blank value | Preserve as NULL; do not invent a date. |
| Lists | Services, languages and accessibility needs may contain semicolon-separated values | Split into atomic rows and trim each token. |
| MEMBER_STATUS | Not present in raw source | Omit from raw load so DEFAULT 'Active' is applied; document the operational default. |
| PROVIDER_TYPE | Not present in raw source | Omit from raw load so DEFAULT 'Unclassified' is applied; classify only after verification. |
| CLAIM_SERVICES.quantity | Not present in raw source | Document a transparent loading rule or retain the supplied normalized teaching quantity with explicit synthetic lineage. Do not describe as raw-sourced. |

## 8. Phase IV scope and implementation order

1. Finalize this physical ERD and dictionary before executing DDL.
2. Create parent tables before child tables in `MS_DATA`, with explicit named constraints.
3. Prove PK, FK, NOT NULL, UNIQUE and CHECK rejection tests.
4. Demonstrate CASCADE, SET NULL and NO ACTION delete behaviour using disposable test records and rollback/cleanup.
5. Create all FK indexes, a composite index and a unique function-based index in `MS_IDX`; compare a query plan before and after an index.
6. Create and query three views: a multi-table reporting view, a GROUP BY summary view, and a protected WITH READ ONLY view.
7. Load the 25 raw fields as text into staging without altering the original CSV.
8. Clean/deduplicate/type-convert/split values and record row counts.
9. Load parent tables before child tables.
10. Validate row counts, orphans, constraint statuses, joins, GROUP BY and subqueries.

