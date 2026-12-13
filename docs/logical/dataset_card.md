# Dataset Card — Rwanda Mutuelle de Santé (Synthetic Teaching Dataset)

## Important status
This is a **synthetic dataset generated for database-normalization practice**. It is not an official Rwandan government dataset and contains no real beneficiaries, patients, facilities, claims, or payment transactions. Do not represent it as real administrative data.

## Public contextual sources
- NISR Rwanda DHS 2019–20 household microdata catalog: https://microdata.statistics.gov.rw/index.php/catalog/98
- NISR Rwanda DHS 2019–20 persons file includes a health-insurance variable with a Mutuelle/community health insurance category.
- NISR EICV7 data archive: https://microdata.statistics.gov.rw/index.php/catalog/121
These sources establish the real-world context and potential variables; the CSV records in this package were not downloaded from them.

## Source link and licence
- Record source: locally generated synthetic data (Python random-data generator).
- External source licence: not applicable to the synthetic records.
- Suggested licence for this generated teaching material: CC0 / public-domain dedication by the creator of this package; check institutional requirements before redistribution.

## Format, size and collection
- Format: CSV (UTF-8), comma-separated.
- Raw file: `mutuelle_raw_synthetic.csv`
- Raw rows: 501 including one deliberately inserted duplicate; 500 unique generated member records.
- Generated on: 2026-12-09.
- One raw record represents: one synthetic Mutuelle member with household, district, enrollment, contribution/claim summary, service list, languages and accessibility needs.

## Tables in normalized package
Districts, Households, Members, Providers, Enrollments, Contributions, Claims, Services, Claim_Services, Member_Languages, Member_Accessibility_Needs.

## Data quality profile (intentionally planted for teaching)
- Duplicate full rows: 1 (the final row duplicates the first row).
- Missing enrollment start date: 1.
- District spelling/format variants: at least 3 forms for Gasabo across the file (Gasabo, Gasabo District, GASABO).
- Contribution amount stored as non-numeric text: 1 (`five thousand`).
- Repeating/multi-valued fields: `services`, `languages`, and `accessibility_needs` contain semicolon-separated values.
- These defects are in the raw file only; the normalized teaching tables are generated separately and are not a substitute for a Phase IV cleaning log.

## Limitations
The dataset is synthetic and statistically illustrative only. It cannot support conclusions about actual Mutuelle coverage, utilization, costs, or district performance. The NISR microdata catalogs may require registration or approval to download and may have their own access/licence conditions.
