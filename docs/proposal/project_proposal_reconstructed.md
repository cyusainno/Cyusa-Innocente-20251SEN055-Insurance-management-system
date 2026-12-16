# Reconstructed Project Proposal Draft
## Rwanda Mutuelle de Santé — Community-Based Health Insurance Management System

**Student:** Cyusa Innocente  
**Student ID:** 20251SEN055  
**Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Institution:** Adventist University of Central Africa (AUCA)

> **Document status:** This is a reconstructed proposal draft prepared during Phase VII from the project's documented scope and implemented database. It is not represented as the original Phase 0 proposal or as a document submitted at the beginning of the project. The student must review it, correct any details that do not match the original project intention, and replace or supplement it with the original proposal if that document is available.

## 1. Project background

Community-Based Health Insurance (CBHI), commonly referred to in Rwanda as *Mutuelle de Santé*, is the context for this academic database project. The project models core information and operations associated with households, members, districts, providers, enrolments, contributions, claims and health services.

The purpose of the project is to demonstrate how a relational database can organize related information, enforce data integrity and apply database-side business rules. The implementation is an academic prototype using synthetic teaching records. It is not an official government information system and is not connected to government or health-provider production systems.

## 2. Problem statement

A wide, denormalized dataset can contain repeated attributes, multi-valued fields and inconsistent values. Such a structure makes it difficult to maintain relationships between households, members, coverage enrolments, contributions, providers and claims, and to apply consistent validation rules.

The project addresses this database-design problem by transforming a synthetic source dataset into a normalized Oracle relational schema. Database constraints and PL/SQL routines are used to validate relationships and support common operations. Security controls and audit logging are added so that permitted and denied database actions can be examined. A read-only dashboard provides a practical monitoring interface over the database.

This statement describes the academic problem represented by the project dataset. It does not claim that a production Rwandan CBHI system has these deficiencies.

## 3. Main objective

To design, implement, test and demonstrate an Oracle-based Community-Based Health Insurance management database that organizes member, household, coverage, contribution and claim information while enforcing data-integrity, business and security rules through SQL and PL/SQL.

## 4. Specific objectives

1. Describe the main CBHI information entities and the business process represented by the academic case.
2. Inspect the source data, identify quality issues and document the cleaning and transformation decisions.
3. Produce a relational design and normalize the data to reduce repetition and improve integrity.
4. Implement the schema in Oracle Database 21c XE using primary keys, foreign keys, unique constraints, check constraints, indexes and views.
5. Load the prepared data through reproducible staging and import steps, then validate the resulting records.
6. Implement PL/SQL procedures, functions, packages and analytical queries for selected CBHI operations.
7. Apply database-side security rules, role-based access, triggers and audit logging.
8. Demonstrate operational and security information through a read-only dashboard connected to the assigned Oracle PDB.

## 5. Project scope

The implemented logical model contains the following eleven operational relations:

- Districts
- Households
- Members
- Providers
- Enrollments
- Contributions
- Claims
- Services
- Claim services
- Member languages
- Member accessibility needs

The project includes data staging, cleaning, normalization, schema creation, validation, PL/SQL business operations, analytical queries, security controls, audit logging and a monitoring dashboard. The Oracle environment uses the assigned PDB `B_20251SEN055_CYUSA_MS_DB` and schema owner `CYUSA_ADMIN`.

The Phase VI database policy restricts selected DML operations on weekdays and configured public holidays, records allowed and denied attempts in an audit log, and uses database roles to separate operational, audit, holiday-management and read-only access.

The Phase VII innovation is a Streamlit security and operations dashboard. It reads database information using a dedicated read-only account; it is not intended to replace database-side validation or bypass PL/SQL and trigger rules.

## 6. Data source and provenance

The implementation uses a locally generated synthetic CSV file at `data/raw/mutuelle_raw_synthetic.csv`. The file contains 501 raw rows, including one deliberately duplicated record, and 25 columns. Cleaning produces 500 unique member rows for the subsequent data workflow.

The dataset was generated for academic teaching purposes. It is not an official NISR dataset and does not represent actual beneficiaries, patients, providers, contributions or claims. NISR Rwanda DHS 2019–20 and EICV7 catalogue pages are contextual references only; they are not the source of the project's synthetic records.

No external dataset licence applies to the locally generated records. A reuse licence should not be claimed unless it has been formally applied and confirmed.

## 7. Proposed methodology

The project follows a database-development workflow:

1. **Business understanding:** identify the entities, actors and main information flows represented by the CBHI case.
2. **Data inspection:** profile the synthetic source file and record duplication, missing values, inconsistent labels, multi-valued attributes and formatting problems.
3. **Data design:** map source attributes to entities and relationships, normalize the logical model, and prepare an ERD and data dictionary.
4. **Database implementation:** create the Oracle PDB environment, tablespaces, tables, constraints, indexes and views.
5. **Data preparation and loading:** preserve the raw stage, clean and transform the data, load normalized relations and reconcile row counts.
6. **Database programming:** implement and test reusable PL/SQL procedures, functions, packages and analytical queries.
7. **Security and auditing:** implement database roles, DML policy enforcement, audit logging and tests for access control and unsafe input handling.
8. **Innovation and demonstration:** connect a read-only Streamlit dashboard to the assigned PDB and demonstrate the resulting operational and audit views.

## 8. Expected outputs

The expected project outputs are:

- Business-process documentation.
- Logical and physical entity-relationship diagrams.
- Normalization explanation and data dictionary.
- Synthetic dataset documentation, cleaning evidence and data-lineage notes.
- Oracle setup, DDL, DML, loading and validation scripts.
- PL/SQL procedures, functions, packages, analytical queries and tests.
- Security roles, triggers, audit package, audit log and security test evidence.
- A live read-only security and operations dashboard.
- A documented data pipeline, Phase VI report and final presentation.

## 9. Success criteria

The project is considered technically successful when:

- The relational schema and database objects compile and validate in the assigned PDB.
- The cleaned and normalized data can be loaded through documented steps and reconciled against recorded row counts.
- PL/SQL operations demonstrate the expected business workflows and transaction handling.
- Security rules reject prohibited actions and preserve corresponding audit records.
- A read-only dashboard account can display operational and audit information without receiving operational DML privileges.
- The student can explain the architecture and demonstrate the implementation on the student's own Oracle PDB.

## 10. Assumptions, constraints and limitations

- The project is an academic prototype and uses synthetic data only.
- Oracle Database 21c XE and the assigned PDB are available for implementation and demonstration.
- Dashboard access is local and read-only.
- The project does not integrate with government identity, payment, claims or health-provider systems.
- It is not a production-ready platform and does not establish actual insurance eligibility or authorize real healthcare claims.
- Any unresolved data-quality issue must remain documented until an authoritative basis for correction is available.

## 11. Ethical and data-protection considerations

The project avoids real beneficiary and patient data by using synthetic teaching records. Database credentials must be kept outside the repository. Access to operational tables is restricted by database roles, and audit records are used to support accountability during testing. Any future use of real data would require appropriate authorization, lawful access, privacy safeguards and an approved data-governance process.

## 12. References

- Oracle. (n.d.). *Oracle Database 21c documentation*. https://docs.oracle.com/en/database/oracle/oracle-database/21/
- Oracle. (n.d.). *python-oracledb documentation*. https://python-oracledb.readthedocs.io/en/stable/
- Streamlit. (n.d.). *Streamlit documentation*. https://docs.streamlit.io/
- National Institute of Statistics of Rwanda. (n.d.). *Rwanda DHS 2019–20 microdata catalogue*. https://microdata.statistics.gov.rw/index.php/catalog/98
- National Institute of Statistics of Rwanda. (n.d.). *EICV7 data archive*. https://microdata.statistics.gov.rw/index.php/catalog/121

---

**Review required before submission:** Compare this reconstructed draft with the original Phase 0 intent, correct any mismatch, and include the original proposal separately if it can be recovered. Do not describe this reconstructed draft as the original submission.
