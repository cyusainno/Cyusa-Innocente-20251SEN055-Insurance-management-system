-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Compound trigger applies the policy once per statement and records affected rows.

SET ECHO ON
SET FEEDBACK ON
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

CREATE OR REPLACE TRIGGER trg_p6_claims_compound_guard
FOR INSERT OR UPDATE OR DELETE ON claims
COMPOUND TRIGGER

    g_operation    VARCHAR2(10);
    g_audit_id     phase6_audit_log.audit_id%TYPE;
    g_affected_rows PLS_INTEGER := 0;

    BEFORE STATEMENT IS
    BEGIN
        IF INSERTING THEN
            g_operation := 'INSERT';
        ELSIF UPDATING THEN
            g_operation := 'UPDATE';
        ELSE
            g_operation := 'DELETE';
        END IF;

        -- Check and commit the audit event before any claim row is changed.
        pkg_phase6_policy.assert_dml_allowed(
            p_table_name => 'CLAIMS',
            p_operation  => g_operation,
            p_audit_id   => g_audit_id
        );
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        g_affected_rows := g_affected_rows + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        -- The audit row is independent, so this update survives a later caller rollback.
        pkg_phase6_audit.set_affected_rows(
            p_audit_id      => g_audit_id,
            p_affected_rows => g_affected_rows
        );
    END AFTER STATEMENT;

END trg_p6_claims_compound_guard;
/

SHOW ERRORS TRIGGER trg_p6_claims_compound_guard;

SELECT trigger_name, table_name, triggering_event, trigger_type, status
FROM user_triggers
WHERE trigger_name = 'TRG_P6_CLAIMS_COMPOUND_GUARD';
