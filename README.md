# Mutuelle de Santé — Phase II package

This project models how Rwanda's Community-Based Health Insurance (Mutuelle de Santé) system manages member registration, contributions, coverage activation, healthcare services, and claims. It identifies the main actors and illustrates the process from registration through claims approval.

The business-process diagrams are available in [Docs/Business_process/business_process_diagram.pdf](Docs/Business_process/business_process_diagram.pdf) and [Docs/Business_process/business_process_explanation.pdf](Docs/Business_process/business_process_explanation.pdf).

This package also contains:
- `data/raw/mutuelle_raw_synthetic.csv`: raw wide synthetic file (500 generated member rows plus 1 deliberately duplicated row).
- `data/normalized/`: 11 related normalized CSV tables.
- `data/dataset_card.md`: dataset provenance and quality profile (the Phase II submission location).
- `Docs/design/normalization.md`: UNF → 1NF → 2NF → 3NF → 4NF walkthrough and anomaly explanation.
- `Docs/design/data_dictionary.md`: columns, keys, constraints, and relationships.
- `Docs/design/raw_field_mapping.md`: Phase II Task 5 mapping of all 25 raw CSV fields to the 3NF relations and planned Phase IV transformations.
- `Docs/design/erd.png`: logical ERD in crow's-foot notation (rendered from `Docs/design/erd.dot`).
- `Docs/design/erd.dot`: editable Graphviz source for the logical ERD.

**Important:** This is synthetic practice data, not real government Mutuelle records. See the dataset cards for contextual sources and access caveats.


## Phase III — Oracle PDB setup

The initial PDB creation script is in [database/setup/01_create_pdb.sql](database/setup/01_create_pdb.sql). It prompts for the assigned group letter and first name, validates the 30-character PDB-name limit, requires Oracle Managed Files to be configured in CDB$ROOT, creates and opens the PDB, and saves its state.

See [database/setup/README.md](database/setup/README.md) for prerequisites and execution instructions. The script is prepared but must be run in the student's Oracle environment; GitHub cannot create the local Oracle PDB or provide the required execution screenshots.
