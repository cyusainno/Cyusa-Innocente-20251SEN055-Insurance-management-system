-- ================================================================
-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Course: INSY 8311 - Database Development with PL/SQL
-- Phase IV - Task 3: Add named and enabled constraints
--
-- Run as CYUSA_ADMIN in B_20251SEN055_CYUSA_MS_DB after 01_create_tables.sql.
-- All constraints are explicitly named and should finish ENABLED / VALIDATED.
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

PROMPT Primary keys.

ALTER TABLE districts ADD CONSTRAINT pk_districts PRIMARY KEY (district_id);
ALTER TABLE households ADD CONSTRAINT pk_households PRIMARY KEY (household_id);
ALTER TABLE members ADD CONSTRAINT pk_members PRIMARY KEY (member_id);
ALTER TABLE providers ADD CONSTRAINT pk_providers PRIMARY KEY (provider_id);
ALTER TABLE enrollments ADD CONSTRAINT pk_enrollments PRIMARY KEY (enrollment_id);
ALTER TABLE contributions ADD CONSTRAINT pk_contributions PRIMARY KEY (contribution_id);
ALTER TABLE claims ADD CONSTRAINT pk_claims PRIMARY KEY (claim_id);
ALTER TABLE services ADD CONSTRAINT pk_services PRIMARY KEY (service_id);
ALTER TABLE claim_services ADD CONSTRAINT pk_claim_services PRIMARY KEY (claim_id, service_id);
ALTER TABLE member_languages ADD CONSTRAINT pk_member_languages PRIMARY KEY (member_id, language);
ALTER TABLE member_accessibility_needs ADD CONSTRAINT pk_member_accessibility PRIMARY KEY (member_id, accessibility_need);

PROMPT Unique constraints.

ALTER TABLE districts ADD CONSTRAINT uq_districts_name UNIQUE (district_name);
ALTER TABLE providers ADD CONSTRAINT uq_providers_name UNIQUE (provider_name);
ALTER TABLE enrollments ADD CONSTRAINT uq_enrollments_member UNIQUE (member_id);
ALTER TABLE services ADD CONSTRAINT uq_services_name UNIQUE (service_name);

PROMPT Check constraints based on observed project values and integrity rules.

ALTER TABLE districts ADD CONSTRAINT ck_districts_province
    CHECK (province IN ('Eastern', 'Southern', 'Kigali', 'Western', 'Northern'));

ALTER TABLE households ADD CONSTRAINT ck_households_residence
    CHECK (residence_type IN ('Urban', 'Rural'));
ALTER TABLE households ADD CONSTRAINT ck_households_size
    CHECK (household_size BETWEEN 1 AND 30);

ALTER TABLE members ADD CONSTRAINT ck_members_sex
    CHECK (sex IN ('Female', 'Male'));
ALTER TABLE members ADD CONSTRAINT ck_members_age
    CHECK (age_years BETWEEN 0 AND 120);
ALTER TABLE members ADD CONSTRAINT ck_members_relation
    CHECK (relationship_to_head IN ('Head', 'Child', 'Other', 'Spouse'));
ALTER TABLE members ADD CONSTRAINT ck_members_status
    CHECK (member_status IN ('Active', 'Inactive'));

ALTER TABLE providers ADD CONSTRAINT ck_providers_type
    CHECK (provider_type IN ('Clinic', 'District Hospital', 'Health Centre', 'Unclassified'));

ALTER TABLE enrollments ADD CONSTRAINT ck_enrollments_period
    CHECK (coverage_period IN ('CBHI-2024', 'CBHI-2025'));
ALTER TABLE enrollments ADD CONSTRAINT ck_enrollments_dates
    CHECK (start_date IS NULL OR end_date >= start_date);
ALTER TABLE enrollments ADD CONSTRAINT ck_enrollments_status
    CHECK (payment_status IN ('Paid', 'Pending', 'Waived'));

ALTER TABLE contributions ADD CONSTRAINT ck_contributions_amount
    CHECK (amount_rwf > 0);
ALTER TABLE contributions ADD CONSTRAINT ck_contributions_method
    CHECK (payment_method IN ('Bank', 'Cash', 'Mobile Money'));

ALTER TABLE claims ADD CONSTRAINT ck_claims_status
    CHECK (claim_status IN ('Approved', 'Paid', 'Rejected', 'Submitted'));
ALTER TABLE claims ADD CONSTRAINT ck_claims_amount
    CHECK (claimed_amount_rwf > 0);

ALTER TABLE claim_services ADD CONSTRAINT ck_claim_services_quantity
    CHECK (quantity > 0);

ALTER TABLE member_languages ADD CONSTRAINT ck_member_languages_value
    CHECK (language IN ('English', 'French', 'Kinyarwanda', 'Swahili'));

ALTER TABLE member_accessibility_needs ADD CONSTRAINT ck_member_accessibility_value
    CHECK (accessibility_need IN ('Large Print', 'Sign Language', 'Wheelchair Access'));

PROMPT Foreign keys and referential actions.

ALTER TABLE households ADD CONSTRAINT fk_households_districts
    FOREIGN KEY (district_id) REFERENCES districts (district_id);

ALTER TABLE members ADD CONSTRAINT fk_members_households
    FOREIGN KEY (household_id) REFERENCES households (household_id);

ALTER TABLE providers ADD CONSTRAINT fk_providers_districts
    FOREIGN KEY (district_id) REFERENCES districts (district_id) ON DELETE SET NULL;

ALTER TABLE enrollments ADD CONSTRAINT fk_enrollments_members
    FOREIGN KEY (member_id) REFERENCES members (member_id);

ALTER TABLE contributions ADD CONSTRAINT fk_contributions_enrollments
    FOREIGN KEY (enrollment_id) REFERENCES enrollments (enrollment_id);

ALTER TABLE claims ADD CONSTRAINT fk_claims_enrollments
    FOREIGN KEY (enrollment_id) REFERENCES enrollments (enrollment_id);

ALTER TABLE claims ADD CONSTRAINT fk_claims_providers
    FOREIGN KEY (provider_id) REFERENCES providers (provider_id);

ALTER TABLE claim_services ADD CONSTRAINT fk_claim_services_claims
    FOREIGN KEY (claim_id) REFERENCES claims (claim_id) ON DELETE CASCADE;

ALTER TABLE claim_services ADD CONSTRAINT fk_claim_services_services
    FOREIGN KEY (service_id) REFERENCES services (service_id);

ALTER TABLE member_languages ADD CONSTRAINT fk_member_languages_members
    FOREIGN KEY (member_id) REFERENCES members (member_id) ON DELETE CASCADE;

ALTER TABLE member_accessibility_needs ADD CONSTRAINT fk_member_accessibility_members
    FOREIGN KEY (member_id) REFERENCES members (member_id) ON DELETE CASCADE;

PROMPT Confirm constraint status after creation.
SELECT table_name, constraint_name, constraint_type, status, validated
  FROM user_constraints
 WHERE table_name IN (
   'DISTRICTS', 'HOUSEHOLDS', 'MEMBERS', 'PROVIDERS', 'ENROLLMENTS',
   'CONTRIBUTIONS', 'CLAIMS', 'SERVICES', 'CLAIM_SERVICES',
   'MEMBER_LANGUAGES', 'MEMBER_ACCESSIBILITY_NEEDS'
 )
 ORDER BY table_name, constraint_type, constraint_name;

PROMPT Phase IV PK, UQ, CK and FK constraints created.
PROMPT Next: run database/ddl/03_indexes.sql.
