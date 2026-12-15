-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Simple statement triggers protect the existing Phase IV business tables.

SET ECHO ON
SET FEEDBACK ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    v_con_name VARCHAR2(128) := SYS_CONTEXT('USERENV', 'CON_NAME');
    v_user     VARCHAR2(128) := SYS_CONTEXT('USERENV', 'SESSION_USER');
BEGIN
    IF v_con_name <> 'B_20251SEN055_CYUSA_MS_DB'
       OR v_user <> 'CYUSA_ADMIN' THEN
        RAISE_APPLICATION_ERROR(
            -20620,
            'Run Phase VI trigger installation as CYUSA_ADMIN in the assigned PDB.'
        );
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_p6_districts_guard
BEFORE INSERT OR UPDATE OR DELETE ON districts
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('DISTRICTS', v_operation, v_audit_id);
END;
/

CREATE OR REPLACE TRIGGER trg_p6_households_guard
BEFORE INSERT OR UPDATE OR DELETE ON households
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('HOUSEHOLDS', v_operation, v_audit_id);
END;
/

CREATE OR REPLACE TRIGGER trg_p6_members_guard
BEFORE INSERT OR UPDATE OR DELETE ON members
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('MEMBERS', v_operation, v_audit_id);
END;
/

CREATE OR REPLACE TRIGGER trg_p6_providers_guard
BEFORE INSERT OR UPDATE OR DELETE ON providers
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('PROVIDERS', v_operation, v_audit_id);
END;
/

CREATE OR REPLACE TRIGGER trg_p6_enrollments_guard
BEFORE INSERT OR UPDATE OR DELETE ON enrollments
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('ENROLLMENTS', v_operation, v_audit_id);
END;
/

CREATE OR REPLACE TRIGGER trg_p6_contributions_guard
BEFORE INSERT OR UPDATE OR DELETE ON contributions
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('CONTRIBUTIONS', v_operation, v_audit_id);
END;
/

CREATE OR REPLACE TRIGGER trg_p6_services_guard
BEFORE INSERT OR UPDATE OR DELETE ON services
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('SERVICES', v_operation, v_audit_id);
END;
/

CREATE OR REPLACE TRIGGER trg_p6_claim_services_guard
BEFORE INSERT OR UPDATE OR DELETE ON claim_services
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('CLAIM_SERVICES', v_operation, v_audit_id);
END;
/

CREATE OR REPLACE TRIGGER trg_p6_member_languages_guard
BEFORE INSERT OR UPDATE OR DELETE ON member_languages
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('MEMBER_LANGUAGES', v_operation, v_audit_id);
END;
/

CREATE OR REPLACE TRIGGER trg_p6_member_access_guard
BEFORE INSERT OR UPDATE OR DELETE ON member_accessibility_needs
DECLARE
    v_operation VARCHAR2(10);
    v_audit_id   phase6_audit_log.audit_id%TYPE;
BEGIN
    IF INSERTING THEN v_operation := 'INSERT';
    ELSIF UPDATING THEN v_operation := 'UPDATE';
    ELSE v_operation := 'DELETE';
    END IF;

    pkg_phase6_policy.assert_dml_allowed('MEMBER_ACCESSIBILITY_NEEDS', v_operation, v_audit_id);
END;
/

PROMPT Simple Phase VI DML guard triggers created.
SELECT trigger_name, table_name, status
FROM user_triggers
WHERE trigger_name LIKE 'TRG_P6_%_GUARD'
ORDER BY table_name;
