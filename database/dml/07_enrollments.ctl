-- ================================================================
-- Student: Cyusa Innocente | Student ID: 20251SEN055 | Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase IV - Task 9: Load enrollments CSV into all-text IMP staging table.
-- Run SQL*Loader from the repository root. Header row is skipped.
-- ================================================================

OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/enrollments.csv'
REPLACE
INTO TABLE imp_enrollments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    enrollment_id,
    member_id,
    coverage_period,
    start_date,
    end_date,
    payment_status
)
