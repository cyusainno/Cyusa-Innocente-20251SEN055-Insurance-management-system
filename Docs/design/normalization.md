# Phase II — Task 4: Normalization from UNF to 3NF

## 1. Purpose and source

This document demonstrates the normalization of the project's raw Mutuelle de Santé teaching dataset from Unnormalized Form (UNF) through First Normal Form (1NF), Second Normal Form (2NF), and Third Normal Form (3NF).

The source is `data/raw/mutuelle_raw_synthetic.csv`. It contains 501 rows (500 generated member records plus one deliberately duplicated row) and 25 columns. It is synthetic teaching data, not official Mutuelle administrative data.

Examples below use values inspected in the raw and normalized CSV files in this project. The raw file remains unchanged. Data cleaning is reserved for Phase IV.

## 2. UNF — Unnormalized Form

UNF is the original wide CSV structure. A row combines facts about a member, household, district, enrollment, contribution, claim, provider, healthcare services, languages, and accessibility needs.

The raw file contains list-valued fields. For example, the following are actual records from the raw CSV:

| member_id | claim_id | services | languages |
|---|---|---|---|
| MBR00001 | *(blank)* | *(blank)* | French |
| MBR00002 | *(blank)* | *(blank)* | Swahili;Kinyarwanda |
| MBR00003 | CLM00005 | Consultation;Maternal Care | Swahili |
| MBR00004 | *(blank)* | *(blank)* | Kinyarwanda |
| MBR00005 | *(blank)* | *(blank)* | Kinyarwanda |

A further actual raw record, MBR00007, contains `Consultation;Medication` in `services`.

### Problems in UNF

1. Repeating/multivalued attributes: `services`, `languages`, and `accessibility_needs` may hold multiple values in one cell.
2. Multiple entities are mixed in one row: member, household, district, enrollment, contribution, claim, and provider.
3. District and provider descriptions are repeated across records.
4. Optional claim and contribution details appear as blank fields where no corresponding event is recorded.

### Anomalies

- **Update anomaly:** correcting a district label or provider description in many raw rows can leave inconsistent values.
- **Insertion anomaly:** storing a service or provider independently is difficult in the wide member-centred file.
- **Deletion anomaly:** removing a row may remove the only occurrence of information about a service, provider, or event.
- **Repeating-group problem:** a member with several languages or a claim with several services requires multiple values in one cell.

## 3. 1NF — First Normal Form

### Rule

Every attribute value must be atomic (one value per cell), and repeating groups must be removed. Each relation must have rows that can be uniquely identified.

### Example A: Split the languages list

The raw record for MBR00002 contains `Swahili;Kinyarwanda`. In an atomic representation, it becomes:

| member_id | language |
|---|---|
| MBR00002 | Swahili |
| MBR00002 | Kinyarwanda |

The actual normalized `MEMBER_LANGUAGES` file also contains:

| member_id | language |
|---|---|
| MBR00001 | French |
| MBR00002 | Swahili |
| MBR00002 | Kinyarwanda |
| MBR00003 | Swahili |
| MBR00004 | Kinyarwanda |

The key is the composite key `(member_id, language)`.

### Example B: Split claim services

The raw record for MBR00003 has claim `CLM00005` and the list `Consultation;Maternal Care`. The normalized design represents service associations as separate rows. The service names are held in `SERVICES`; the associations are held in `CLAIM_SERVICES`.

Actual rows from the normalized files include:

`SERVICES`

| service_id | service_name |
|---|---|
| SV01 | Consultation |
| SV02 | Laboratory |
| SV03 | Medication |
| SV04 | Maternal Care |

`CLAIM_SERVICES`

| claim_id | service_id | quantity |
|---|---|---:|
| CLM00001 | SV01 | 3 |
| CLM00001 | SV04 | 2 |
| CLM00002 | SV06 | 1 |
| CLM00002 | SV04 | 1 |

### Example C: Split accessibility needs

The normalized `MEMBER_ACCESSIBILITY_NEEDS` relation stores one member/need pair per row, with composite key `(member_id, accessibility_need)`.

### Dependency/problem removed

The repeating groups in `services`, `languages`, and `accessibility_needs` are removed. Each stored attribute value is atomic, and multivalued facts are represented by child or junction relations.

## 4. 2NF — Second Normal Form

### Rule

A relation must be in 1NF and every non-key attribute must depend on the whole candidate key, not only part of a composite key. This specifically applies to relations with composite candidate keys.

### Example: CLAIM_SERVICES and SERVICES

In the claim-service association, the composite primary key is `(claim_id, service_id)`.

The functional dependencies are:

- `(claim_id, service_id) -> quantity`
- `service_id -> service_name`

`quantity` depends on the complete claim/service pair. However, `service_name` depends only on `service_id`, which is part of the composite key. If `service_name` were stored in `CLAIM_SERVICES`, it would be a partial dependency.

The project therefore separates the facts:

`CLAIM_SERVICES(claim_id, service_id, quantity)`

`SERVICES(service_id, service_name)`

### Other composite-key relations

- `MEMBER_LANGUAGES(member_id, language)` has a composite key. It contains only the key attributes, so there is no non-key attribute with a partial dependency.
- `MEMBER_ACCESSIBILITY_NEEDS(member_id, accessibility_need)` has a composite key. It also contains only the key attributes, so there is no non-key attribute with a partial dependency.

### Single-column key relations

The main entity relations use single-column primary keys, such as `member_id`, `enrollment_id`, `contribution_id`, and `claim_id`. A partial dependency on part of a single-column key cannot occur.

### Dependency removed

The service description depends on `service_id` alone, not on the complete `(claim_id, service_id)` key. Moving service descriptions to `SERVICES` removes this partial dependency and avoids repeating the service name on every claim-service row.

## 5. 3NF — Third Normal Form

### Rule

A relation must be in 2NF and have no transitive dependency of a non-key attribute on its primary key through another non-key attribute. Non-key facts should describe the key, the whole key, and nothing but the key.

### Example A: HOUSEHOLDS and DISTRICTS

If district name and province were stored in every household row, the dependencies would be:

- `household_id -> district_id`
- `district_id -> district_name, province`

Therefore, district name and province would depend on the household key through `district_id`.

The design stores district facts separately:

`HOUSEHOLDS`

| household_id | district_id | residence_type | household_size |
|---|---|---|---:|
| HH0001 | D11 | Urban | 1 |
| HH0002 | D12 | Rural | 2 |
| HH0003 | D04 | Urban | 6 |

`DISTRICTS`

| district_id | district_name | province |
|---|---|---|
| D01 | Gasabo | Kigali |
| D02 | Kicukiro | Kigali |
| D03 | Nyarugenge | Kigali |
| D04 | Huye | Southern |

These are actual rows from the normalized CSV files.

Functional dependency in DISTRICTS:

`district_id -> district_name, province`

HOUSEHOLDS stores `district_id` as a foreign key rather than repeating the district description.

### Example B: PROVIDERS and DISTRICTS

A provider is identified by `provider_id`. The provider relation stores its name, district reference, and provider type. District name and province remain in DISTRICTS.

Functional dependencies:

- `provider_id -> provider_name, district_id, provider_type`
- `district_id -> district_name, province`

This keeps district facts in one place and avoids repeating them in provider records.

### Dependency removed

District name and province are facts about `district_id`, not independent facts about each household or provider. Separating DISTRICTS removes the transitive dependency from those relations.

## 6. Final 3NF relational design

The project contains the following 11 relations:

| Relation | Primary key |
|---|---|
| DISTRICTS | district_id |
| HOUSEHOLDS | household_id |
| MEMBERS | member_id |
| PROVIDERS | provider_id |
| ENROLLMENTS | enrollment_id |
| CONTRIBUTIONS | contribution_id |
| CLAIMS | claim_id |
| SERVICES | service_id |
| CLAIM_SERVICES | (claim_id, service_id) |
| MEMBER_LANGUAGES | (member_id, language) |
| MEMBER_ACCESSIBILITY_NEEDS | (member_id, accessibility_need) |

### Main functional dependencies

- DISTRICTS: `district_id -> district_name, province`
- HOUSEHOLDS: `household_id -> district_id, residence_type, household_size`
- MEMBERS: `member_id -> household_id, sex, age_years, relationship_to_head, member_status`
- PROVIDERS: `provider_id -> provider_name, district_id, provider_type`
- ENROLLMENTS: `enrollment_id -> member_id, coverage_period, start_date, end_date, payment_status`
- CONTRIBUTIONS: `contribution_id -> enrollment_id, payment_date, amount_rwf, payment_method`
- CLAIMS: `claim_id -> enrollment_id, provider_id, claim_date, claim_status, claimed_amount_rwf`
- SERVICES: `service_id -> service_name`
- CLAIM_SERVICES: `(claim_id, service_id) -> quantity`
- MEMBER_LANGUAGES: `(member_id, language)` identifies each member-language fact.
- MEMBER_ACCESSIBILITY_NEEDS: `(member_id, accessibility_need)` identifies each member-need fact.

### One-enrollment-per-member business rule

The project owner has specified that each member must have only one enrollment record. The logical design must therefore enforce `ENROLLMENTS.member_id` as both a foreign key to MEMBERS and a unique, required value. This is a business rule and must be implemented as a UNIQUE constraint in Phase IV. It does not replace the primary key `enrollment_id`.

## 7. Mapping from raw attributes to 3NF relations

| Raw field(s) | Target relation and attribute(s) |
|---|---|
| member_id | MEMBERS.member_id |
| household_id | HOUSEHOLDS.household_id; MEMBERS.household_id |
| district, province | DISTRICTS.district_name, province; HOUSEHOLDS and PROVIDERS reference district_id |
| residence_type, household_size | HOUSEHOLDS |
| sex, age_years, relationship_to_head | MEMBERS |
| member_status | MEMBERS |
| enrollment_id, coverage_period, start_date, end_date, payment_status | ENROLLMENTS |
| contribution_amount, payment_date, payment_method | CONTRIBUTIONS |
| claim_id, claim_date, claim_status, claimed_amount_rwf | CLAIMS |
| provider_name | PROVIDERS.provider_name; CLAIMS references provider_id |
| services | SERVICES and CLAIM_SERVICES |
| languages | MEMBER_LANGUAGES |
| accessibility_needs | MEMBER_ACCESSIBILITY_NEEDS |

The raw `district` text is mapped to a district identifier after standardization during Phase IV. The raw `provider_name` is mapped to a provider identifier through provider matching during Phase IV. Raw semicolon-separated lists must be split into atomic association rows. Text amounts and date strings must be converted to appropriate database types during Phase IV. The missing and invalid raw values documented in the dataset card must be handled in the cleaning log.

## 8. Conclusion

The raw dataset combines multiple business entities and multivalued attributes in a single wide CSV. 1NF removes repeating groups and makes values atomic. 2NF removes partial dependencies, illustrated by separating service descriptions from the composite claim-service relation. 3NF removes transitive dependencies by storing district descriptions in DISTRICTS and referencing them from HOUSEHOLDS and PROVIDERS.

The resulting logical design has 11 related relations, with primary keys, foreign keys, and composite keys where appropriate. The raw CSV remains unchanged; data cleaning, type conversion, and Oracle constraint implementation are Phase IV activities.

## 9. Scope note: 4NF

The instructor's required deliverable is UNF → 1NF → 2NF → 3NF. The separate `MEMBER_LANGUAGES` and `MEMBER_ACCESSIBILITY_NEEDS` relations also avoid combining independent multivalued facts, which is consistent with the motivation for Fourth Normal Form (4NF). This is an additional design observation, not a replacement for the required 3NF explanation.
