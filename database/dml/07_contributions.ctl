-- ================================================================
-- Student: Cyusa Innocente | Student ID: 20251SEN055 | Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase IV - Task 9: Load contributions CSV into all-text IMP staging table.
-- Run SQL*Loader from the repository root. Header row is skipped.
-- ================================================================

OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/contributions.csv'
REPLACE
INTO TABLE imp_contributions
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    contribution_id,
    enrollment_id,
    payment_date,
    amount_rwf,
    payment_method
)
