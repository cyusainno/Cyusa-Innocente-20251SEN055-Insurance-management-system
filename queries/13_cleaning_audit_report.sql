-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 8: Cleaning audit and quality verification
-- Run after database/dml/06_clean.sql in the project PDB.
-- ================================================================

SET LINESIZE 220
SET PAGESIZE 100

PROMPT 1. Cleaning actions and affected row counts
SELECT audit_id, cleaning_step, rows_affected, details, executed_at
FROM data_cleaning_audit
ORDER BY audit_id;

PROMPT 2. Raw versus cleaned row counts
SELECT 'STG_MUTUELLE_RAW' AS table_name, COUNT(*) AS total_rows
FROM stg_mutuelle_raw
UNION ALL
SELECT 'STG_MUTUELLE_CLEAN', COUNT(*)
FROM stg_mutuelle_clean;

PROMPT 3. Confirm one row per member in cleaned data
SELECT COUNT(*) AS clean_rows,
       COUNT(DISTINCT member_id) AS distinct_member_ids
FROM stg_mutuelle_clean;

PROMPT 4. Confirm no exact duplicate rows remain
SELECT COUNT(*) AS exact_duplicate_excess_rows
FROM (
    SELECT ROW_NUMBER() OVER (
        PARTITION BY member_id
        ORDER BY ROWID
    ) AS rn
    FROM stg_mutuelle_clean
)
WHERE rn > 1;

PROMPT 5. Review standardized district and province pairs
SELECT district, province, COUNT(*) AS row_count
FROM stg_mutuelle_clean
GROUP BY district, province
ORDER BY district;

PROMPT 6. Confirm the corrected amount and province
SELECT member_id, district, province, contribution_amount
FROM stg_mutuelle_clean
WHERE member_id = 'MBR00028'
   OR member_id = 'MBR00034'
ORDER BY member_id;

PROMPT 7. Confirm typed columns
SELECT column_name, data_type
FROM user_tab_columns
WHERE table_name = 'STG_MUTUELLE_CLEAN'
  AND column_name IN (
      'HOUSEHOLD_SIZE','AGE_YEARS','START_DATE','END_DATE',
      'CONTRIBUTION_AMOUNT','PAYMENT_DATE','CLAIM_DATE',
      'CLAIMED_AMOUNT_RWF'
  )
ORDER BY column_id;
