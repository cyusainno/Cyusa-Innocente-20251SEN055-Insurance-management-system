-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Autonomous transactions preserve audit events if business DML is denied or rolled back.

SET ECHO ON
SET FEEDBACK ON

CREATE OR REPLACE PACKAGE BODY pkg_phase6_audit AS

    PROCEDURE log_attempt (
        p_effective_date IN  phase6_audit_log.effective_date%TYPE,
        p_table_name     IN  phase6_audit_log.table_name%TYPE,
        p_operation      IN  phase6_audit_log.operation%TYPE,
        p_result         IN  phase6_audit_log.result%TYPE,
        p_reason         IN  phase6_audit_log.reason%TYPE,
        p_audit_id       OUT phase6_audit_log.audit_id%TYPE
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
        v_error_message VARCHAR2(4000);
    BEGIN
        INSERT INTO phase6_audit_log (
            effective_date,
            db_user,
            os_user,
            host_name,
            client_identifier,
            module_name,
            table_name,
            operation,
            result,
            reason
        )
        VALUES (
            TRUNC(p_effective_date),
            SYS_CONTEXT('USERENV', 'SESSION_USER'),
            SYS_CONTEXT('USERENV', 'OS_USER'),
            SYS_CONTEXT('USERENV', 'HOST'),
            SYS_CONTEXT('USERENV', 'CLIENT_IDENTIFIER'),
            SYS_CONTEXT('USERENV', 'MODULE'),
            UPPER(p_table_name),
            UPPER(p_operation),
            UPPER(p_result),
            p_reason
        )
        RETURNING audit_id INTO p_audit_id;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            v_error_message := SQLERRM;
            ROLLBACK;
            RAISE_APPLICATION_ERROR(
                -20690,
                'Phase VI audit logging failed; the DML operation is blocked. ' ||
                SUBSTR(v_error_message, 1, 2500)
            );
    END log_attempt;


    PROCEDURE set_affected_rows (
        p_audit_id      IN phase6_audit_log.audit_id%TYPE,
        p_affected_rows IN phase6_audit_log.affected_rows%TYPE
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        UPDATE phase6_audit_log
           SET affected_rows = p_affected_rows
         WHERE audit_id = p_audit_id;

        IF SQL%ROWCOUNT <> 1 THEN
            RAISE_APPLICATION_ERROR(
                -20691,
                'The Phase VI audit row could not be updated with the affected-row count.'
            );
        END IF;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END set_affected_rows;

END pkg_phase6_audit;
/
SHOW ERRORS PACKAGE BODY pkg_phase6_audit;
