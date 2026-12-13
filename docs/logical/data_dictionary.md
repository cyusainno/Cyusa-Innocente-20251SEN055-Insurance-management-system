# Data Dictionary — Mutuelle de Santé Management System (Logical 3NF Design)

## 1. Scope

This dictionary describes the 11 relations in the Phase II logical design. It records each column's meaning, whether it is required, and whether it is unique or part of a key. Oracle data types and column sizes are intentionally omitted at this phase, as required by the Phase II instructions.

**Notation:** PK = primary key; FK = foreign key; UQ = unique; NN = required (NOT NULL). A composite PK is formed from all columns identified as PK in that table.

## 2. Table purposes and design justifications

| Table | Purpose | Why this table exists / normalization justification | Key design |
|---|---|---|---|
| DISTRICTS | Stores the district and province reference data used by households and providers. | District attributes are stored once instead of repeating district name and province in every household/provider record. This removes transitive/redundant district facts. | district_id is the stable PK; district_name is unique in this project dataset. |
| HOUSEHOLDS | Stores each registered household and its district and household characteristics. | Household facts are separated from member facts so a household shared by several members is recorded once. | household_id is a surrogate PK; district_id is an FK. |
| MEMBERS | Stores individual people belonging to a household. | Member-specific attributes are separated from household, enrollment, language and accessibility facts. | member_id is the stable PK; household_id is an FK. |
| PROVIDERS | Stores healthcare facilities and the districts in which they are located. | Provider details are stored once and referenced by claims; district descriptions remain in DISTRICTS. | provider_id is a surrogate PK; district_id is an FK. |
| ENROLLMENTS | Stores a member's Mutuelle coverage/enrollment record. | Coverage dates and payment status are enrollment facts, not household or person-description attributes. | enrollment_id is the PK; member_id is a required FK and UNIQUE to enforce one enrollment per member. |
| CONTRIBUTIONS | Stores individual contribution/payment events for an enrollment. | A separate child relation supports multiple payment transactions per enrollment without repeating payment columns in ENROLLMENTS. | contribution_id is the PK; enrollment_id is an FK. |
| CLAIMS | Stores healthcare claim events submitted against an enrollment by a provider. | Claim facts are separate from member and enrollment descriptive data, allowing zero or many claims per enrollment. | claim_id is the PK; enrollment_id and provider_id are FKs. |
| SERVICES | Stores the controlled list of healthcare service types. | Service names are held once rather than repeated for each claim-service combination. | service_id is the PK; service_name is unique. |
| CLAIM_SERVICES | Associates claims with the services included in each claim, including quantity. | Resolves the many-to-many relationship between CLAIMS and SERVICES; quantity depends on the complete claim/service pair. | Composite PK (claim_id, service_id); both columns are FKs. |
| MEMBER_LANGUAGES | Stores the languages recorded for each member, one member-language pair per row. | Converts the multivalued languages field into atomic rows and avoids semicolon-separated values. | Composite PK (member_id, language); member_id is an FK. |
| MEMBER_ACCESSIBILITY_NEEDS | Stores the accessibility needs recorded for each member, one member-need pair per row. | Converts the multivalued accessibility-needs field into atomic rows and avoids repeating groups. | Composite PK (member_id, accessibility_need); member_id is an FK. |

## 3. Column-by-column data dictionary

### DISTRICTS

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| district_id | Stable identifier for one district record; referenced by households and providers. | Yes | PK, unique |
| district_name | Standardized name of the district. | Yes | UQ, unique |
| province | Province in which the district is located. | Yes | — |

### HOUSEHOLDS

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| household_id | Stable identifier for one registered household. | Yes | PK, unique |
| district_id | District in which the household resides; must identify an existing DISTRICTS row. | Yes | FK → DISTRICTS.district_id |
| residence_type | Household residence classification, such as Urban or Rural. | Yes | — |
| household_size | Number of people belonging to the household. | Yes | — |

### MEMBERS

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| member_id | Stable identifier for one Mutuelle member. | Yes | PK, unique |
| household_id | Household to which the member belongs. | Yes | FK → HOUSEHOLDS.household_id |
| sex | Recorded sex category for the member. | Yes | — |
| age_years | Member's age expressed in whole years. | Yes | — |
| relationship_to_head | Member's relationship to the household head, such as Head, Spouse or Child. | Yes | — |
| member_status | Current membership status used by the normalized teaching dataset. | Yes | — |

### PROVIDERS

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| provider_id | Stable identifier for one healthcare provider/facility. | Yes | PK, unique |
| provider_name | Name of the healthcare facility. | Yes | — |
| district_id | District where the provider/facility is located. | Yes | FK → DISTRICTS.district_id |
| provider_type | Facility classification, such as Health Centre or District Hospital. | Yes | — |

### ENROLLMENTS

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| enrollment_id | Stable identifier for one enrollment/coverage record. | Yes | PK, unique |
| member_id | Member who owns the enrollment. Every enrollment must reference one member, and a member may have at most one enrollment. | Yes | FK → MEMBERS.member_id; UQ, unique |
| coverage_period | Coverage cycle/period label associated with the enrollment. | Yes | — |
| start_date | Date on which coverage begins. | Yes | — |
| end_date | Date on which coverage ends. | Yes | — |
| payment_status | Payment state recorded for the enrollment, such as Paid, Pending or Waived. | Yes | — |

### CONTRIBUTIONS

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| contribution_id | Stable identifier for one contribution/payment transaction. | Yes | PK, unique |
| enrollment_id | Enrollment to which the contribution belongs. | Yes | FK → ENROLLMENTS.enrollment_id |
| payment_date | Date the contribution payment was recorded. | Yes | — |
| amount_rwf | Contribution amount expressed in Rwandan francs (RWF). | Yes | — |
| payment_method | Channel used to make the payment, such as Mobile Money, Cash or Bank. | Yes | — |

### CLAIMS

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| claim_id | Stable identifier for one healthcare claim. | Yes | PK, unique |
| enrollment_id | Enrollment/coverage record against which the claim is submitted. | Yes | FK → ENROLLMENTS.enrollment_id |
| provider_id | Healthcare provider/facility that submits or is associated with the claim. | Yes | FK → PROVIDERS.provider_id |
| claim_date | Date the claim was recorded/submitted. | Yes | — |
| claim_status | Processing state of the claim, such as Submitted, Approved, Rejected or Paid. | Yes | — |
| claimed_amount_rwf | Amount requested in the claim, expressed in RWF. | Yes | — |

### SERVICES

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| service_id | Stable identifier for one healthcare service type. | Yes | PK, unique |
| service_name | Name of the healthcare service, such as Consultation, Laboratory or Medication. | Yes | UQ, unique |

### CLAIM_SERVICES

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| claim_id | Claim containing the service; forms part of the composite primary key. | Yes | PK part; FK → CLAIMS.claim_id |
| service_id | Service included in the claim; forms part of the composite primary key. | Yes | PK part; FK → SERVICES.service_id |
| quantity | Number of units of the specified service recorded for this claim. | Yes | — |

**Composite key:** (claim_id, service_id). This prevents the same service being entered more than once for the same claim in this logical design. If repeated service lines are later required, a separate claim_service_line_id or line number would be needed.

### MEMBER_LANGUAGES

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| member_id | Member associated with the language; forms part of the composite primary key. | Yes | PK part; FK → MEMBERS.member_id |
| language | One language recorded for the member. | Yes | PK part |

**Composite key:** (member_id, language), ensuring that the same language is not duplicated for the same member.

### MEMBER_ACCESSIBILITY_NEEDS

| Column | Meaning / description | Required? | Unique / key |
|---|---|---|---|
| member_id | Member associated with the accessibility need; forms part of the composite primary key. | Yes | PK part; FK → MEMBERS.member_id |
| accessibility_need | One accessibility need or accommodation recorded for the member. | Yes | PK part |

**Composite key:** (member_id, accessibility_need), ensuring that the same need is not duplicated for the same member.

## 4. Relationship cardinality and optionality

The notation below states the minimum and maximum number of related records at each end. The ERD uses crow's-foot symbols: a bar means one, a circle means optional/zero, and a crow's foot means many.

| Parent relation | Child relation | Parent-side participation | Child-side participation | Meaning |
|---|---|---|---|---|
| DISTRICTS | HOUSEHOLDS | 0..many households per district | Exactly 1 district per household | A district can have no households yet or many; every household belongs to one district. |
| DISTRICTS | PROVIDERS | 0..many providers per district | Exactly 1 district per provider | A district can have no providers yet or many; every provider is located in one district. |
| HOUSEHOLDS | MEMBERS | 1..many members per household | Exactly 1 household per member | Each household in the registered system contains at least one member; every member belongs to one household. |
| MEMBERS | ENROLLMENTS | 0..1 enrollment per member | Exactly 1 member per enrollment | A member may not yet be enrolled, but cannot have more than one enrollment. |
| ENROLLMENTS | CONTRIBUTIONS | 0..many contributions per enrollment | Exactly 1 enrollment per contribution | An enrollment can have no payment recorded yet or several contribution transactions; every contribution belongs to one enrollment. |
| ENROLLMENTS | CLAIMS | 0..many claims per enrollment | Exactly 1 enrollment per claim | An enrollment can have no claims or several; every claim references one enrollment. |
| PROVIDERS | CLAIMS | 0..many claims per provider | Exactly 1 provider per claim | A provider can have no claims or several; every claim is associated with one provider. |
| CLAIMS | CLAIM_SERVICES | 1..many service rows per claim | Exactly 1 claim per claim-service row | Each claim must identify at least one service; each association row belongs to one claim. |
| SERVICES | CLAIM_SERVICES | 0..many claim-service rows per service | Exactly 1 service per claim-service row | A service may not yet appear on a claim or may appear on many; each association row identifies one service. |
| MEMBERS | MEMBER_LANGUAGES | 0..many language rows per member | Exactly 1 member per language row | A member may have zero or several language records; each row belongs to one member. |
| MEMBERS | MEMBER_ACCESSIBILITY_NEEDS | 0..many need rows per member | Exactly 1 member per need row | A member may have no accessibility requirement recorded or several; each row belongs to one member. |

## 5. Many-to-many relationships resolved

- **CLAIMS and SERVICES:** many-to-many is resolved by CLAIM_SERVICES. Each association row identifies one claim and one service; quantity is dependent on the full pair.
- **MEMBERS and languages:** multiple language values are represented by MEMBER_LANGUAGES, one member/language pair per row.
- **MEMBERS and accessibility needs:** multiple need values are represented by MEMBER_ACCESSIBILITY_NEEDS, one member/need pair per row.

## 6. Project-specific uniqueness and integrity rules

1. Every relation has a primary key. Primary-key columns are required and unique.
2. Every listed foreign key is required in this logical design and must reference an existing parent row.
3. `ENROLLMENTS.member_id` is both a required FK and UNIQUE. This implements the specified business rule: each member may have at most one enrollment record.
4. `DISTRICTS.district_name` is unique so district references do not resolve ambiguously after district-label standardization.
5. `SERVICES.service_name` is unique so a service name resolves to one service identifier.
6. The composite primary keys in CLAIM_SERVICES, MEMBER_LANGUAGES and MEMBER_ACCESSIBILITY_NEEDS prevent duplicate associations.

## 7. Data lineage notes for Phase IV

- `MEMBERS.member_status` exists in the current normalized CSV but does not appear as a field in the raw 25-column CSV. Its derivation/default rule must be explicitly documented during Phase IV; do not describe it as a directly sourced raw field.
- `CLAIM_SERVICES.quantity` is present in the normalized teaching CSV but the raw CSV has no quantity field. Treat it as derived/synthetic unless its generation rule is documented.
- Phase II intentionally does not specify Oracle data types or sizes. Those belong in the Phase IV physical data dictionary.
- This logical design describes the target relationships. Data cleaning, date/number conversions, and constraint enforcement take place in Phase IV.

## 8. Conclusion

The 11 relations represent member, household, district, enrollment, contribution, claim, provider, service and member preference/need facts in a normalized relational structure. The primary and foreign keys identify the records and their links; the composite keys resolve repeated associations; and the unique enrollment foreign key enforces the one-enrollment-per-member business rule. The accompanying `erd.png` presents the same 11 relations and their crow's-foot cardinality and optionality.
