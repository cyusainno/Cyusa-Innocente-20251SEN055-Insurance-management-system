-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 7: Create raw staging table
--
-- Run as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB.
-- All 25 CSV fields are VARCHAR2 so the raw load does not convert
-- dates or numbers and can retain source values for later cleaning.
-- Load the CSV with SQL*Loader using database/dml/05_staging_load.ctl.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 200
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
    v_count    NUMBER;
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB' THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Connect to B_20251SEN055_CYUSA_MS_DB before running this script.');
    END IF;

    IF v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Run this script as CYUSA_ADMIN.');
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM user_tables
    WHERE table_name = 'STG_MUTUELLE_RAW';

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20003,
            'STG_MUTUELLE_RAW already exists. Do not rerun this script; inspect the existing staging table first.');
    END IF;
END;
/

CREATE TABLE stg_mutuelle_raw (
    member_id             VARCHAR2(8),
    household_id          VARCHAR2(6),
    district              VARCHAR2(30),
    province              VARCHAR2(20),
    residence_type        VARCHAR2(10),
    household_size        VARCHAR2(10),
    sex                   VARCHAR2(10),
    age_years             VARCHAR2(10),
    relationship_to_head  VARCHAR2(30),
    enrollment_id         VARCHAR2(8),
    coverage_period       VARCHAR2(20),
    start_date            VARCHAR2(20),
    end_date              VARCHAR2(20),
    payment_status        VARCHAR2(20),
    contribution_amount   VARCHAR2(30),
    payment_date          VARCHAR2(20),
    payment_method        VARCHAR2(30),
    claim_id              VARCHAR2(8),
    provider_name         VARCHAR2(60),
    claim_date            VARCHAR2(20),
    claim_status          VARCHAR2(20),
    claimed_amount_rwf    VARCHAR2(30),
    services              VARCHAR2(100),
    languages             VARCHAR2(100),
    accessibility_needs   VARCHAR2(100)
) TABLESPACE ms_data;

PROMPT Staging table created. All 25 source fields are stored as text.

SELECT table_name, tablespace_name
FROM user_tables
WHERE table_name = 'STG_MUTUELLE_RAW';

SELECT column_name, data_type, data_length
FROM user_tab_columns
WHERE table_name = 'STG_MUTUELLE_RAW'
ORDER BY column_id;

PROMPT Next: load the CSV with SQL*Loader using database/dml/05_staging_load.ctl.
