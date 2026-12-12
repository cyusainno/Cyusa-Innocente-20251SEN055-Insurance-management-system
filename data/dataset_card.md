# Dataset Card — Rwanda Mutuelle de Santé (Synthetic Teaching Dataset)

## Dataset status and provenance
This is a synthetic dataset generated locally for database-normalization and Oracle database development practice. It is not an official Rwandan government dataset and contains no real beneficiaries, patients, facilities, claims, or payment transactions.

The dataset was generated using a Python random-data generator. The exact raw CSV used for this project is stored at `data/raw/mutuelle_raw_synthetic.csv`. The NISR links below provide contextual information only; the records in this CSV were not downloaded from those sources.

## Public contextual sources
- NISR Rwanda DHS 2019–20 household microdata catalog: https://microdata.statistics.gov.rw/index.php/catalog/98
- NISR EICV7 data archive: https://microdata.statistics.gov.rw/index.php/catalog/121

These sources provide real-world context for household and health-insurance data. Access may require registration or approval and each source has its own licence and access conditions.

## Source and licence
- Record source: locally generated synthetic data (Python random-data generator).
- External source licence: not applicable to these generated records.
- Redistribution: confirm the creator's and institution's requirements before redistributing. CC0 was suggested for this teaching material, but should not be treated as an established licence unless the creator has formally applied it.

## Format, size and collection
- Format: CSV, UTF-8, comma-separated.
- Raw file: `mutuelle_raw_synthetic.csv`.
- Rows: 501, including one deliberately duplicated row.
- Columns: 25.
- File size: 91,422 bytes.
- Generated on: 2026-12-09.
- One raw record represents: one synthetic Mutuelle member, with household, district, enrollment, contribution/claim summary, services, languages and accessibility-needs attributes.

## Data-quality assessment (raw file; no cleaning performed)
Assessment was performed on the original raw CSV. Blank fields were counted separately from invalid values. Blank optional claim/payment fields are not automatically classified as errors.

### Duplicates
- Exact duplicate rows beyond the first occurrence: 1.
- Rows participating in an exact-duplicate pair: 2.
- Duplicate `member_id` occurrences beyond the first: 1.
- The duplicated row is the final row, which duplicates the first row.

### Blank values
- `start_date`: 1.
- `contribution_amount`: 109.
- `payment_date`: 109.
- `payment_method`: 109.
- `claim_id`: 272.
- `provider_name`: 272.
- `claim_date`: 272.
- `claim_status`: 272.
- `claimed_amount_rwf`: 272.
- `services`: 272.
- `accessibility_needs`: 122.
- The other 14 columns contain no blank values.

These are raw blank counts. In particular, blank claim fields may represent members without a claim, and blank payment fields may represent records without a contribution entry. Their business meaning must be confirmed during Phase IV cleaning and validation.

### Inconsistent district labels
There are 14 distinct raw district labels representing 12 district names. Gasabo appears in three forms:
- `Gasabo`: 33 rows
- `GASABO`: 1 row
- `Gasabo District`: 1 row

### Invalid numeric values
- `contribution_amount`: 1 nonblank value is nonnumeric (`five thousand`).
- `household_size`: 0 invalid nonblank numeric values.
- `age_years`: 0 invalid nonblank numeric values.
- `claimed_amount_rwf`: 0 invalid nonblank numeric values.

### Date validation
- `start_date`: 1 blank; 0 malformed nonblank dates.
- `end_date`: 0 blank; 0 malformed nonblank dates.
- `payment_date`: 109 blank; 0 malformed nonblank dates.
- `claim_date`: 272 blank; 0 malformed nonblank dates.

### Repeating and multivalued attributes
- `services`: 115 rows contain multiple semicolon-separated values.
- `languages`: 232 rows contain multiple semicolon-separated values.
- `accessibility_needs`: 0 rows contain multiple semicolon-separated values.
- The `services`, `languages`, and `accessibility_needs` columns are multivalued attributes that require separate relations in the normalized design.

## Phase II data-quality conclusion
The raw file meets the minimum 500-row requirement and contains deliberate teaching-quality issues: one exact duplicate, one missing enrollment start date, three Gasabo label variants, one nonnumeric contribution amount, and semicolon-separated multivalued attributes. No cleaning has been applied to the raw file. All corrections and transformations must be recorded during Phase IV, while preserving this original raw file unchanged.

## Normalized tables in the project package
DISTRICTS, HOUSEHOLDS, MEMBERS, PROVIDERS, ENROLLMENTS, CONTRIBUTIONS, CLAIMS, SERVICES, CLAIM_SERVICES, MEMBER_LANGUAGES, MEMBER_ACCESSIBILITY_NEEDS.
