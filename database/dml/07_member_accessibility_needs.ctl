-- ================================================================
-- Student: Cyusa Innocente | Student ID: 20251SEN055 | Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase IV - Task 9: Load member_accessibility_needs CSV into all-text IMP staging table.
-- Run SQL*Loader from the repository root. Header row is skipped.
-- ================================================================

OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET AL32UTF8
INFILE 'data/normalized/member_accessibility_needs.csv'
REPLACE
INTO TABLE imp_member_accessibility_needs
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
    member_id,
    accessibility_need
)
