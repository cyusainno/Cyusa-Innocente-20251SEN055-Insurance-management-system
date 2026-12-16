-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
SET LINESIZE 220
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
    v_ts_count NUMBER;
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB' THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Connect to B_20251SEN055_CYUSA_MS_DB before running this script.');
    END IF;

    IF v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Run this script as CYUSA_ADMIN.');
    END IF;

    SELECT COUNT(*)
      INTO v_ts_count
      FROM user_tablespaces
     WHERE tablespace_name = 'MS_IDX'
       AND status = 'ONLINE';

    IF v_ts_count <> 1 THEN
        RAISE_APPLICATION_ERROR(-20003,
            'MS_IDX tablespace must exist and be ONLINE.');
    END IF;
END;
/

PROMPT ================================================================
PROMPT TASK 5A: Move existing PK/UQ constraint indexes to MS_IDX
PROMPT ================================================================

ALTER INDEX pk_claims REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_claim_services REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_contributions REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_districts REBUILD TABLESPACE ms_idx;
ALTER INDEX uq_districts_name REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_enrollments REBUILD TABLESPACE ms_idx;
ALTER INDEX uq_enrollments_member REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_households REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_members REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_member_accessibility REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_member_languages REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_providers REBUILD TABLESPACE ms_idx;
ALTER INDEX uq_providers_name REBUILD TABLESPACE ms_idx;
ALTER INDEX pk_services REBUILD TABLESPACE ms_idx;
ALTER INDEX uq_services_name REBUILD TABLESPACE ms_idx;

PROMPT ================================================================
PROMPT TASK 5B: Index foreign-key columns not covered by existing
PROMPT leading PK/UQ index columns
PROMPT ================================================================

CREATE INDEX idx_hh_district_id
    ON households (district_id)
    TABLESPACE ms_idx;

CREATE INDEX idx_mem_household_id
    ON members (household_id)
    TABLESPACE ms_idx;

CREATE INDEX idx_prov_district_id
    ON providers (district_id)
    TABLESPACE ms_idx;

CREATE INDEX idx_cont_enroll_id
    ON contributions (enrollment_id)
    TABLESPACE ms_idx;

CREATE INDEX idx_claim_enroll_date
    ON claims (enrollment_id, claim_date)
    TABLESPACE ms_idx;

CREATE INDEX idx_claim_provider_id
    ON claims (provider_id)
    TABLESPACE ms_idx;

CREATE INDEX idx_cs_service_id
    ON claim_services (service_id)
    TABLESPACE ms_idx;

PROMPT ================================================================
PROMPT TASK 5C: Additional reporting/search indexes
PROMPT ================================================================

CREATE INDEX idx_claim_status_date
    ON claims (claim_status, claim_date)
    TABLESPACE ms_idx;

CREATE INDEX idx_cont_payment_date
    ON contributions (payment_date)
    TABLESPACE ms_idx;

PROMPT ================================================================
PROMPT TASK 5D: Function-based unique index
PROMPT Prevent provider names that differ only by letter case.
PROMPT ================================================================

CREATE UNIQUE INDEX uq_providers_name_ci
    ON providers (UPPER(provider_name))
    TABLESPACE ms_idx;

PROMPT ================================================================
PROMPT TASK 5E: Verify every index and its tablespace
PROMPT ================================================================

SELECT index_name,
       table_name,
       uniqueness,
       tablespace_name,
       status
  FROM user_indexes
 ORDER BY tablespace_name, table_name, index_name;
