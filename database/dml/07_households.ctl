-- ================================================================
-- Student: Cyusa Innocente | Student ID: 20251SEN055 | Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase IV - Task 9: Load households CSV into all-text IMP staging table.
-- Run SQL*Loader from the repository root. Header row is skipped.
-- ================================================================

OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/households.csv'
REPLACE
INTO TABLE imp_households
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    household_id,
    district_id,
    residence_type,
    household_size
)
