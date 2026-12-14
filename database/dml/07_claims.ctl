-- ================================================================
-- Student: Cyusa Innocente | Student ID: 20251SEN055 | Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase IV - Task 9: Load claims CSV into all-text IMP staging table.
-- Run SQL*Loader from the repository root. Header row is skipped.
-- ================================================================

OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/claims.csv'
REPLACE
INTO TABLE imp_claims
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    claim_id,
    enrollment_id,
    provider_id,
    claim_date,
    claim_status,
    claimed_amount_rwf
)
