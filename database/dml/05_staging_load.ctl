-- ================================================================
-- SQL*Loader control file - Phase IV Task 7
-- Student: Cyusa Innocente | ID: 20251SEN055 | Group: B
-- Project: Rwanda Mutuelle de Sante / CBHI Management System
--
-- Run SQL*Loader from the repository root so the relative INFILE
-- path below resolves to the project's raw CSV.
-- ================================================================

OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/raw/mutuelle_raw_synthetic.csv'
APPEND
INTO TABLE STG_MUTUELLE_RAW
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    member_id,
    household_id,
    district,
    province,
    residence_type,
    household_size,
    sex,
    age_years,
    relationship_to_head,
    enrollment_id,
    coverage_period,
    start_date,
    end_date,
    payment_status,
    contribution_amount,
    payment_date,
    payment_method,
    claim_id,
    provider_name,
    claim_date,
    claim_status,
    claimed_amount_rwf,
    services,
    languages,
    accessibility_needs
)
