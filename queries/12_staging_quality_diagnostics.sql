-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 8: Source staging data-quality diagnostics
--
-- Run as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB after Task 7.
-- This script is READ-ONLY. It does not update or delete raw rows.
-- Use the results to establish exact cleaning and audit counts.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 220
SET PAGESIZE 100
SET TRIMSPOOL ON

PROMPT ================================================================
PROMPT 1. Confirm source row count
PROMPT ================================================================

SELECT COUNT(*) AS raw_staging_rows
FROM stg_mutuelle_raw;

PROMPT ================================================================
PROMPT 2. Count exact duplicate rows across all 25 source columns
PROMPT ================================================================

SELECT COUNT(*) AS exact_duplicate_excess_rows
FROM (
    SELECT ROW_NUMBER() OVER (
        PARTITION BY
            member_id, household_id, district, province, residence_type,
            household_size, sex, age_years, relationship_to_head,
            enrollment_id, coverage_period, start_date, end_date,
            payment_status, contribution_amount, payment_date,
            payment_method, claim_id, provider_name, claim_date,
            claim_status, claimed_amount_rwf, services, languages,
            accessibility_needs
        ORDER BY ROWID
    ) AS duplicate_sequence
    FROM stg_mutuelle_raw
)
WHERE duplicate_sequence > 1;

PROMPT ================================================================
PROMPT 3. Repeated member IDs (member rows requiring review)
PROMPT ================================================================

SELECT member_id, COUNT(*) AS occurrences
FROM stg_mutuelle_raw
GROUP BY member_id
HAVING COUNT(*) > 1
ORDER BY member_id;

PROMPT ================================================================
PROMPT 4. District spellings and row frequencies
PROMPT ================================================================

SELECT district, COUNT(*) AS rows_using_label
FROM stg_mutuelle_raw
GROUP BY district
ORDER BY UPPER(district);

PROMPT ================================================================
PROMPT 5. Invalid nonnumeric contribution amounts
PROMPT ================================================================

SELECT contribution_amount, COUNT(*) AS affected_rows
FROM stg_mutuelle_raw
WHERE contribution_amount IS NOT NULL
  AND NOT REGEXP_LIKE(TRIM(contribution_amount), '^[0-9]+([.][0-9]+)?$')
GROUP BY contribution_amount
ORDER BY contribution_amount;

PROMPT ================================================================
PROMPT 6. Other numeric conversion problems
PROMPT ================================================================

SELECT 'HOUSEHOLD_SIZE' AS source_column, household_size AS bad_value, COUNT(*) AS affected_rows
FROM stg_mutuelle_raw
WHERE household_size IS NOT NULL
  AND NOT REGEXP_LIKE(TRIM(household_size), '^[0-9]+$')
GROUP BY household_size
UNION ALL
SELECT 'AGE_YEARS', age_years, COUNT(*)
FROM stg_mutuelle_raw
WHERE age_years IS NOT NULL
  AND NOT REGEXP_LIKE(TRIM(age_years), '^[0-9]+$')
GROUP BY age_years
UNION ALL
SELECT 'CLAIMED_AMOUNT_RWF', claimed_amount_rwf, COUNT(*)
FROM stg_mutuelle_raw
WHERE claimed_amount_rwf IS NOT NULL
  AND NOT REGEXP_LIKE(TRIM(claimed_amount_rwf), '^[0-9]+([.][0-9]+)?$')
GROUP BY claimed_amount_rwf
ORDER BY source_column, bad_value;

PROMPT ================================================================
PROMPT 7. Invalid date strings (blank dates are reported separately)
PROMPT ================================================================

SELECT 'START_DATE' AS source_column, start_date AS bad_value, COUNT(*) AS affected_rows
FROM stg_mutuelle_raw
WHERE start_date IS NOT NULL
  AND VALIDATE_CONVERSION(TRIM(start_date) AS DATE, 'YYYY-MM-DD') = 0
GROUP BY start_date
UNION ALL
SELECT 'END_DATE', end_date, COUNT(*)
FROM stg_mutuelle_raw
WHERE end_date IS NOT NULL
  AND VALIDATE_CONVERSION(TRIM(end_date) AS DATE, 'YYYY-MM-DD') = 0
GROUP BY end_date
UNION ALL
SELECT 'PAYMENT_DATE', payment_date, COUNT(*)
FROM stg_mutuelle_raw
WHERE payment_date IS NOT NULL
  AND VALIDATE_CONVERSION(TRIM(payment_date) AS DATE, 'YYYY-MM-DD') = 0
GROUP BY payment_date
UNION ALL
SELECT 'CLAIM_DATE', claim_date, COUNT(*)
FROM stg_mutuelle_raw
WHERE claim_date IS NOT NULL
  AND VALIDATE_CONVERSION(TRIM(claim_date) AS DATE, 'YYYY-MM-DD') = 0
GROUP BY claim_date
ORDER BY source_column, bad_value;

PROMPT ================================================================
PROMPT 8. Blank date counts
PROMPT ================================================================

SELECT
    SUM(CASE WHEN start_date IS NULL THEN 1 ELSE 0 END) AS blank_start_date_rows,
    SUM(CASE WHEN end_date IS NULL THEN 1 ELSE 0 END) AS blank_end_date_rows,
    SUM(CASE WHEN payment_date IS NULL THEN 1 ELSE 0 END) AS blank_payment_date_rows,
    SUM(CASE WHEN claim_date IS NULL THEN 1 ELSE 0 END) AS blank_claim_date_rows
FROM stg_mutuelle_raw;

PROMPT ================================================================
PROMPT 9. Rows containing leading/trailing whitespace
PROMPT ================================================================

SELECT COUNT(*) AS rows_with_outer_whitespace
FROM stg_mutuelle_raw
WHERE (member_id IS NOT NULL AND member_id <> TRIM(member_id))
   OR (household_id IS NOT NULL AND household_id <> TRIM(household_id))
   OR (district IS NOT NULL AND district <> TRIM(district))
   OR (province IS NOT NULL AND province <> TRIM(province))
   OR (residence_type IS NOT NULL AND residence_type <> TRIM(residence_type))
   OR (household_size IS NOT NULL AND household_size <> TRIM(household_size))
   OR (sex IS NOT NULL AND sex <> TRIM(sex))
   OR (age_years IS NOT NULL AND age_years <> TRIM(age_years))
   OR (relationship_to_head IS NOT NULL AND relationship_to_head <> TRIM(relationship_to_head))
   OR (enrollment_id IS NOT NULL AND enrollment_id <> TRIM(enrollment_id))
   OR (coverage_period IS NOT NULL AND coverage_period <> TRIM(coverage_period))
   OR (start_date IS NOT NULL AND start_date <> TRIM(start_date))
   OR (end_date IS NOT NULL AND end_date <> TRIM(end_date))
   OR (payment_status IS NOT NULL AND payment_status <> TRIM(payment_status))
   OR (contribution_amount IS NOT NULL AND contribution_amount <> TRIM(contribution_amount))
   OR (payment_date IS NOT NULL AND payment_date <> TRIM(payment_date))
   OR (payment_method IS NOT NULL AND payment_method <> TRIM(payment_method))
   OR (claim_id IS NOT NULL AND claim_id <> TRIM(claim_id))
   OR (provider_name IS NOT NULL AND provider_name <> TRIM(provider_name))
   OR (claim_date IS NOT NULL AND claim_date <> TRIM(claim_date))
   OR (claim_status IS NOT NULL AND claim_status <> TRIM(claim_status))
   OR (claimed_amount_rwf IS NOT NULL AND claimed_amount_rwf <> TRIM(claimed_amount_rwf))
   OR (services IS NOT NULL AND services <> TRIM(services))
   OR (languages IS NOT NULL AND languages <> TRIM(languages))
   OR (accessibility_needs IS NOT NULL AND accessibility_needs <> TRIM(accessibility_needs));

PROMPT ================================================================
PROMPT 10. Confirm raw source is still read-only and available
PROMPT ================================================================

SELECT COUNT(*) AS raw_rows_preserved
FROM stg_mutuelle_raw;

PROMPT Diagnostics complete. No source rows were changed.
