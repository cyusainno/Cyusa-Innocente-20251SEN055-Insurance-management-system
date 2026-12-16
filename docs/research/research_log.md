# Project Research Log — Available Evidence

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Project:** Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System  
**Course:** INSY 8311 — Database Development with PL/SQL

## Scope and provenance note

This file records research and design evidence that can be substantiated from the current repository. It is not represented as the original Phase 0 research log or as a replacement for a research log previously submitted to the instructor. The original Phase 0 research/proposal document was not present in the repository at the time of this review.

## Evidence reviewed

| Evidence | Finding recorded in the project | How it informed the work |
|---|---|---|
| `data/dataset_card.md` | The raw data is locally generated synthetic teaching data, not an official government dataset. It contains 501 rows, 25 columns and one deliberate duplicate. | The project documentation must describe the dataset honestly and must not imply that the records came from NISR. |
| Raw data quality profile | One exact duplicate, inconsistent district labels, one nonnumeric contribution amount, optional blanks and multi-valued attributes were documented. | The cleaning process preserves the raw stage and records transformations separately. |
| NISR DHS 2019–20 catalogue | Listed as contextual background only; not the source of the project's CSV records. | Context for household and health-insurance information; licence/access conditions are separate. |
| NISR EICV7 archive | Listed as contextual background only; not the source of the project's CSV records. | Context for household and socio-economic data; licence/access conditions are separate. |
| `docs/logical/normalization.md` and ERD | The conceptual data was separated into related relations and normalized through the project's documented normalisation process. | Supports the relational design and reduction of repeating groups and update anomalies. |
| `docs/design/data_dictionary.md` | Defines the physical Oracle columns, data types, keys, constraints and referential actions. | Guides DDL implementation and data validation. |

## Decisions and limitations recorded

1. The raw CSV remains identified as synthetic and is preserved as the original input.
2. The duplicated raw row is removed during cleaning, resulting in 500 unique member records.
3. District spelling variants are standardized in the cleaned data; transformations are recorded in the cleaning report.
4. The literal `five thousand` is converted to 5,000 RWF and documented.
5. Semicolon-separated repeating attributes are represented through related normalized tables.
6. NISR catalogue links are contextual references only. They are not claimed as downloaded datasets or as licences for the synthetic CSV.
7. Reuse/redistribution terms for the locally generated teaching data require confirmation; CC0 was suggested in documentation but was not formally applied.

## Original Phase 0 material still required

Add the original research log, problem investigation, source review and proposal that were prepared/submitted for Phase 0 if they exist outside this repository. Do not replace them with invented interview notes, stakeholder findings or citations. The present file only records the evidence that is verifiable from the committed project materials.
