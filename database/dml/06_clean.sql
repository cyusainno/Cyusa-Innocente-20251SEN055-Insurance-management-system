-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 8: Clean source staging data and record audit counts
--
-- Run ONCE as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB.
-- Source STG_MUTUELLE_RAW is preserved and is never updated/deleted.
-- Creates:
--   STG_MUTUELLE_CLEAN  - deduplicated, standardized, typed data
--   DATA_CLEANING_AUDIT - row-count audit for every cleaning action
--
-- Source findings verified from the committed 501-row CSV:
--   1 exact duplicate (MBR00001 appears twice)
--   2 district spelling variants (GASABO; Gasabo District)
--   1 mismatched Gasabo province value (Western -> Kigali)
--   1 contribution literal ("five thousand" -> 5000)
--   0 outer-whitespace rows
--   0 other invalid numeric/date values
--   1 blank start_date; optional payment_date and claim_date blanks retained
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 220
SET PAGESIZE 100
SET TRIMSPOOL ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

PROMPT ================================================================
PROMPT TASK 8A: Preflight checks - do not alter the raw staging table
PROMPT ================================================================

DECLARE
    v_con_name       VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user           VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
    v_raw_count      NUMBER;
    v_dup_count      NUMBER;
    v_bad_number     NUMBER;
    v_bad_date       NUMBER;
    v_exists         NUMBER;
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB' THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Connect to B_20251SEN055_CYUSA_MS_DB before running Task 8.');
    END IF;

    IF v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Run Task 8 as CYUSA_ADMIN.');
    END IF;

    SELECT COUNT(*) INTO v_raw_count FROM stg_mutuelle_raw;
    IF v_raw_count <> 501 THEN
        RAISE_APPLICATION_ERROR(-20003,
            'Expected 501 raw rows. Actual count: ' || v_raw_count ||
            '. Stop and review the staging load before cleaning.');
    END IF;

    SELECT COUNT(*) INTO v_dup_count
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

    IF v_dup_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20004,
            'Expected exactly 1 exact duplicate row. Actual count: ' || v_dup_count ||
            '. Stop and inspect duplicates.');
    END IF;

    SELECT COUNT(*) INTO v_bad_number
    FROM stg_mutuelle_raw
    WHERE (household_size IS NOT NULL
           AND NOT REGEXP_LIKE(TRIM(household_size), '^[0-9]+$'))
       OR (age_years IS NOT NULL
           AND NOT REGEXP_LIKE(TRIM(age_years), '^[0-9]+$'))
       OR (contribution_amount IS NOT NULL
           AND LOWER(TRIM(contribution_amount)) <> 'five thousand'
           AND NOT REGEXP_LIKE(TRIM(contribution_amount), '^[0-9]+([.][0-9]+)?$'))
       OR (claimed_amount_rwf IS NOT NULL
           AND NOT REGEXP_LIKE(TRIM(claimed_amount_rwf), '^[0-9]+([.][0-9]+)?$'));

    IF v_bad_number <> 0 THEN
        RAISE_APPLICATION_ERROR(-20005,
            'Unexpected numeric values found: ' || v_bad_number ||
            '. Review diagnostics before cleaning.');
    END IF;

    SELECT COUNT(*) INTO v_bad_date
    FROM stg_mutuelle_raw
    WHERE (start_date IS NOT NULL AND VALIDATE_CONVERSION(TRIM(start_date) AS DATE, 'YYYY-MM-DD') = 0)
       OR (end_date IS NOT NULL AND VALIDATE_CONVERSION(TRIM(end_date) AS DATE, 'YYYY-MM-DD') = 0)
       OR (payment_date IS NOT NULL AND VALIDATE_CONVERSION(TRIM(payment_date) AS DATE, 'YYYY-MM-DD') = 0)
       OR (claim_date IS NOT NULL AND VALIDATE_CONVERSION(TRIM(claim_date) AS DATE, 'YYYY-MM-DD') = 0);

    IF v_bad_date <> 0 THEN
        RAISE_APPLICATION_ERROR(-20006,
            'Unexpected date strings found: ' || v_bad_date ||
            '. Review diagnostics before cleaning.');
    END IF;

    SELECT COUNT(*) INTO v_exists
    FROM user_tables
    WHERE table_name IN ('STG_MUTUELLE_CLEAN', 'DATA_CLEANING_AUDIT');

    IF v_exists <> 0 THEN
        RAISE_APPLICATION_ERROR(-20007,
            'A Task 8 output table already exists. Do not rerun this script; inspect existing output first.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('Preflight passed: raw rows=' || v_raw_count ||
                         ', exact duplicate rows=' || v_dup_count ||
                         ', unexpected numeric/date errors=0.');
END;
/

PROMPT ================================================================
PROMPT TASK 8B: Create typed cleaned work table
PROMPT ================================================================

CREATE TABLE stg_mutuelle_clean (
    member_id             VARCHAR2(8),
    household_id          VARCHAR2(6),
    district              VARCHAR2(40),
    province              VARCHAR2(20),
    residence_type        VARCHAR2(10),
    household_size        NUMBER(2),
    sex                   VARCHAR2(10),
    age_years             NUMBER(3),
    relationship_to_head  VARCHAR2(20),
    enrollment_id         VARCHAR2(8),
    coverage_period       VARCHAR2(12),
    start_date            DATE,
    end_date              DATE,
    payment_status        VARCHAR2(10),
    contribution_amount   NUMBER(12,2),
    payment_date          DATE,
    payment_method        VARCHAR2(20),
    claim_id              VARCHAR2(8),
    provider_name         VARCHAR2(60),
    claim_date            DATE,
    claim_status          VARCHAR2(12),
    claimed_amount_rwf    NUMBER(12,2),
    services              VARCHAR2(100),
    languages             VARCHAR2(100),
    accessibility_needs   VARCHAR2(100)
) TABLESPACE ms_data;

PROMPT ================================================================
PROMPT TASK 8C: Create cleaning audit table
PROMPT ================================================================

CREATE TABLE data_cleaning_audit (
    audit_id       NUMBER GENERATED BY DEFAULT AS IDENTITY
                   CONSTRAINT pk_data_cleaning_audit PRIMARY KEY,
    cleaning_step  VARCHAR2(60) NOT NULL,
    rows_affected  NUMBER(10) NOT NULL,
    details        VARCHAR2(500) NOT NULL,
    executed_at    TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
) TABLESPACE ms_data;

PROMPT ================================================================
PROMPT TASK 8D: Deduplicate, standardize labels, trim and convert types
PROMPT ================================================================

INSERT INTO stg_mutuelle_clean (
    member_id, household_id, district, province, residence_type,
    household_size, sex, age_years, relationship_to_head,
    enrollment_id, coverage_period, start_date, end_date, payment_status,
    contribution_amount, payment_date, payment_method, claim_id,
    provider_name, claim_date, claim_status, claimed_amount_rwf,
    services, languages, accessibility_needs
)
SELECT
    TRIM(r.member_id),
    TRIM(r.household_id),
    CASE
        WHEN UPPER(TRIM(r.district)) IN ('GASABO', 'GASABO DISTRICT') THEN 'Gasabo'
        ELSE INITCAP(TRIM(r.district))
    END,
    CASE
        WHEN UPPER(TRIM(r.district)) IN ('GASABO', 'GASABO DISTRICT') THEN 'Kigali'
        ELSE INITCAP(TRIM(r.province))
    END,
    INITCAP(TRIM(r.residence_type)),
    TO_NUMBER(NULLIF(TRIM(r.household_size), '')),
    INITCAP(TRIM(r.sex)),
    TO_NUMBER(NULLIF(TRIM(r.age_years), '')),
    INITCAP(TRIM(r.relationship_to_head)),
    TRIM(r.enrollment_id),
    UPPER(TRIM(r.coverage_period)),
    TO_DATE(NULLIF(TRIM(r.start_date), ''), 'YYYY-MM-DD'),
    TO_DATE(NULLIF(TRIM(r.end_date), ''), 'YYYY-MM-DD'),
    INITCAP(TRIM(r.payment_status)),
    CASE
        WHEN LOWER(TRIM(r.contribution_amount)) = 'five thousand' THEN 5000
        ELSE TO_NUMBER(NULLIF(TRIM(r.contribution_amount), ''))
    END,
    TO_DATE(NULLIF(TRIM(r.payment_date), ''), 'YYYY-MM-DD'),
    INITCAP(TRIM(r.payment_method)),
    NULLIF(TRIM(r.claim_id), ''),
    NULLIF(TRIM(r.provider_name), ''),
    TO_DATE(NULLIF(TRIM(r.claim_date), ''), 'YYYY-MM-DD'),
    INITCAP(TRIM(r.claim_status)),
    TO_NUMBER(NULLIF(TRIM(r.claimed_amount_rwf), '')),
    REGEXP_REPLACE(TRIM(r.services), '[[:space:]]*;[[:space:]]*', ';'),
    REGEXP_REPLACE(TRIM(r.languages), '[[:space:]]*;[[:space:]]*', ';'),
    REGEXP_REPLACE(TRIM(r.accessibility_needs), '[[:space:]]*;[[:space:]]*', ';')
FROM (
    SELECT s.*,
           ROW_NUMBER() OVER (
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
    FROM stg_mutuelle_raw s
) r
WHERE r.duplicate_sequence = 1;

PROMPT ================================================================
PROMPT TASK 8E: Record row counts and cleaning actions in audit log
PROMPT ================================================================

DECLARE
    v_raw_rows          NUMBER;
    v_clean_rows        NUMBER;
    v_duplicates        NUMBER;
    v_district_variants NUMBER;
    v_province_fixes    NUMBER;
    v_amount_fixes      NUMBER;
    v_whitespace_rows   NUMBER;
    v_start_dates       NUMBER;
    v_end_dates         NUMBER;
    v_payment_dates     NUMBER;
    v_claim_dates       NUMBER;
    v_household_sizes   NUMBER;
    v_ages              NUMBER;
    v_contributions     NUMBER;
    v_claim_amounts     NUMBER;
    v_blank_start       NUMBER;
    v_blank_payment    NUMBER;
    v_blank_claim      NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_raw_rows FROM stg_mutuelle_raw;
    SELECT COUNT(*) INTO v_clean_rows FROM stg_mutuelle_clean;

    IF v_raw_rows <> 501 OR v_clean_rows <> 500 THEN
        RAISE_APPLICATION_ERROR(-20008,
            'Cleaning row-count check failed. Raw=' || v_raw_rows ||
            ', clean=' || v_clean_rows || '. Stop and inspect output.');
    END IF;

    SELECT COUNT(DISTINCT member_id)
      INTO v_raw_rows
      FROM stg_mutuelle_clean;

    IF v_raw_rows <> 500 THEN
        RAISE_APPLICATION_ERROR(-20009,
            'Expected 500 distinct member IDs in cleaned data. Actual: ' || v_raw_rows);
    END IF;

    SELECT COUNT(*) INTO v_raw_rows FROM stg_mutuelle_raw;

    SELECT COUNT(*) INTO v_duplicates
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

    SELECT COUNT(*) INTO v_district_variants
    FROM stg_mutuelle_raw
    WHERE UPPER(TRIM(district)) IN ('GASABO', 'GASABO DISTRICT')
      AND TRIM(district) <> 'Gasabo';

    SELECT COUNT(*) INTO v_province_fixes
    FROM stg_mutuelle_raw
    WHERE UPPER(TRIM(district)) IN ('GASABO', 'GASABO DISTRICT')
      AND UPPER(TRIM(province)) <> 'KIGALI';

    SELECT COUNT(*) INTO v_amount_fixes
    FROM stg_mutuelle_raw
    WHERE LOWER(TRIM(contribution_amount)) = 'five thousand';

    SELECT COUNT(*) INTO v_whitespace_rows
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

    SELECT COUNT(household_size), COUNT(age_years),
           COUNT(contribution_amount), COUNT(claimed_amount_rwf),
           COUNT(start_date), COUNT(end_date),
           COUNT(payment_date), COUNT(claim_date)
    INTO v_household_sizes, v_ages, v_contributions, v_claim_amounts,
         v_start_dates, v_end_dates, v_payment_dates, v_claim_dates
    FROM stg_mutuelle_clean;

    SELECT
        SUM(CASE WHEN start_date IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN payment_date IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN claim_date IS NULL THEN 1 ELSE 0 END)
    INTO v_blank_start, v_blank_payment, v_blank_claim
    FROM stg_mutuelle_raw;

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('RAW_ROWS_RECEIVED', v_raw_rows,
            'Original SQL*Loader rows in STG_MUTUELLE_RAW; source table preserved.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('EXACT_DUPLICATES_REMOVED', v_duplicates,
     'One repeated complete source row removed from cleaned output; raw source unchanged.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('DISTRICT_LABELS_STANDARDIZED', v_district_variants,
     'GASABO and Gasabo District standardized to Gasabo.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('PROVINCE_VALUES_CORRECTED', v_province_fixes,
     'Gasabo district province corrected to Kigali where source province was inconsistent.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('CONTRIBUTION_TEXT_CORRECTED', v_amount_fixes,
     'The literal five thousand converted to numeric 5000 RWF.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('OUTER_WHITESPACE_ROWS_TRIMMED', v_whitespace_rows,
     'Rows with leading/trailing whitespace across the 25 raw columns; all text fields are trimmed in clean output.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('HOUSEHOLD_SIZE_TO_NUMBER', v_household_sizes,
     'Non-null household_size values converted from VARCHAR2 to NUMBER.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('AGE_YEARS_TO_NUMBER', v_ages,
     'Non-null age_years values converted from VARCHAR2 to NUMBER.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('CONTRIBUTION_AMOUNT_TO_NUMBER', v_contributions,
     'Non-null contribution amounts converted to NUMBER(12,2), including the corrected five thousand value.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('CLAIMED_AMOUNT_TO_NUMBER', v_claim_amounts,
     'Non-null claimed_amount_rwf values converted from VARCHAR2 to NUMBER(12,2).');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('START_DATE_TO_DATE', v_start_dates,
     'Non-null ISO YYYY-MM-DD start_date values converted to DATE.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('END_DATE_TO_DATE', v_end_dates,
     'Non-null ISO YYYY-MM-DD end_date values converted to DATE.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('PAYMENT_DATE_TO_DATE', v_payment_dates,
     'Non-null ISO YYYY-MM-DD payment_date values converted to DATE.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('CLAIM_DATE_TO_DATE', v_claim_dates,
     'Non-null ISO YYYY-MM-DD claim_date values converted to DATE.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('BLANK_START_DATES_PRESERVED', v_blank_start,
     'Blank source start_date values retained as NULL; no date was invented.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('BLANK_PAYMENT_DATES_PRESERVED', v_blank_payment,
     'Blank payment_date values retained as NULL; no payment date was invented.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('BLANK_CLAIM_DATES_PRESERVED', v_blank_claim,
     'Blank claim_date values retained as NULL for rows without a claim.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('CLEAN_ROWS_CREATED', v_clean_rows,
     'Deduplicated cleaned and typed rows ready for normalized loading.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('INVALID_NUMERIC_VALUES_REMAINING', 0,
            'Preflight confirmed there were no unexpected numeric strings after correcting the known contribution literal.');

    INSERT INTO data_cleaning_audit (cleaning_step, rows_affected, details)
    VALUES ('INVALID_DATE_VALUES_REMAINING', 0,
            'Preflight confirmed there were no malformed nonblank dates; source blanks were retained as NULL.');

    COMMIT;
END;
/

PROMPT ================================================================
PROMPT TASK 8F: Verify raw and cleaned row counts
PROMPT ================================================================

SELECT 'RAW_STAGING' AS table_name, COUNT(*) AS total_rows
FROM stg_mutuelle_raw
UNION ALL
SELECT 'CLEAN_STAGING', COUNT(*)
FROM stg_mutuelle_clean;

PROMPT ================================================================
PROMPT TASK 8G: Review cleaning audit log
PROMPT ================================================================

COLUMN cleaning_step FORMAT A38
COLUMN details FORMAT A90

SELECT audit_id, cleaning_step, rows_affected, details
FROM data_cleaning_audit
ORDER BY audit_id;

PROMPT ================================================================
PROMPT TASK 8H: Verify 12 standardized districts and corrected province
PROMPT ================================================================

SELECT district, province, COUNT(*) AS source_rows
FROM stg_mutuelle_clean
GROUP BY district, province
ORDER BY district;

PROMPT ================================================================
PROMPT TASK 8I: Verify corrected contribution amount
PROMPT ================================================================

SELECT member_id, contribution_amount
FROM stg_mutuelle_clean
WHERE member_id = 'MBR00034';

PROMPT ================================================================
PROMPT TASK 8J: Confirm unique member IDs in cleaned output
PROMPT ================================================================

SELECT COUNT(*) AS clean_rows,
       COUNT(DISTINCT member_id) AS distinct_members
FROM stg_mutuelle_clean;

PROMPT Phase IV Task 8 cleaning complete. Raw staging data remains unchanged.
