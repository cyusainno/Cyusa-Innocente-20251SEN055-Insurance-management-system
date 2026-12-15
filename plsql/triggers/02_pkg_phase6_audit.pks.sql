-- Student: Cyusa Innocente
-- Student ID: 20251SEN055
-- Group: B
-- Project: Rwanda Mutuelle de Sante / Community-Based Health Insurance Management System
-- Phase VI: Public interface for autonomous audit recording.

SET ECHO ON
SET FEEDBACK ON

CREATE OR REPLACE PACKAGE pkg_phase6_audit AS
    PROCEDURE log_attempt (
        p_effective_date IN  phase6_audit_log.effective_date%TYPE,
        p_table_name     IN  phase6_audit_log.table_name%TYPE,
        p_operation      IN  phase6_audit_log.operation%TYPE,
        p_result         IN  phase6_audit_log.result%TYPE,
        p_reason         IN  phase6_audit_log.reason%TYPE,
        p_audit_id       OUT phase6_audit_log.audit_id%TYPE
    );

    PROCEDURE set_affected_rows (
        p_audit_id      IN phase6_audit_log.audit_id%TYPE,
        p_affected_rows IN phase6_audit_log.affected_rows%TYPE
    );
END pkg_phase6_audit;
/
SHOW ERRORS PACKAGE pkg_phase6_audit;
