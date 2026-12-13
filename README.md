# Mutuelle de Santé — Phase II package

This project models how Rwanda's Community-Based Health Insurance (Mutuelle de Santé) system manages member registration, contributions, coverage activation, healthcare services, and claims. It identifies the main actors and illustrates the process from registration through claims approval.

The business-process diagrams are available in [Docs/Business_process/business_process_diagram.pdf](Docs/Business_process/business_process_diagram.pdf) and [Docs/Business_process/business_process_explanation.pdf](Docs/Business_process/business_process_explanation.pdf).

This package also contains:
- `data/raw/mutuelle_raw_synthetic.csv`: raw wide synthetic file (500 generated member rows plus 1 deliberately duplicated row).
- `data/normalized/`: 11 related normalized CSV tables.
- `data/dataset_card.md`: dataset provenance and quality profile (the Phase II submission location).
- `docs/logical/normalization.md`: UNF → 1NF → 2NF → 3NF → 4NF walkthrough and anomaly explanation.
- `docs/logical/data_dictionary.md`: columns, keys, constraints, and relationships.
- `docs/logical/raw_field_mapping.md`: Phase II Task 5 mapping of all 25 raw CSV fields to the 3NF relations and planned Phase IV transformations.
- `docs/logical/erd.png`: logical ERD in crow's-foot notation (rendered from `docs/logical/erd.dot`).
- `docs/logical/erd.dot`: editable Graphviz source for the logical ERD.

**Important:** This is synthetic practice data, not real government Mutuelle records. See the dataset cards for contextual sources and access caveats.


## Phase III — Oracle PDB setup

The Phase III setup scripts are [01_create_pdb.sql](database/setup/01_create_pdb.sql), [02_create_user.sql](database/setup/02_create_user.sql), [03_tablespaces.sql](database/setup/03_tablespaces.sql), [04_archive_log.sql](database/setup/04_archive_log.sql), and [05_verify.sql](database/setup/05_verify.sql). It uses the assigned identity (Cyusa Innocente, ID `20251SEN055`, Group B) and generates the exact PDB name `b_20251sen055_cyusa_ms_db` (25 characters) when prompted with Group `B` and first name `Cyusa`. It validates the naming rules, requires Oracle Managed Files to be configured in CDB$ROOT, creates and opens the PDB, and saves its state. The admin username is `cyusa_admin`; the EM Express port required by the ID suffix is `5555`.

See [database/setup/README.md](database/setup/README.md) for prerequisites and execution instructions. The script is prepared but must be run in the student's Oracle environment; GitHub cannot create the local Oracle PDB or provide the required execution screenshots.


## Phase IV — Tables, Data Loading and Validation

Phase IV physical design deliverables:
- [Physical crow's-foot ERD (PNG)](docs/design/erd.png)
- [Editable ERD source (Graphviz DOT)](docs/design/erd.dot)
- [Physical data dictionary and referential-action decisions](docs/design/data_dictionary.md)

Implementation scripts for Phase IV will be maintained in `database/ddl/`, `database/dml/`, `database/tests/`, and `queries/` in accordance with the course brief.


### Phase IV physical build scripts (in progress)

- [Physical ERD PNG](docs/design/erd.png) and [editable ERD source](docs/design/erd.dot)
- [Physical data dictionary and FK delete-rule decisions](docs/design/data_dictionary.md)
- [DDL execution guide](database/ddl/README.md)
- [01 — Create 11 project tables](database/ddl/01_create_tables.sql)
- [02 — Add named PK, UQ, CK and FK constraints](database/ddl/02_constraints.sql)

Run the DDL only in the local PDB `B_20251SEN055_CYUSA_MS_DB` as `CYUSA_ADMIN`, following the guide. Do not run the later constraint script unless table creation has completed successfully.
