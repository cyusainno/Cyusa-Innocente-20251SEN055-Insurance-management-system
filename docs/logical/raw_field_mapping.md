# Phase II — Task 5: Raw Field-to-3NF Mapping

## 1. Purpose

This document maps every column in the original raw CSV to its destination relation and attribute(s) in the logical 3NF design. It also records transformations and type conversions to be performed during Phase IV.

**Raw source:** `data/raw/mutuelle_raw_synthetic.csv`  
**Raw structure:** 501 rows, 25 columns, CSV text fields.  
**Target design:** 11 logical relations documented in `docs/logical/data_dictionary.md`.

The raw CSV must remain unchanged. The transformations below are a plan for Phase IV staging, cleaning, and loading; they are not instructions to edit the raw file now.

## 2. Complete raw-field mapping

| No. | Raw field | Target table.column(s) | Mapping / transformation | Phase IV type or cleaning action |
|---:|---|---|---|---|
| 1 | `member_id` | `MEMBERS.member_id`; referenced by `ENROLLMENTS.member_id`, `MEMBER_LANGUAGES.member_id`, `MEMBER_ACCESSIBILITY_NEEDS.member_id` | Preserve the synthetic member identifier; check duplicate raw row before loading. | Keep as character data; enforce primary key in MEMBERS. |
| 2 | `household_id` | `HOUSEHOLDS.household_id`; `MEMBERS.household_id` | Store household once; reference it from each member. | Keep as character data; enforce PK/FK. |
| 3 | `district` | `DISTRICTS.district_name`; referenced by `HOUSEHOLDS.district_id` and `PROVIDERS.district_id` through district lookup | Standardize spelling/case/labels (including Gasabo variants) and match to one `district_id`. | Trim and standardize controlled district labels. |
| 4 | `province` | `DISTRICTS.province` | Store once with the district record. | Trim and standardize text; validate consistency for each district. |
| 5 | `residence_type` | `HOUSEHOLDS.residence_type` | Store at household level. | Trim text; validate allowed values such as Urban/Rural. |
| 6 | `household_size` | `HOUSEHOLDS.household_size` | Store as a household attribute, not repeated member data. | Convert text to whole-number numeric value; validate positive values. |
| 7 | `sex` | `MEMBERS.sex` | Store with the member. | Trim text; validate permitted values. |
| 8 | `age_years` | `MEMBERS.age_years` | Store with the member. | Convert text to whole-number numeric value; validate nonnegative age range. |
| 9 | `relationship_to_head` | `MEMBERS.relationship_to_head` | Store with the member. | Trim text; validate permitted relationship values. |
| 10 | `enrollment_id` | `ENROLLMENTS.enrollment_id` | Preserve the enrollment identifier. | Keep as character data; enforce primary key. |
| 11 | `coverage_period` | `ENROLLMENTS.coverage_period` | Store with the enrollment. | Trim text; validate project coverage-period format. |
| 12 | `start_date` | `ENROLLMENTS.start_date` | Store enrollment start date. One raw value is blank. | Convert ISO date text (`YYYY-MM-DD`) to DATE; investigate missing value before loading a required column. |
| 13 | `end_date` | `ENROLLMENTS.end_date` | Store enrollment end date. | Convert ISO date text to DATE; validate it is not earlier than start date. |
| 14 | `payment_status` | `ENROLLMENTS.payment_status` | Store enrollment payment status. | Trim text; validate statuses such as Paid, Pending, Waived. |
| 15 | `contribution_amount` | `CONTRIBUTIONS.amount_rwf` | Create a contribution row for a recorded payment amount and its enrollment. | Convert text to numeric RWF; investigate the nonnumeric value `five thousand`; assess blanks as no recorded payment versus missing data. |
| 16 | `payment_date` | `CONTRIBUTIONS.payment_date` | Store payment date in the contribution record. | Convert ISO date text to DATE; assess blanks consistently with contribution records. |
| 17 | `payment_method` | `CONTRIBUTIONS.payment_method` | Store payment channel in the contribution record. | Trim text; validate methods such as Mobile Money, Cash, Bank. |
| 18 | `claim_id` | `CLAIMS.claim_id`; referenced by `CLAIM_SERVICES.claim_id` | Create a claim record only where a claim identifier exists. | Keep as character data; enforce primary key. Blank indicates no claim unless evidence shows otherwise. |
| 19 | `provider_name` | `PROVIDERS.provider_name`; `CLAIMS.provider_id` | Match provider name to a provider record and use its `provider_id` in CLAIMS. | Trim and standardize provider names; match/create provider lookup records before loading claims. |
| 20 | `claim_date` | `CLAIMS.claim_date` | Store with claim. | Convert ISO date text to DATE; assess blanks as no claim versus incomplete claim. |
| 21 | `claim_status` | `CLAIMS.claim_status` | Store with claim. | Trim text; validate statuses such as Approved, Rejected, Submitted, Paid. |
| 22 | `claimed_amount_rwf` | `CLAIMS.claimed_amount_rwf` | Store amount requested for claim. | Convert text to numeric RWF; validate nonnegative or positive amount according to business rule. |
| 23 | `services` | `SERVICES.service_name`; `CLAIM_SERVICES.service_id` and `CLAIM_SERVICES.claim_id` | Split semicolon-separated service names into one claim-service association per service; match each name to `service_id`. | Split list values, trim items, standardize names, and load SERVICES before CLAIM_SERVICES. |
| 24 | `languages` | `MEMBER_LANGUAGES.member_id`; `MEMBER_LANGUAGES.language` | Split semicolon-separated languages into one row per member-language pair. | Split list values, trim and standardize each language; use composite PK (`member_id, language`). |
| 25 | `accessibility_needs` | `MEMBER_ACCESSIBILITY_NEEDS.member_id`; `MEMBER_ACCESSIBILITY_NEEDS.accessibility_need` | Split values into one row per member-need pair. | Split if needed, trim and standardize each need; use composite PK (`member_id, accessibility_need`). |

## 3. Fields represented through lookup identifiers

- `district` is standardized and matched to `DISTRICTS.district_id`. HOUSEHOLDS and PROVIDERS store the identifier, not repeated district descriptions.
- `provider_name` is matched to `PROVIDERS.provider_id`. CLAIMS stores `provider_id`.
- Each service name is matched to `SERVICES.service_id`. CLAIM_SERVICES stores the claim/service pair.

These are lookup and matching operations during Phase IV; the original raw fields are still accounted for.

## 4. Fields dropped

**No raw columns are intentionally dropped** in the current logical design. All 25 raw fields map to target attributes or to a lookup/association process above.

The raw CSV is member-centred and contains at most one summarized contribution and one summarized claim per row. The normalized schema supports multiple contributions and claims per enrollment, but the raw file does not provide a full event history beyond the values in its columns.

## 5. Phase IV cleaning and conversion checklist

1. Preserve the original raw CSV unchanged and load its fields into a text-based staging table.
2. Detect and investigate the one exact duplicate raw row before inserting into MEMBERS.
3. Trim leading/trailing spaces in text fields.
4. Standardize district labels, including the observed Gasabo variants.
5. Match standardized district names to DISTRICTS identifiers.
6. Match provider names to PROVIDERS identifiers.
7. Convert `household_size` and `age_years` from text to whole numbers.
8. Convert `contribution_amount` and `claimed_amount_rwf` from text to numeric RWF; investigate `five thousand`.
9. Convert `start_date`, `end_date`, `payment_date`, and `claim_date` from ISO text to DATE.
10. Investigate the blank `start_date` before loading into the required enrollment column.
11. Distinguish optional blank payment/claim fields from incomplete event records; do not create child records without required identifying data.
12. Split `services`, `languages`, and `accessibility_needs` on semicolons and trim each resulting value.
13. Load parent relations before child relations: DISTRICTS, HOUSEHOLDS, MEMBERS, PROVIDERS, ENROLLMENTS, SERVICES, followed by CONTRIBUTIONS, CLAIMS, CLAIM_SERVICES, MEMBER_LANGUAGES, MEMBER_ACCESSIBILITY_NEEDS.
14. Enforce the business rule that `ENROLLMENTS.member_id` is UNIQUE and NOT NULL, because each member may have at most one enrollment record.
15. Record the number of rows affected by every cleaning and transformation step.

## 6. Notes and assumptions to confirm during Phase IV

- A blank claim-related field is treated as absence of a claim only when claim_id and the other claim attributes are absent. Incomplete claim records must be investigated rather than silently discarded.
- Blank contribution amount/date/method values must be assessed together to determine whether they represent no recorded contribution or an incomplete payment.
- The logical dictionary includes `CLAIM_SERVICES.quantity`, but the raw CSV has no explicit service quantity field. The current normalized CSV has a quantity column; its values must be treated as derived/synthetic normalized data unless a documented source rule explains their assignment. Do not claim quantity was sourced directly from the raw CSV.
- The raw CSV contains no provider ID, district ID, or service ID; these are assigned/matched from lookup relations during loading.
- The mapping includes MEMBERS.member_status as a target attribute in the current dictionary, but there is no member_status column in the raw CSV. Its value therefore needs an explicitly documented derivation/default rule during Phase IV or the data dictionary/schema must be revised. Do not silently imply it came from the raw source.

## 7. Conclusion

All 25 raw fields are accounted for in the logical design. No field is silently discarded. The mapping identifies lookup, splitting, standardization, and data-type conversion work needed in Phase IV while keeping the raw source unchanged.
