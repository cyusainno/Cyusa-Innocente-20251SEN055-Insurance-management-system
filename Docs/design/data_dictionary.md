# Data Dictionary (logical design)

| Table | Column | Meaning | Key / constraint |
|---|---|---|---|
| DISTRICTS | district_id | Unique district identifier | PK, required, unique |
| DISTRICTS | district_name | District name | Required |
| DISTRICTS | province | Province containing district | Required |
| HOUSEHOLDS | household_id | Unique household identifier | PK, required, unique |
| HOUSEHOLDS | district_id | Household district | FK to DISTRICTS, required |
| HOUSEHOLDS | residence_type | Urban or rural classification | Required |
| HOUSEHOLDS | household_size | Number of household members | Required |
| MEMBERS | member_id | Unique member identifier | PK, required, unique |
| MEMBERS | household_id | Member's household | FK to HOUSEHOLDS, required |
| MEMBERS | sex | Recorded sex category | Required |
| MEMBERS | age_years | Member age in years | Required |
| MEMBERS | relationship_to_head | Relationship to household head | Required |
| MEMBERS | member_status | Membership status | Required |
| PROVIDERS | provider_id | Unique health-facility identifier | PK, required, unique |
| PROVIDERS | provider_name | Facility name | Required |
| PROVIDERS | district_id | Facility district | FK to DISTRICTS, required |
| PROVIDERS | provider_type | Facility classification | Required |
| ENROLLMENTS | enrollment_id | Unique coverage enrollment | PK, required, unique |
| ENROLLMENTS | member_id | Enrolled member | FK to MEMBERS, required |
| ENROLLMENTS | coverage_period | Coverage cycle label | Required |
| ENROLLMENTS | start_date | Coverage start date | Required |
| ENROLLMENTS | end_date | Coverage end date | Required |
| ENROLLMENTS | payment_status | Payment state for enrollment | Required |
| CONTRIBUTIONS | contribution_id | Unique contribution/payment | PK, required, unique |
| CONTRIBUTIONS | enrollment_id | Enrollment receiving payment | FK to ENROLLMENTS, required |
| CONTRIBUTIONS | payment_date | Date payment was made | Required |
| CONTRIBUTIONS | amount_rwf | Contribution amount in RWF | Required |
| CONTRIBUTIONS | payment_method | Payment channel | Required |
| CLAIMS | claim_id | Unique claim identifier | PK, required, unique |
| CLAIMS | enrollment_id | Enrollment linked to claim | FK to ENROLLMENTS, required |
| CLAIMS | provider_id | Facility submitting claim | FK to PROVIDERS, required |
| CLAIMS | claim_date | Date claim was submitted | Required |
| CLAIMS | claim_status | Claim processing status | Required |
| CLAIMS | claimed_amount_rwf | Amount requested by provider | Required |
| SERVICES | service_id | Unique service identifier | PK, required, unique |
| SERVICES | service_name | Type of health service | Required, unique |
| CLAIM_SERVICES | claim_id | Related claim | PK part, FK to CLAIMS, required |
| CLAIM_SERVICES | service_id | Service included in claim | PK part, FK to SERVICES, required |
| CLAIM_SERVICES | quantity | Number of units of service | Required |
| MEMBER_LANGUAGES | member_id | Member speaking the language | PK part, FK to MEMBERS, required |
| MEMBER_LANGUAGES | language | Language spoken | PK part, required |
| MEMBER_ACCESSIBILITY_NEEDS | member_id | Member with the need | PK part, FK to MEMBERS, required |
| MEMBER_ACCESSIBILITY_NEEDS | accessibility_need | Accessibility requirement | PK part, required |

## Relationships and cardinality
- DISTRICTS 1 — many HOUSEHOLDS.
- DISTRICTS 1 — many PROVIDERS.
- HOUSEHOLDS 1 — many MEMBERS.
- MEMBERS 1 — 0..1 ENROLLMENTS (one enrollment per member; `ENROLLMENTS.member_id` must be UNIQUE and NOT NULL).
- ENROLLMENTS 1 — many CONTRIBUTIONS.
- ENROLLMENTS 1 — many CLAIMS.
- PROVIDERS 1 — many CLAIMS.
- CLAIMS many — many SERVICES, resolved through CLAIM_SERVICES.
- MEMBERS 1 — many MEMBER_LANGUAGES.
- MEMBERS 1 — many MEMBER_ACCESSIBILITY_NEEDS.

Optionality: a district may have zero or many households/providers; each household belongs to exactly one district; each member belongs to exactly one household; each enrollment belongs to exactly one member, and each member may have at most one enrollment; a claim must reference one enrollment and one provider. A member may have zero or many language/need rows.


## Business rule: one enrollment per member
Each member may have at most one enrollment record. In the physical Oracle implementation, enforce this with a `UNIQUE` constraint on `ENROLLMENTS.member_id` in addition to its required foreign-key constraint to `MEMBERS`. The primary key remains `ENROLLMENTS.enrollment_id`.
