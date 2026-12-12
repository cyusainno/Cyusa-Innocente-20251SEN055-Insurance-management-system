-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 3: Create physical project tables
--
-- Run as CYUSA_ADMIN while connected to:
-- B_20251SEN055_CYUSA_MS_DB
--
-- Tables are allocated in MS_DATA. Named NOT NULL constraints are
-- declared here; PK, UQ, CK and FK constraints are added in 02_constraints.sql.
-- Passwords are intentionally not stored in this script.
-- ================================================================

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB' THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Connect to B_20251SEN055_CYUSA_MS_DB before running this script. Current container: ' || v_con_name);
    END IF;
    IF v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Run this script as CYUSA_ADMIN. Current user: ' || v_user);
    END IF;
END;
/

PROMPT Creating parent and reference tables first.

CREATE TABLE districts (
    district_id   VARCHAR2(3)  CONSTRAINT nn_districts_id NOT NULL,
    district_name VARCHAR2(40) CONSTRAINT nn_districts_name NOT NULL,
    province      VARCHAR2(20) CONSTRAINT nn_districts_province NOT NULL
) TABLESPACE ms_data;

CREATE TABLE households (
    household_id   VARCHAR2(6)  CONSTRAINT nn_households_id NOT NULL,
    district_id    VARCHAR2(3)  CONSTRAINT nn_households_district_id NOT NULL,
    residence_type VARCHAR2(10) CONSTRAINT nn_households_residence NOT NULL,
    household_size NUMBER(2)    CONSTRAINT nn_households_size NOT NULL
) TABLESPACE ms_data;

CREATE TABLE members (
    member_id            VARCHAR2(8)  CONSTRAINT nn_members_id NOT NULL,
    household_id         VARCHAR2(6)  CONSTRAINT nn_members_household_id NOT NULL,
    sex                  VARCHAR2(10) CONSTRAINT nn_members_sex NOT NULL,
    age_years            NUMBER(3)    CONSTRAINT nn_members_age NOT NULL,
    relationship_to_head VARCHAR2(20) CONSTRAINT nn_members_relation NOT NULL,
    member_status        VARCHAR2(10) DEFAULT 'Active'
                                      CONSTRAINT nn_members_status NOT NULL
) TABLESPACE ms_data;

CREATE TABLE providers (
    provider_id   VARCHAR2(6)  CONSTRAINT nn_providers_id NOT NULL,
    provider_name VARCHAR2(60) CONSTRAINT nn_providers_name NOT NULL,
    district_id   VARCHAR2(3),
    provider_type VARCHAR2(30) DEFAULT 'Unclassified'
                              CONSTRAINT nn_providers_type NOT NULL
) TABLESPACE ms_data;

CREATE TABLE enrollments (
    enrollment_id  VARCHAR2(8)  CONSTRAINT nn_enrollments_id NOT NULL,
    member_id      VARCHAR2(8)  CONSTRAINT nn_enrollments_member_id NOT NULL,
    coverage_period VARCHAR2(12) CONSTRAINT nn_enrollments_period NOT NULL,
    start_date     DATE,
    end_date       DATE         CONSTRAINT nn_enrollments_end_date NOT NULL,
    payment_status VARCHAR2(10) CONSTRAINT nn_enrollments_status NOT NULL
) TABLESPACE ms_data;

PROMPT Creating event and junction tables.

CREATE TABLE contributions (
    contribution_id VARCHAR2(8)  CONSTRAINT nn_contributions_id NOT NULL,
    enrollment_id   VARCHAR2(8)  CONSTRAINT nn_contributions_enrollment_id NOT NULL,
    payment_date    DATE         CONSTRAINT nn_contributions_payment_date NOT NULL,
    amount_rwf      NUMBER(12,2) CONSTRAINT nn_contributions_amount NOT NULL,
    payment_method  VARCHAR2(20) CONSTRAINT nn_contributions_method NOT NULL
) TABLESPACE ms_data;

CREATE TABLE claims (
    claim_id           VARCHAR2(8)  CONSTRAINT nn_claims_id NOT NULL,
    enrollment_id      VARCHAR2(8)  CONSTRAINT nn_claims_enrollment_id NOT NULL,
    provider_id        VARCHAR2(6)  CONSTRAINT nn_claims_provider_id NOT NULL,
    claim_date         DATE         CONSTRAINT nn_claims_date NOT NULL,
    claim_status       VARCHAR2(12) CONSTRAINT nn_claims_status NOT NULL,
    claimed_amount_rwf NUMBER(12,2) CONSTRAINT nn_claims_amount NOT NULL
) TABLESPACE ms_data;

CREATE TABLE services (
    service_id   VARCHAR2(4)  CONSTRAINT nn_services_id NOT NULL,
    service_name VARCHAR2(40) CONSTRAINT nn_services_name NOT NULL
) TABLESPACE ms_data;

CREATE TABLE claim_services (
    claim_id   VARCHAR2(8) CONSTRAINT nn_claim_services_claim_id NOT NULL,
    service_id VARCHAR2(4) CONSTRAINT nn_claim_services_service_id NOT NULL,
    quantity   NUMBER(4)    CONSTRAINT nn_claim_services_quantity NOT NULL
) TABLESPACE ms_data;

CREATE TABLE member_languages (
    member_id VARCHAR2(8)  CONSTRAINT nn_member_languages_member_id NOT NULL,
    language  VARCHAR2(30) CONSTRAINT nn_member_languages_language NOT NULL
) TABLESPACE ms_data;

CREATE TABLE member_accessibility_needs (
    member_id          VARCHAR2(8)  CONSTRAINT nn_member_accessibility_member_id NOT NULL,
    accessibility_need VARCHAR2(40) CONSTRAINT nn_member_accessibility_need NOT NULL
) TABLESPACE ms_data;

PROMPT Phase IV table creation complete.
PROMPT Next: run database/ddl/02_constraints.sql to add named PK, UQ, CK and FK constraints.
